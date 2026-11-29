# Installs the built plugin into MCreator 2026.3 and the QA plugin archive.
# Environment overrides: MCREATOR_HOME, QA_PLUGIN_ARCHIVE.

$ErrorActionPreference = 'Stop'

$pluginRoot = Split-Path -Parent $PSScriptRoot
$repoRoot = Split-Path -Parent $pluginRoot
$archiveName = 'generator-fabric-1.21.1.zip'
$source = Join-Path $pluginRoot "build\$archiveName"

if (-not (Test-Path $source)) {
    throw "Plugin archive not found: $source. Run tools\build-plugin.ps1 first."
}

$mcreatorRoot = if ($env:MCREATOR_HOME -and (Test-Path (Join-Path $env:MCREATOR_HOME 'mcreator.exe'))) {
    $env:MCREATOR_HOME
} else {
    Join-Path $repoRoot 'apps\MCreator20263'
}
if (-not (Test-Path (Join-Path $mcreatorRoot 'mcreator.exe'))) {
    throw "MCreator installation not found: $mcreatorRoot"
}

$qaRoot = if ($env:QA_PLUGIN_ARCHIVE) { $env:QA_PLUGIN_ARCHIVE } else { 'B:\QA\Documents\我的世界Minecraft\创建的Mcreator插件' }
$qaVersionDir = Join-Path $qaRoot '2026.3'

$destinations = @(
    (Join-Path $mcreatorRoot 'plugins'),
    $qaVersionDir
)

foreach ($destination in $destinations) {
    New-Item -ItemType Directory -Force -Path $destination | Out-Null
    $target = Join-Path $destination $archiveName
    Copy-Item $source $target -Force
    $hash = (Get-FileHash $target -Algorithm SHA256).Hash
    Write-Host "Installed $target (SHA256 $hash)"
}
