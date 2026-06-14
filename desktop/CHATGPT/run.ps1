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
