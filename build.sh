#!/usr/bin/env bash
set -euo pipefail

# Build script for a Debian Linux host/VM (recommended: Debian 13)
# Usage:
#   sudo ./build.sh
#
# Notes:
# - Run this on Debian/Ubuntu (Debian 13 recommended).
# - It installs live-build dependencies, configures, and builds the ISO.

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run as root (sudo ./build.sh)" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y --no-install-recommends \
  live-build \
  debootstrap \
  xorriso \
  squashfs-tools \
  grub-pc-bin \
  grub-efi-amd64-bin \
  grub-efi-ia32-bin \
  mtools \
  dosfstools \
  isolinux \
  syslinux-common \
  ca-certificates \
  curl \
  git

# Ensure auto scripts are executable
chmod +x auto/* || true
find config/hooks -type f -name '*.chroot' -exec chmod +x {} \; || true
find config/hooks -type f -name '*.binary' -exec chmod +x {} \; || true

# Clean previous binary build artifacts (keeps config/ customizations)
lb clean --binary || true

# Build
lb config
lb build

echo
echo "Build complete. ISO file(s) in: $(pwd)"
ls -lh ./*.iso ./*.hybrid.iso 2>/dev/null || true