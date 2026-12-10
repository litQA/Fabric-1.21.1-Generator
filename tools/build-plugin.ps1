param(
    [ValidateSet('auto', 'official', 'cn', 'ru')]
    [string]$NetworkProfile = 'auto',
    [switch]$NewDelivery,
    [int64]$Revision = 0
)

# Builds the generator plugin archive through the Gradle project in the plugin workspace.
# Output: <plugin>/build/generator-fabric-1.21.1.zip

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$pluginRoot = Split-Path -Parent $PSScriptRoot
$workspaceRoot = Split-Path -Parent $pluginRoot
$archiveName = 'generator-fabric-1.21.1.zip'
$output = Join-Path $pluginRoot 'build'
$archive = Join-Path $output $archiveName
$gradleProperties = Join-Path $pluginRoot 'gradle.properties'
$pluginJson = Join-Path $pluginRoot 'plugin.json'
$buildNumberFile = Join-Path $pluginRoot 'build-number.txt'

$versionLine = Select-String -LiteralPath $gradleProperties -Pattern '^plugin_version=' | Select-Object -First 1
if ($null -eq $versionLine) {
    throw "plugin_version is missing from $gradleProperties"
}
$currentVersion = $versionLine.Line.Substring('plugin_version='.Length).Trim()
$versionPattern = '^(?<mcreator>\d{4}\.\d+)-(?<major>\d+)\.(?<minor>\d+)\.(?<patch>\d+)\.(?<revision>\d+)(?<suffix>-[A-Za-z0-9.-]+)?$'
$versionMatch = [regex]::Match($currentVersion, $versionPattern)
if (-not $versionMatch.Success) {
    throw "Unsupported plugin_version format: $currentVersion"
}

$currentRevisionValue = [int64]$versionMatch.Groups['revision'].Value
$nextRevisionValue = if ($Revision -gt 0) { $Revision } else { $currentRevisionValue }
$nextPatchValue = [int]$versionMatch.Groups['patch'].Value
if ($NewDelivery) {
    $nextPatchValue++
}
$nextVersion = '{0}-{1}.{2}.{3}.{4}{5}' -f `
    $versionMatch.Groups['mcreator'].Value,
    $versionMatch.Groups['major'].Value,
    $versionMatch.Groups['minor'].Value,
    $nextPatchValue,
    $nextRevisionValue,
    $versionMatch.Groups['suffix'].Value

$updatedProperties = foreach ($line in (Get-Content -LiteralPath $gradleProperties)) {
    if ($line -match '^plugin_version=') {
        "plugin_version=$nextVersion"
    }
    else {
        $line
    }
}
Set-Content -LiteralPath $gradleProperties -Value $updatedProperties -Encoding ascii

$pluginJsonContent = Get-Content -LiteralPath $pluginJson -Raw
$pluginJsonContent = [regex]::Replace(
    $pluginJsonContent,
    '("version"\s*:\s*")[^"]+(")',
    ('${1}' + $nextVersion + '${2}')
)
Set-Content -LiteralPath $pluginJson -Value $pluginJsonContent -Encoding ascii -NoNewline
Set-Content -LiteralPath $buildNumberFile -Value $nextRevisionValue -Encoding ascii

Write-Host "Plugin version: $nextVersion"
if ($NewDelivery) {
    Write-Host "Delivery patch bumped to $nextPatchValue"
}
$gradleVersion = '9.9.2'
$gradleSha256 = '971FCD7150CA4BA04852C0B2CA0D2D0AB9468E14B03473EAB19528809914C76B'
$gradleUrls = @(
    'https://services.gradle.org/distributions/gradle-9.9.2-bin.zip',
    'https://mirrors.cloud.tencent.com/gradle/gradle-9.9.2-bin.zip',
    'https://repo.huaweicloud.com/gradle/gradle-9.9.2-bin.zip',
    'https://mirrors.aliyun.com/gradle/gradle-9.9.2-bin.zip'
)

function Test-GradleArchive {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        return $false
    }
    $hash = (Get-FileHash -Path $Path -Algorithm SHA256).Hash
    return $hash -eq $gradleSha256
}

function Expand-GradleArchive {
    param([string]$Path)

    $distributionRoot = Join-Path $workspaceRoot 'caches\gradle-dist'
    New-Item -ItemType Directory -Force -Path $distributionRoot | Out-Null
    $target = Join-Path $distributionRoot "gradle-$gradleVersion"
    if (Test-Path $target) {
        Remove-Item -Recurse -Force $target
    }
    Expand-Archive -Path $Path -DestinationPath $distributionRoot -Force

    $gradleBat = Join-Path $target 'bin\gradle.bat'
    if (-not (Test-Path $gradleBat)) {
        throw "Gradle archive did not contain the expected launcher: $gradleBat"
    }
    return $gradleBat
}

function Resolve-MCreatorRoot {
    if ($env:MCREATOR_HOME) {
        $candidate = $env:MCREATOR_HOME
        if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }
    }

    $candidate = Join-Path $workspaceRoot 'apps\MCreator20263'
    if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }

    $candidate = Join-Path $workspaceRoot '0.APPS\MCreator20263'
    if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }

    $candidate = Join-Path (Split-Path -Parent $workspaceRoot) '0.APPS\MCreator20263'
    if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }

    throw 'MCreator installation not found. Set MCREATOR_HOME or pass -Pmcreator_path=<path> to Gradle.'
}

function Resolve-Gradle {
    $extracted = Join-Path $workspaceRoot "caches\gradle-dist\gradle-$gradleVersion\bin\gradle.bat"
    if (Test-Path $extracted) { return $extracted }

    $bundled = Join-Path $workspaceRoot "reference_resources\gradle-$gradleVersion-bin.zip"
    if (Test-Path $bundled) {
        if (Test-GradleArchive $bundled) {
            Write-Host "Using bundled Gradle distribution: $bundled"
            return (Expand-GradleArchive $bundled)
        }
        Write-Warning "Bundled Gradle archive failed SHA256 validation: $bundled"
    }

    $downloadRoot = Join-Path $workspaceRoot 'caches\gradle-downloads'
    New-Item -ItemType Directory -Force -Path $downloadRoot | Out-Null
    $downloaded = Join-Path $downloadRoot "gradle-$gradleVersion-bin.zip"
    if (Test-Path $downloaded) {
        if (Test-GradleArchive $downloaded) {
            Write-Host "Using cached Gradle distribution: $downloaded"
            return (Expand-GradleArchive $downloaded)
        }
        Remove-Item -Force $downloaded
    }

    foreach ($url in $gradleUrls) {
        $partial = "$downloaded.part"
        Remove-Item -Force $partial -ErrorAction SilentlyContinue
        try {
            Write-Host "Downloading Gradle from $url"
            Invoke-WebRequest -Uri $url -OutFile $partial -TimeoutSec 45 -UseBasicParsing
            if (Test-GradleArchive $partial) {
                Move-Item -Force $partial $downloaded
                return (Expand-GradleArchive $downloaded)
            }
            Write-Warning "Gradle archive failed SHA256 validation: $url"
        } catch {
            Write-Warning "Gradle download failed from ${url}: $($_.Exception.Message)"
        } finally {
            Remove-Item -Force $partial -ErrorAction SilentlyContinue
        }
    }

    $wrapper = Join-Path $pluginRoot 'gradlew.bat'
    if (Test-Path $wrapper) {
        Write-Warning 'Falling back to the Gradle wrapper; its distribution may still require network access.'
        return $wrapper
    }

    throw "Gradle $gradleVersion is not available. Provide reference_resources/gradle-$gradleVersion-bin.zip or a Gradle wrapper."
}

$mcreatorRoot = Resolve-MCreatorRoot
$javaHome = Join-Path $mcreatorRoot 'jdk'
if (-not (Test-Path (Join-Path $javaHome 'bin\java.exe'))) {
    throw "Bundled JDK not found: $javaHome"
}

$gradle = Resolve-Gradle
$gradleUserHome = Join-Path $workspaceRoot 'caches\gradle'
New-Item -ItemType Directory -Force -Path $gradleUserHome | Out-Null

$env:JAVA_HOME = $javaHome
$env:GRADLE_USER_HOME = $gradleUserHome
$env:MCREATOR_PATH = $mcreatorRoot
$env:MCREATOR_NETWORK_PROFILE = $NetworkProfile

Push-Location $pluginRoot
try {
    & $gradle buildPlugin --console=plain --no-daemon --no-watch-fs "-PnetworkProfile=$NetworkProfile"
    if ($LASTEXITCODE -ne 0) {
        throw "Gradle buildPlugin failed with exit code $LASTEXITCODE"
    }
} finally {
    Pop-Location
}

$built = Join-Path $pluginRoot "build\dist\$archiveName"
if (-not (Test-Path $built)) {
    throw "Gradle did not produce the plugin archive: $built"
}

New-Item -ItemType Directory -Force -Path $output | Out-Null
Copy-Item $built $archive -Force

Write-Host "Plugin archive written to $archive"
