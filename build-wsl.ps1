<#
Builds the Debian ISO using WSL (Windows Subsystem for Linux).

Requirements:
- WSL installed
- A Debian/Ubuntu WSL distro installed (recommended: Debian)
- Run from Windows PowerShell

Usage:
  powershell -ExecutionPolicy Bypass -File .\build-wsl.ps1 -Distro Debian
#>
param(
  [string]$Distro = "Debian"
)

$ErrorActionPreference = "Stop"

function Assert-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $name"
  }
}

Assert-Command wsl.exe

# Check distro exists
$distros = & wsl.exe -l -q 2>$null | ForEach-Object { $_.Trim() } | Where-Object { $_ }
if (-not $distros -or ($distros -notcontains $Distro)) {
  Write-Host "WSL distro '$Distro' not found." -ForegroundColor Yellow
  Write-Host "Installed distros:" -ForegroundColor Yellow
  $distros | ForEach-Object { Write-Host " - $_" }
  Write-Host ""
  Write-Host "Install one with (example): wsl --install -d Debian" -ForegroundColor Cyan
  exit 1
}

$winPath = (Get-Location).Path
# Convert Windows path to WSL path
$wslPath = (& wsl.exe -d $Distro -- wslpath -a "$winPath").Trim()
if (-not $wslPath) { throw "Failed to convert path to WSL path." }

Write-Host "Building in WSL distro: $Distro" -ForegroundColor Green
Write-Host "Project path: $wslPath" -ForegroundColor Green

# Run build
& wsl.exe -d $Distro -- bash -lc "set -euo pipefail; cd '$wslPath'; sudo bash ./build.sh"

if ($LASTEXITCODE -ne 0) {
  throw "Build failed with exit code $LASTEXITCODE"
}

Write-Host "Done. Check the project folder for the generated .iso file." -ForegroundColor Green