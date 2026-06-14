$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$name = 'CHATGPT'
$procs = Get-Process -Name $name -ErrorAction SilentlyContinue
if (-not $procs) {
    Write-Host "$name is not running."
    exit 0
}

$procs | Stop-Process -Force
Write-Host "Stopped $name"
