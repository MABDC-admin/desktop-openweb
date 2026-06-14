$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $scriptDir
$appName = 'CHATGPT'
$appDir = Join-Path $root "desktop\$appName"
$runScript = Join-Path $appDir 'run.ps1'

if (-not (Test-Path $runScript)) {
    throw "Missing launcher script. Build first: $runScript"
}

$startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\app-it'
$desktopDir = [Environment]::GetFolderPath('Desktop')
New-Item -ItemType Directory -Force -Path $startMenuDir | Out-Null

$pwsh = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
if (-not $pwsh) {
    $pwsh = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
}

$wsh = New-Object -ComObject WScript.Shell
$targets = @(
    (Join-Path $startMenuDir "$appName.lnk"),
    (Join-Path $desktopDir "$appName.lnk")
)

foreach ($lnk in $targets) {
    $sc = $wsh.CreateShortcut($lnk)
    $sc.TargetPath = $pwsh
    $sc.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$runScript`""
    $sc.WorkingDirectory = $appDir
    $sc.Description = "$appName desktop wrapper"
    $ico = Join-Path $appDir "$appName.ico"
    $exe = Join-Path $appDir "$appName.exe"
    if (Test-Path $ico) {
        $sc.IconLocation = "$ico,0"
    } elseif (Test-Path $exe) {
        $sc.IconLocation = "$exe,0"
    }
    $sc.Save()
}

[System.Runtime.InteropServices.Marshal]::ReleaseComObject($wsh) | Out-Null
Write-Host "Installed shortcuts for $appName"
