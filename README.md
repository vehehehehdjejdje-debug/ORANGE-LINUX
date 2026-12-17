# ORANGE LINUX - Debian-based Ultra Lightweight Gaming & Web OS

This repository contains a **Debian Live Build** project that builds a bootable/installable ISO for **ORANGE LINUX**.

## What is included

- **Base:** Debian 13 (trixie) Stable, amd64
- **Desktop:** Fluxbox (lightweight) + Tint2 panel + Rofi launcher + PCManFM
- **Display manager:** LightDM
- **Audio:** PipeWire
- **Networking:** NetworkManager
- **Browser:** Firefox ESR (with conservative policies)
- **Gaming stack (Debian packages):** GameMode, MangoHud, Wine, Vulkan/VA-API tools
- **Roblox path:** Flatpak + helper in Orange Control Center to install **Sober** (`org.vinegarhq.Sober`) from Flathub
- **Installer:** Calamares (Live Mode + install to SSD)
- **System tuning:** ZRAM (zstd), low-RAM sysctl defaults, service minimization, CPU mode switcher
- **Printing/Scanning:** CUPS + system-config-printer + SANE/simple-scan (CUPS service disabled by default, socket enabled)

> Note: This project builds a real Debian-based OS image. It is **not** a mockup.

## Important environment limitation

I could **not generate the final `.iso` binary in this current Windows session** because no Linux build toolchain is available here (no Docker/Podman and no installed WSL distro).  
What is provided here is a complete, buildable project. You can build the ISO on a Debian/Ubuntu machine (or in WSL Debian).

---

## Build the ISO (recommended: Debian 13 host/VM)

### Option A: Build on Debian/Ubuntu Linux

```bash
sudo bash ./build.sh
```

The script installs required packages (`live-build`, `debootstrap`, etc.), runs `lb config`, and builds the image.

Output (in project root):
- `orange-linux-amd64.hybrid.iso` (name may include version suffix depending on live-build)

### Option B: Build from Windows via WSL

1. Install a Debian WSL distro (if needed):
   ```powershell
   wsl --install -d Debian
   ```
2. Run the build wrapper from this folder:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\build-wsl.ps1 -Distro Debian

If WSL says a reboot/feature is required (common on fresh systems), run:
``powershell
 powershell -ExecutionPolicy Bypass -File .\setup-wsl-build.ps1
 powershell -ExecutionPolicy Bypass -File .\build-wsl.ps1 -Distro OrangeBuild
``
   ```

---

### Option C: Build on GitHub Actions (easiest if local machine cannot build)

This project includes `.github/workflows/build-iso.yml`.

1. Push this folder to a GitHub repository
2. Open **Actions** -> **Build ORANGE LINUX ISO** -> **Run workflow**
3. Download the `orange-linux-iso` artifact (contains the built `.iso`)

This produces a real ISO without needing local WSL/Docker.
---

## What the build produces

A hybrid ISO that can be:
- booted in **Live Mode** (try without installing)
- written to USB (Rufus/Ventoy/`dd`)
- used to install to SSD via **Calamares**

Boot targets include BIOS/Legacy and UEFI (hybrid image + GRUB EFI binaries).

---

## Default user / login (Live)

Live-build defaults (configured in `auto/config`):
- User: `liveuser`
- Password: set by live-config during boot (if prompted, check live boot screen docs; in many Debian live images the live user may auto-login depending on environment)

If needed, you can customize live user behavior in `auto/config` and live-build hooks.

---

## ORANGE LINUX features (implemented in config)

### Desktop (lightweight)
- Fluxbox session with orange/black theme
- Tint2 panel
- Rofi launcher (`Win+R` or menu)
- PCManFM file manager
- XFCE Terminal + Mousepad
- No GNOME/KDE

### Orange Control Center
A lightweight GTK3 app: `orange-control-center`
- Switch modes: **Gaming / Web / Balanced**
- Shows CPU/RAM/swap/load/temp and service status
- Start/stop/enable common services (CUPS, Avahi, Bluetooth)
- Quick actions (launch browser, install Sober/Steam Flatpak, open tools)

### Modes (safe defaults)
`orange-mode` (root) changes only safe settings:
- CPU governor (`performance` for gaming, `schedutil/ondemand` for others when available)
- `vm.swappiness` (keeps high swappiness suitable for ZRAM)
- stops non-essential services like `packagekit` (best-effort)
- does **not** disable security features
- does **not** apply risky kernel/OC tweaks

### Gaming / performance
- `gamemode`, `mangohud`, `wine`, `winetricks` (Debian packages)
- Mesa Vulkan + VA-API packages for Intel/AMD
- MangoHud config in `/etc/skel/.config/MangoHud/MangoHud.conf`
- Helper wrapper: `orange-gamemode-run <cmd>`

#### Roblox (Sober)
Roblox native Linux support is not official. ORANGE LINUX uses the practical route:
- Flatpak installed
- Orange Control Center button to install **Sober** from Flathub
- Menu shortcut for `org.vinegarhq.Sober`

Compatibility depends on upstream Sober/Roblox changes.

#### 32-bit Windows games / Wine
The base ISO is amd64-only for size/stability. For some 32-bit games, enable multiarch after install:
```bash
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install wine32:i386 libgl1:i386 mesa-vulkan-drivers:i386
```

### Web optimization (practical, no fake claims)
- Firefox ESR included
- Policies disable Pocket/telemetry/promotions (where supported by ESR policy set)
- Tips script: `orange-browser-tips`
- Recommended manual tuning for weak PCs: 720p YouTube, few extensions, few tabs

### Low-RAM / system tuning
- ZRAM via `systemd-zram-generator` (`/etc/systemd/zram-generator.conf.d/10-orange.conf`)
- Sysctl tuning in `/etc/sysctl.d/99-orange-linux.conf`
- PipeWire (lighter modern stack than PulseAudio in many setups)
- No heavy desktop environment
- CUPS service disabled by default (socket enabled for on-demand activation)
- Bluetooth disabled by default (can be enabled in Control Center)
- `fstrim.timer` enabled for SSD maintenance (safe periodic TRIM)

---

## Printing & Scanning

Included:
- CUPS, cups-filters
- system-config-printer
- SANE utils + Simple Scan
- Avahi daemon for network printer discovery (can be disabled)

Design choice (lightweight):
- `cups.service` is disabled by default
- `cups.socket` is enabled (on-demand activation)
- No mass auto-install of vendor drivers

Install extra vendor drivers only when needed.

---

## Project layout

- `auto/config` - live-build main configuration
- `auto/clean` - clean helper
- `config/package-lists/*.chroot` - package selections
- `config/hooks/normal/*.chroot` - build-time chroot customizations
- `config/includes.chroot/` - files copied into the target filesystem
- `config/includes.chroot/usr/local/bin/` - Orange helper scripts
- `config/includes.chroot/usr/local/bin/orange-control-center` - GUI control center
- `docs/` - documentation

---

## Docs

- `docs/BUILD.md` - build instructions
- `docs/INSTALL.md` - install/USB instructions
- `docs/TESTING.md` - test checklist for target hardware
- `docs/ARCHITECTURE.md` - design and technical decisions

## License / Notes

- Debian packages are from Debian repositories and follow their respective licenses.
- ORANGE LINUX scripts/configs in this project can be adapted for your use.
- Do not claim benchmark results without testing on target hardware.