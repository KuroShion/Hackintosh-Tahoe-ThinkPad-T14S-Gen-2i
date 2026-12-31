# ThinkPad T14s Gen 2 Fan Control

**Author:** Kuro Shion  
Requires `YogaSMC.kext` and `SSDT-ECRW.aml` (already enabled in `EFI/OC/config.plist`).

## Option 1 — GUI (`YogaSMCNC`)
Download `YogaSMC-App-Release.dmg` from [zhen-zen/YogaSMC](https://github.com/zhen-zen/YogaSMC/releases) and drag `YogaSMCNC.app` to `/Applications` for menu bar temperature/RPM monitoring, manual fan speed (`Auto`, `0-7`, `Full Speed`), and ThinkPad DYTC mode control.

## Option 2 — Automatic Fan Curve Daemon (`t14fan`)
Requires Xcode Command Line Tools (`xcode-select --install`):

```zsh
clang -O2 -Wall -o t14fan t14fan.c -framework IOKit -framework CoreFoundation
sudo install -m 755 t14fan /usr/local/bin/t14fan
sudo install -m 644 t14fan.conf /usr/local/etc/t14fan.conf
sudo cp local.t14fan.plist /Library/LaunchDaemons/
sudo launchctl bootstrap system /Library/LaunchDaemons/local.t14fan.plist
```

### Usage
- Check temp and fan RPM: `t14fan status`
- Manual override test: `t14fan set full` / `t14fan set 7` / `t14fan set auto`
- Stop daemon (hands fan back to Lenovo auto curve): `sudo launchctl bootout system/local.t14fan`
