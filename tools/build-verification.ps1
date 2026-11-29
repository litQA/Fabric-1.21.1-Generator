# Compiles a generated verification workspace against Minecraft 1.21.1, Fabric Loader 0.20.1 and
# Fabric API 0.116.18. All Gradle state stays inside the repository caches folder.

$ErrorActionPreference = 'Stop'

$pluginRoot = Split-Path -Parent $PSScriptRoot
$repoRoot = Split-Path -Parent $pluginRoot
$mcreatorRoot = if ($env:MCREATOR_HOME -and (Test-Path (Join-Path $env:MCREATOR_HOME 'jdk\bin\java.exe'))) {
    $env:MCREATOR_HOME
} else {
    Join-Path $repoRoot 'apps\MCreator20263'
}

$workspace = Join-Path $repoRoot 'workspace\test-1.21.1'
$gradle = Join-Path $repoRoot 'caches\gradle-dist\gradle-9.9.2\bin\gradle.bat'
$agent = Join-Path $pluginRoot 'tools\sandbox\zip-writable-agent.jar'

if (-not (Test-Path $gradle)) {
    throw "Local Gradle 9.9.2 distribution is not extracted: $gradle"
}
if (-not (Test-Path $agent)) {
    throw "Zip writable agent is missing: $agent"
}
if (-not (Test-Path $workspace)) {
    throw "Verification workspace is missing: $workspace"
}

$env:JAVA_HOME = Join-Path $mcreatorRoot 'jdk'
$env:GRADLE_USER_HOME = Join-Path $repoRoot 'caches\gradle'

# The DSH Windows sandbox runs processes at low integrity, where Files.isWritable() reports false for
# writable paths. The agent keeps the JDK zip file system writable so that Loom can write its caches.
# The Gradle distribution also needs the DefaultSettingsPreparer writability check patched, see
# tools/sandbox/PatchGradle.java.

Push-Location $workspace
try {
    & $gradle build --console=plain --no-daemon --no-watch-fs
    if ($LASTEXITCODE -ne 0) {
        throw 'Gradle build failed'
    }
} finally {
    Pop-Location
}

Write-Host 'Verification workspace compiled successfully.'
