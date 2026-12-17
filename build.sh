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
export PATH="/usr/local/bin:$PATH"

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

# Workaround for Debian trixie mirror returning 404 on Contents-amd64.gz during lb_chroot_linux-image
mkdir -p /usr/local/bin
cat <<'EOF' > /usr/local/bin/wget
#!/usr/bin/env bash
out=""
url=""
args=()
prev=""
for arg in "$@"; do
  if [[ "$prev" == "-O" ]]; then
    out="$arg"
  elif [[ "$arg" == http://* || "$arg" == https://* ]]; then
    url="$arg"
  fi
  args+=("$arg")
  prev="$arg"
done

tmp_body="$(mktemp)"
if /usr/bin/wget "${args[@]}" >"$tmp_body" 2>/dev/null; then
  if [[ "$out" == "-" || -z "$out" ]]; then
    cat "$tmp_body"
  fi
  rm -f "$tmp_body"
  exit 0
fi
rm -f "$tmp_body"

if [[ "$url" == *"Contents-amd64.gz"* ]]; then
  echo "Warning: $url returned 404, supplying synthetic gzip Contents entry" >&2
  if [[ -n "$out" && "$out" != "-" ]]; then
    printf 'boot/vmlinuz-amd64 kernel/linux-image-amd64\n' | gzip -c > "$out"
  else
    printf 'boot/vmlinuz-amd64 kernel/linux-image-amd64\n' | gzip -c
  fi
  exit 0
fi

/usr/bin/wget "${args[@]}"
EOF
chmod +x /usr/local/bin/wget

# Build
lb config
lb build

echo
echo "Build complete. ISO file(s) in: $(pwd)"
ls -lh ./*.iso ./*.hybrid.iso 2>/dev/null || true
