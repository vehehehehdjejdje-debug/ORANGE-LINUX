# ORANGE LINUX - Architecture

## Overview

ORANGE LINUX is a Debian Stable (trixie) live-build project that produces a bootable hybrid ISO for low-end x86_64 PCs.

Design goals:
- low RAM/CPU usage
- stable gaming/web desktop
- practical installer (Calamares)
- safe, reversible system tuning

## Base

- Debian 13 (trixie), amd64
- Linux kernel: `linux-image-amd64` (Debian stable kernel)
- Init: systemd
- Package manager: APT
- Extra app delivery: Flatpak
- Bootloader: GRUB (EFI) + SYSLINUX (legacy BIOS) via live-build hybrid image
- Installer: Calamares (`calamares`, `calamares-settings-debian`)

## Desktop stack (lightweight)

- X11 (`xorg`)
- Display manager: LightDM + lightdm-gtk-greeter
- Window manager/session: Fluxbox
- Panel: Tint2
- Launcher: Rofi
- File manager: PCManFM
- Terminal: XFCE Terminal
- Text editor: Mousepad
- Notifications: dunst
- PolicyKit agent: lxpolkit
- Compositor: Picom (installed, **not autostarted** by default)

This avoids GNOME/KDE and keeps idle resource usage lower.

## Package selection strategy

Package lists are split by purpose:
- `config/package-lists/base.list.chroot` - core OS, desktop, drivers, utilities
- `config/package-lists/gaming.list.chroot` - Wine/GameMode/MangoHud/Vulkan/VA-API
- `config/package-lists/apps.list.chroot` - Flatpak/portals and Python GTK deps for Control Center
- `config/package-lists/printing.list.chroot` - CUPS/SANE/printing tools

`--apt-recommends false` is used to reduce bloat. Packages are added explicitly.

## Build-time customization

### Hooks (`config/hooks/normal/`)
- `010-permissions.chroot` - ensures scripts/desktop entries are executable
- `020-system-tweaks.chroot` - enables NetworkManager, disables CUPS service (keeps socket), disables bluetooth by default, sets graphical target
- `030-branding.chroot` - sets ORANGE LINUX branding in `/etc/os-release` and creates desktop shortcuts in `/etc/skel`
- `040-postinstall-helper.chroot` - installs `/usr/local/bin/orange-postinstall` helper

### Included files (`config/includes.chroot/`)
Files are copied into the live/install target filesystem.

Key paths:
- `/etc/skel/.fluxbox/` - Fluxbox session config
- `/etc/skel/.config/tint2/tint2rc` - panel
- `/etc/skel/.config/rofi/config.rasi` - launcher
- `/etc/skel/.config/picom/picom.conf` - optional compositor config
- `/etc/skel/.config/MangoHud/MangoHud.conf` - HUD defaults
- `/usr/local/bin/orange-*` - system helpers and GUI control center
- `/usr/share/orange-linux/` - wallpaper/assets
- `/usr/lib/firefox-esr/distribution/policies.json` - Firefox ESR policies
- `/etc/systemd/zram-generator.conf.d/10-orange.conf` - ZRAM config
- `/etc/sysctl.d/99-orange-linux.conf` - low-RAM kernel tuning
- `/usr/share/polkit-1/actions/org.orange-linux.orange-mode.policy` - polkit policy

## Runtime components (ORANGE custom)

### `orange-mode`
Safe mode switcher (root):
- `gaming`: performance CPU governor (best effort), keeps safe swappiness
- `web`: schedutil/ondemand (best effort)
- `balanced`: schedutil/ondemand
- `status`: shows current mode/governor/swappiness/zram/cups state

No overclocking, no security disabling, no destructive disk tweaks.

### `orange-control-center`
Lightweight Python GTK3 app (no daemon) that provides:
- mode switching via `pkexec orange-mode`
- CPU/RAM/temp/load/swap status
- basic service management (CUPS/Avahi/Bluetooth)
- quick launchers and install helpers (Sober/Steam Flatpak)

### `orange-gamemode-run`
Wrapper that launches commands with `gamemoderun` and/or `mangohud` when available.

### `orange-healthcheck`
Read-only diagnostics for support/testing.

## Gaming strategy

- Native Linux games: Mesa/Vulkan + GameMode + MangoHud
- Windows games: Wine/Winetricks (32-bit support requires post-install i386 multiarch)
- Roblox: Sober Flatpak (upstream compatibility dependent)
- Steam/Proton: optional via Flatpak

The OS provides drivers/runtime and safe defaults; it does not claim unsupported compatibility.

## Web/video strategy

- Firefox ESR default browser
- Conservative policy file (disable Pocket/telemetry promos where supported)
- VA-API packages for Intel (`intel-media-va-driver`, `i965-va-driver`)
- User guidance for 720p on weak CPUs/iGPUs

No fake "turbo" claims; actual acceleration depends on hardware/driver support.

## Low-RAM strategy

- Fluxbox + light apps
- ZRAM (zstd) via systemd-zram-generator
- modest sysctl tuning for 4 GB systems
- CUPS service disabled by default (socket enabled)
- Bluetooth disabled by default
- no heavy desktop services

## Printing/scanning

- CUPS + cups-filters + system-config-printer
- SANE + simple-scan
- Avahi for network discovery
- on-demand design: CUPS socket enabled, service not forced at boot

## Security/stability principles

- Debian stable base
- no random "debloat" scripts that break dependencies
- no disabling AppArmor/SELinux-style protections (Debian defaults remain)
- scripts use `set -e` / explicit error handling
- reversible mode switching

## Known limitations

- Final ISO must be built on a Debian/Ubuntu (or WSL Debian) environment with live-build.
- Hardware-specific performance results depend on real testing.
- Roblox/Sober/anti-cheat compatibility can change upstream.
- 32-bit Wine gaming needs i386 multiarch post-install.