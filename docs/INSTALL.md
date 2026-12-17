# Install ORANGE LINUX

## 1) Create a bootable USB

Use the generated ISO (example: `orange-linux-amd64.hybrid.iso`).

### Windows
- **Rufus** (recommended): select ISO, write in DD/ISO mode as prompted
- **Ventoy**: copy ISO to Ventoy USB

### Linux
Example with `dd` (replace device carefully):

```bash
sudo dd if=orange-linux-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

> Double-check `/dev/sdX` to avoid wiping the wrong disk.

## 2) Boot modes

ORANGE LINUX image is built as a hybrid ISO for:
- Legacy BIOS boot
- UEFI boot

If one mode fails on old hardware, try the other mode.

## 3) Live Mode (recommended first)

Boot the USB and choose the live entry.

Live mode lets you test:
- display/wifi/audio
- browser performance
- touchpad/keyboard
- printer/scanner detection

## 4) Install to SSD (Calamares)

From the live desktop:
- Open **Install ORANGE LINUX** (desktop icon or menu)
- or run Calamares from the menu

Calamares supports:
- disk partitioning (automatic/manual)
- user creation
- timezone/locale
- GRUB installation
- UEFI/Legacy targets (depending on boot mode)

## 5) Recommended partitioning (low-end PCs)

For a 120 GB SSD:
- EFI System Partition: 512 MB (UEFI systems)
- Root (`/`): rest of disk (ext4)
- Swap partition: optional (ZRAM is already enabled)

ORANGE LINUX uses ZRAM by default, so a large swap partition is usually unnecessary on 4 GB RAM systems.

## 6) After install

Recommended first steps:
1. Update packages:
   ```bash
   sudo apt update && sudo apt full-upgrade
   ```
2. Open **Orange Control Center** and choose a mode (Balanced/Web/Gaming)
3. Enable Flathub (user) and install Sober/Steam if needed:
   ```bash
   flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
   flatpak install --user flathub org.vinegarhq.Sober
   ```
4. Test printers/scanners only when needed (CUPS is on-demand by design)

## 7) Notes for weak hardware (Pentium G4400 / 4GB)

- Prefer 720p video playback
- Keep browser tabs low
- Use Gaming Mode for Sober/Wine games
- Do not enable compositor unless you need it
- Keep startup apps minimal