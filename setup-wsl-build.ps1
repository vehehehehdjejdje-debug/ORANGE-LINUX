param(
  [string]$Distro = "OrangeBuild",
  [string]$InstallDir = "$env:LOCALAPPDATA\WSL\OrangeBuild",
  [string]$RootfsUrl = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.tar.xz"
)

$ErrorActionPreference = "Stop"

function Assert-Admin {
  $id = [Security.Principal.WindowsIdentity]::GetCurrent()
  $p = New-Object Security.Principal.WindowsPrincipal($id)
  if (-not $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "Run this script as Administrator."
  }
}

function Assert-Cmd($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $name"
  }
}

Assert-Admin
Assert-Cmd wsl.exe
Assert-Cmd curl.exe

$wsl = "C:\Program Files\WSL\wsl.exe"
if (-not (Test-Path $wsl)) { $wsl = "wsl.exe" }

# Ensure WSL features are enabled (may require reboot)
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart | Out-Host
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart | Out-Host

# If reboot is pending, stop here with a clear message
$rebootPending = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
                 (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')
if ($rebootPending) {
  Write-Host "WSL features were enabled but a reboot is required before continuing." -ForegroundColor Yellow
  Write-Host "Reboot Windows, then run this script again." -ForegroundColor Yellow
  exit 2
}

New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
$tmp = Join-Path $env:TEMP "debian-13-generic-amd64.tar.xz"

if (-not (Test-Path $tmp)) {
  Write-Host "Downloading Debian rootfs..." -ForegroundColor Cyan
  curl.exe -L --fail -o $tmp $RootfsUrl
}

Write-Host "Importing WSL distro '$Distro'..." -ForegroundColor Cyan
& $wsl --import $Distro $InstallDir $tmp --version 2

Write-Host "WSL distro imported. You can now build the ISO with:" -ForegroundColor Green
Write-Host "  .\build-wsl.ps1 -Distro $Distro" -ForegroundColor Green