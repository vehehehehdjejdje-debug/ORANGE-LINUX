# ORANGE LINUX - Testing Checklist

Target reference hardware (minimum target):
- Intel Pentium G4400 (2C/2T)
- 4 GB RAM
- 120 GB SSD
- Intel HD Graphics 510 (integrated)
- No discrete GPU

> Do not publish performance claims without actual measurements on this hardware (or clearly state test conditions).

## 1. Build validation (on Debian build host)

- [ ] `sudo bash ./build.sh` completes successfully
- [ ] ISO is generated in project root
- [ ] ISO size is reasonable for included packages (record size)
- [ ] Checksum file generated (SHA256)

## 2. Boot / install tests

### Live boot
- [ ] Boots in UEFI mode
- [ ] Boots in Legacy BIOS mode
- [ ] Reaches LightDM/login or desktop session
- [ ] Fluxbox desktop loads (wallpaper, panel, menu, keyboard shortcuts)
- [ ] NetworkManager works (wired/wifi)
- [ ] Audio works (PipeWire)

### Installer (Calamares)
- [ ] Calamares launches from desktop/menu
- [ ] Automatic partitioning works on test SSD/VM disk
- [ ] Manual partitioning works (ext4)
- [ ] User creation works
- [ ] Timezone/keyboard/locale settings work
- [ ] GRUB installs (UEFI)
- [ ] GRUB installs (Legacy BIOS)
- [ ] Installed system boots

## 3. Resource usage (record actual numbers)

Measure after clean boot to desktop (no browser open):

- [ ] RAM idle (MB): ______
- [ ] CPU idle (%): ______
- [ ] Swap/ZRAM active: ______
- [ ] Boot time (to desktop): ______ seconds
- [ ] Running services count: `systemctl --type=service --state=running | wc -l`

Commands:
```bash
free -h
htop
systemd-analyze
systemd-analyze blame | head -n 20
swapon --show
```

## 4. Web tests

### Firefox ESR
- [ ] Firefox launches
- [ ] YouTube 720p playback is smooth enough (record observations)
- [ ] Hardware acceleration/VA-API status checked (`about:support`, `vainfo`)
- [ ] 5-10 tabs open without crash (note RAM)
- [ ] WebGL test page runs (https://webglsamples.org/aquarium/aquarium.html)
- [ ] WebAssembly demo loads

### Suggested manual checks
- [ ] Twitch stream playback
- [ ] Discord Web login/UI opens
- [ ] No unnecessary extensions installed by default

## 5. Gaming tests

### Local Linux/OpenGL/Vulkan checks
- [ ] `glxinfo -B` works
- [ ] `vulkaninfo --summary` works (or reports expected result)
- [ ] `mangohud glxgears` runs
- [ ] `gamemoded -s` reports status

### Wine
- [ ] `winecfg` opens
- [ ] Simple Windows app runs (record app name)

### Roblox via Sober (Flatpak)
- [ ] Flathub user remote can be added
- [ ] `org.vinegarhq.Sober` installs
- [ ] Sober launches
- [ ] Roblox login/game launch tested (record result)
- [ ] Input latency/stutter observations recorded

> Roblox/Sober compatibility may change due to upstream/platform updates. Document exact versions and date.

## 6. Stability / thermals

- [ ] 30+ minute mixed use session (browser + file manager + terminal)
- [ ] No random freezes/crashes
- [ ] CPU temperature observed (`sensors` / Control Center)
- [ ] No runaway background process

## 7. Printing / scanning

- [ ] CUPS socket/service starts when needed
- [ ] `system-config-printer` opens
- [ ] USB printer detected (if available)
- [ ] Network printer detected (if available)
- [ ] Test page/PDF print
- [ ] Simple Scan detects scanner (if available)
- [ ] Scan to PDF/PNG works

## 8. Orange Control Center

- [ ] App launches
- [ ] Gaming/Web/Balanced modes switch successfully
- [ ] CPU/RAM/temp/status refresh works
- [ ] Service start/stop buttons work (with auth)
- [ ] Sober/Steam install helpers open terminal commands
- [ ] Calamares/GParted launchers work

## 9. Regression checklist after changes

- [ ] ISO still builds
- [ ] Live session still boots
- [ ] No broken desktop shortcuts
- [ ] No broken package names in lists
- [ ] No shell script syntax errors (`bash -n`)