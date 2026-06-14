$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $scriptDir
$appName = 'CHATGPT'
$appSlug = 'chatgpt'
$project = Join-Path $scriptDir 'wrapper-windows\wrapper.csproj'
$publishDir = Join-Path $root 'build\publish'
$appDir = Join-Path $root "desktop\$appName"
$releaseDir = Join-Path $root 'release'

Get-Process -Name $appName -ErrorAction SilentlyContinue | Stop-Process -Force

if (-not (Test-Path $project)) {
    throw "Missing wrapper project: $project"
}

New-Item -ItemType Directory -Force -Path $publishDir, $appDir, $releaseDir | Out-Null

$env:APP_IT_PROJECT_ROOT = $root
$env:APP_NAME = $appName
$env:APP_SLUG = $appSlug

if (-not (Test-Path (Join-Path $root "assets\$appSlug-icon.png")) -and
    -not (Test-Path (Join-Path $root "assets\$appSlug-icon.svg")) -and
    -not (Test-Path (Join-Path $root 'assets\app-icon.png')) -and
    -not (Test-Path (Join-Path $root 'assets\app-icon.svg'))) {
    throw 'Missing icon source. Expected assets\chatgpt-icon.png or assets\chatgpt-icon.svg.'
}

Remove-Item -Recurse -Force $appDir -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $appDir | Out-Null

Remove-Item -Recurse -Force $publishDir -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $publishDir | Out-Null

dotnet publish $project -c Release -r win-x64 --self-contained true `
    -p:PublishSingleFile=true `
    -p:IncludeNativeLibrariesForSelfExtract=true `
    -o $publishDir
if ($LASTEXITCODE -ne 0) {
    throw 'dotnet publish failed.'
}

Copy-Item (Join-Path $publishDir '*') $appDir -Recurse -Force

$sourceExe = Join-Path $appDir 'app-it-host.exe'
$targetExe = Join-Path $appDir "$appName.exe"
if (-not (Test-Path $sourceExe)) {
    throw "Published host not found: $sourceExe"
}
Remove-Item $targetExe -Force -ErrorAction SilentlyContinue
Copy-Item -Force $sourceExe $targetExe
Remove-Item $sourceExe -Force -ErrorAction SilentlyContinue
Remove-Item (Join-Path $appDir 'app-it-host.pdb') -Force -ErrorAction SilentlyContinue

Copy-Item (Join-Path $root 'assets\offline.html') (Join-Path $appDir 'offline.html') -Force

& (Join-Path $scriptDir 'desktop-icons.ps1')
if (-not $?) {
    throw 'desktop-icons.ps1 failed.'
}

$runScript = @'
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$exe = Join-Path $PSScriptRoot 'CHATGPT.exe'
$icon = Join-Path $PSScriptRoot 'CHATGPT.ico'

if (-not (Test-Path $exe)) {
    throw "Launcher executable not found: $exe"
}

$args = @(
    '--url', 'https://openweb.mabdc.com/',
    '--title', 'CHATGPT',
    '--slug', 'chatgpt'
)

if (Test-Path $icon) {
    $args += @('--icon', $icon)
}

& $exe @args
'@
Set-Content -Path (Join-Path $appDir 'run.ps1') -Value $runScript -Encoding UTF8

$zipPath = Join-Path $releaseDir 'CHATGPT-win-x64.zip'
if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}
Compress-Archive -Path (Join-Path $appDir '*') -DestinationPath $zipPath -CompressionLevel Optimal

Write-Host "Built launcher in $appDir"
Write-Host "Release archive: $zipPath"
