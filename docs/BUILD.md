# Build ORANGE LINUX (Debian 13 / trixie)

This project uses **Debian live-build** to generate a bootable hybrid ISO.

## 1) Requirements

### Recommended build host
- Debian 13 (trixie) or Debian 12+ (trixie preferred)
- 64-bit system
- At least 15-25 GB free disk space
- Internet connection (packages are downloaded from Debian mirrors)

### Required packages (installed automatically by `build.sh`)
- `live-build`
- `debootstrap`
- `xorriso`, `squashfs-tools`
- GRUB/ISO boot tools

## 2) Build on Linux (recommended)

From the project root:

```bash
sudo bash ./build.sh
```

What the script does:
1. Installs dependencies
2. Runs `lb clean --binary`
3. Runs `lb config`
4. Runs `lb build`

## 3) Build from Windows (WSL)

Prerequisites:
- WSL installed
- Debian WSL distro installed (`wsl --install -d Debian`)

Run in PowerShell from project folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-wsl.ps1 -Distro Debian
```

## 4) Output

After a successful build, the ISO will be in the project root, typically:

- `orange-linux-amd64.hybrid.iso`

(Exact filename can vary slightly depending on live-build version/options.)

## 5) Clean rebuild

To clean binary artifacts but keep your config:

```bash
sudo lb clean --binary
```

To clean everything (including generated config from auto scripts):

```bash
sudo lb clean --purge
```

> Note: `lb clean --purge` removes generated build state. This repo keeps source config in `auto/` and `config/`.

## 6) Common build issues

### Package not found
- Ensure you are building on Debian trixie (recommended).
- Check internet/mirror availability.
- Some package names differ across Debian releases.

### Slow build / large downloads
- First build downloads many packages.
- Use a nearby Debian mirror for faster builds.

### Permission errors
- Run with `sudo`.

### WSL path issues
- Keep the project in a path accessible to WSL.
- The `build-wsl.ps1` script converts the Windows path automatically.## 7) Build on GitHub Actions (no local Linux required)

This repo includes a workflow: `.github/workflows/build-iso.yml`.

If you push this project to GitHub:
1. Open the repo on GitHub
2. Go to **Actions** -> **Build ORANGE LINUX ISO**
3. Run workflow (or push to `main`/`master`)
4. Download the ISO from the workflow artifact (`orange-linux-iso`)

This is the easiest way to produce the real ISO when your local machine cannot run Linux build tools.
## 8) If WSL is installed but not usable on this machine

On this machine, WSL features were found disabled and then enabled, but a **Windows reboot is required** before WSL can actually run/import a distro.

After reboot, run (PowerShell as Administrator) from this project folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-wsl-build.ps1
powershell -ExecutionPolicy Bypass -File .\build-wsl.ps1 -Distro OrangeBuild
```

`setup-wsl-build.ps1` will:
- enable required WSL/VM features (if needed)
- download a Debian rootfs
- `wsl --import` a local Debian distro for building
- then you can run the normal build script
