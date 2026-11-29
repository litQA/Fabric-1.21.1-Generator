# Builds the generator plugin archive through the Gradle project in the plugin workspace.
# Output: <plugin>/build/generator-fabric-1.21.1.zip

$ErrorActionPreference = 'Stop'

$pluginRoot = Split-Path -Parent $PSScriptRoot
$workspaceRoot = Split-Path -Parent $pluginRoot
$archiveName = 'generator-fabric-1.21.1.zip'
$output = Join-Path $pluginRoot 'build'
$archive = Join-Path $output $archiveName
$gradleVersion = '9.9.2'

function Resolve-MCreatorRoot {
    if ($env:MCREATOR_HOME) {
        $candidate = $env:MCREATOR_HOME
        if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }
    }

    $candidate = Join-Path $workspaceRoot 'apps\MCreator20263'
    if (Test-Path (Join-Path $candidate 'mcreator.exe')) { return (Resolve-Path $candidate).Path }

    throw 'MCreator installation not found. Set MCREATOR_HOME or pass -Pmcreator_path=<path> to Gradle.'
}

function Resolve-Gradle {
    $extracted = Join-Path $workspaceRoot "caches\gradle-dist\gradle-$gradleVersion\bin\gradle.bat"
    if (Test-Path $extracted) { return $extracted }

    $distribution = Join-Path $workspaceRoot "reference_resources\gradle-$gradleVersion-bin.zip"
    if (Test-Path $distribution) {
        New-Item -ItemType Directory -Force -Path (Join-Path $workspaceRoot 'caches\gradle-dist') | Out-Null
        Expand-Archive -Path $distribution -DestinationPath (Join-Path $workspaceRoot 'caches\gradle-dist') -Force
        if (Test-Path $extracted) { return $extracted }
    }

    $wrapper = Join-Path $pluginRoot 'gradlew.bat'
    if (Test-Path $wrapper) { return $wrapper }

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

Push-Location $pluginRoot
try {
    & $gradle buildPlugin --console=plain --no-daemon --no-watch-fs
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
