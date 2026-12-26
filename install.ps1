# Win10Start installer.
#   powershell -ExecutionPolicy Bypass -File install.ps1
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Uninstall
param([switch]$Uninstall)

$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'Win10Start.exe'
$dir = Join-Path $env:LOCALAPPDATA 'Programs\Win10Start'
$dst = Join-Path $dir 'Win10Start.exe'
$setting = Join-Path $env:APPDATA 'topbar-start-program.txt'

function Restart-Topbar {
    $bar = Get-Process topbar -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $bar) { return }
    $path = $bar.Path
    $bar | Stop-Process -Force
    Start-Sleep -Milliseconds 800
    if ($path -and (Test-Path $path)) { Start-Process $path }
    Start-Sleep -Seconds 1
}

if ($Uninstall) {
    if (Test-Path $setting) { Remove-Item $setting -Force }
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    Restart-Topbar
    Write-Host 'Win10Start removed. The WinRust Start button opens the WinRust menu again.'
    return
}

if (-not (Test-Path $src)) { throw "Win10Start.exe not found next to install.ps1. Build it with build.bat first." }

New-Item -ItemType Directory -Force -Path $dir | Out-Null
Copy-Item $src $dst -Force
Set-Content -Path $setting -Value ('"' + $dst + '"') -Encoding ASCII

if (Get-Process rust-explorer -ErrorAction SilentlyContinue) {
    Write-Warning 'WinRust Explorer replacement (rust-explorer) is running. The native Start menu opens only when Windows Explorer (explorer.exe) is the shell. Remove the "Explorer replacement" component in the WinRust installer and keep the bar (topbar).'
}

Restart-Topbar
Write-Host "Installed: $dst"
Write-Host "Setting:   $setting"
Write-Host 'Now the WinRust Start button and the Win key open the native Windows 10 Start menu.'
Write-Host 'If the bar was not running, start it from the WinRust installer or sign out and back in.'
