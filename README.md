<p align="center">
  <img src="assets/banner.png" alt="ThinkPad T14s Gen 2i — macOS Tahoe 26 OpenCore EFI" width="100%">
</p>

# ThinkPad T14s Gen 2 (Intel) — OpenCore EFI for macOS Tahoe 26

**Author:** Kuro Shion  
**OpenCore:** `1.0.8` RELEASE (`BsxDarkSpace1` OpenCanopy theme)  
**macOS:** Tahoe `26.7.5` (`25G450`, Darwin `25.6.0`)  
**SMBIOS:** `MacBookPro16,2`

OpenCore EFI, custom ACPI tables, and post-install utilities for running **macOS Tahoe 26** on the **Lenovo ThinkPad T14s Gen 2i (11th Gen Intel Tiger Lake)** with full **Metal 4 graphics acceleration** (`XeGfx`), **Thunderbolt 4 / USB4** (`OpenUSB4`), **Wi-Fi + AirDrop + Instant Hotspot** (`ForbiddenItlwm` + `BTLEAdvFixup`), **Internal Digital Mic** (`TGLDmicJK`), **Fingerprint Reader** (`RidgeKey`), **ELAN I2C Touchpad** (native Tiger Lake GPIO interrupts), **Fan Control** (`YogaSMC` + `t14fan`), **HiDPI scaling**, and **S0ix Modern Standby sleep** (`S0ixStandby`).

---

## Tested Hardware

| Component | Model / Hardware ID |
|---|---|
| Laptop | Lenovo ThinkPad T14s Gen 2i (`20WN`) |
| CPU | Intel Core i7-1185G7 (Tiger Lake-U, 4C/8T) |
| Graphics | Intel Iris Xe 96 EU (`8086:9A49`) |
| Display | 14" 1920x1080 500-nit PrivacyGuard eDP (`LEN40AD`, `0x30AE:0x40AD`) |
| Audio | Realtek ALC257 (`10EC:0257`) + Intel SST PDM Digital Mic (`8086:A0C8`) |
| Wi-Fi & Bluetooth | Intel Wi-Fi 6 AX201 CNVi (`8086:A0F0` / `8087:0026`) |
| Ethernet | Intel I219-LM (13) (`8086:15FB`) |
| Thunderbolt 4 / USB4 | Dual Intel Tiger Lake NHI (`8086:9A1B`, `8086:9A1D`) + `TXHC` (`8086:9A13`) |
| Touchpad & Touchscreen | ELAN I2C-HID (`ELAN0676` on `I2C0 8086:A0E8`, `ELAN901C` on `I2C1 8086:A0E9`) |
| Keyboard & TrackPoint | PS/2 (`LEN0071`, `LEN0307`) |
| Camera | AzureWave Integrated RGB+IR UVC Camera (`13D3:5271` on `HS04`) |
| Fingerprint Reader | Synaptics UWP WBDI Match-on-Chip (`06CB:00F9` on `HS03`) |
| Storage | NVMe PCIe SSD (Fanxiang S500 Pro 512GB) |
| WWAN | Quectel EM120R-GL LTE (`1EAC:1001`) — disabled under macOS via ACPI |

---

## Status

### Working
- **Graphics (Metal 4):** Full acceleration via [XeGfx](https://github.com/rodgod-rr/XeGfx-intel-drivers) (`v0.3.2`) with AMFI kept ON via local `AMFIAnchor` signing, plus `XeGfxWebKit` for Safari video/WebGL. Note: `WhateverXe` leaves the `LEN40AD` PrivacyGuard panel black; `XeGfx` drives it natively via Linux `i915` + Mesa ANV.
- **Brightness & HiDPI:** Native brightness slider and Fn keys (`SSDT-PNLF` + `BrightnessKeys`), plus 14" HiDPI scaled modes (`1280x720` up to `1680x945`, including `1536x864` 125%) via `PostInstall/HiDPI`.
- **Wi-Fi, Bluetooth, AirDrop, Instant Hotspot & iCloud:** `ForbiddenItlwm` (`0.8.0-alpha.2-Tahoe`) + `IntelBluetoothFirmware` + `BlueToolFixup` + `BTLEAdvFixup` (`0.9.15-Tahoe`). Apple Watch unlock flag (`-itlawdlfakeranging`) is also included.
- **Thunderbolt 4 / USB4:** Dual 40 Gb/s buses (`Bus 0` and `Bus 1`) + native Thunderbolt Bridge (`bridge0`) via [OpenUSB4](https://github.com/yuanshuai2017/OpenUSB4) (`v0.12.1`). USB-C PD charging, USB 3.x (`TXHC`), and DP Alt Mode also work.
- **Audio & Internal Mic:** Speakers and 3.5 mm jack via `SimpleHDA` (`layout-id = 11`); dual digital mic array via `TGLDmicJK` (`-tgldmiclilu`).
- **Touchpad, Touchscreen, TrackPoint & Keyboard:** `VoodooI2C` (`dc1d2df` with native Tiger Lake-LP `0xa0e88086` + `INT34C5` GPIO interrupts) + `VoodooI2CHID` + `VoodooPS2Controller`.
- **Fingerprint Reader:** `06CB:00F9` mapped on `HS03` (`UTBMap.kext`), unlocked via [RidgeKey](https://github.com/labrouss/RidgeKey) (`v1.1.2`).
- **Webcam:** Works in FaceTime, QuickTime, Zoom, and browsers (`HS04` mapped as internal).
- **Battery, EC & Fan Control:** `VirtualSMC` + `SMCBatteryManager` + `ECEnabler` + `YogaSMC` + `SSDT-ECRW` (`YogaSMCNC` GUI or `PostInstall/FanControl/t14fan`).
- **CPU Power Management & SMBus:** Ice Lake CPUID spoof (`0x706E5`) + `SSDT-PLUG` (`_SB.PR00`) + `CPUFriend` + `CPUFriendDataProvider` + `SSDT-SBUS-MCHC`.
- **S0ix Modern Standby Sleep / Wake:** `S0ixStandby` (`v0.13.0`) + `DeepIdleInputWake` (`v1.1.1`) + `SSDT-DEEPIDLE` + `-xefbsleep -s0ixnogpureset`.

### Known Limitations / Not Working
- **Photo Booth:** Live preview may render blank even though FaceTime and QuickTime show video normally.
- **Quectel EM120R-GL LTE WWAN:** Intentionally disabled under macOS via `SSDT-WWAN-Off.aml` (no macOS driver; saves battery).
- **IR Camera (`MI_02`):** Windows Hello infrared sensor is unsupported on macOS.
- **HDMI / DisplayPort Audio:** Intel Tiger Lake display-audio codec is unsupported on macOS; use internal speakers, 3.5 mm jack, USB, or Bluetooth audio.
- **Apple FairPlay DRM:** Apple TV+ and Safari 4K Netflix do not work on Intel iGPU-only Hackintoshes (use Chrome, Brave, or Firefox for streaming).
- **Sidecar / Universal Control over Wi-Fi:** Not confirmed on `ForbiddenItlwm` (Sidecar over USB works).
- **USB4 Internal DP Tunneling & Daisy Chains:** Not implemented in `OpenUSB4` yet (standard USB-C DP Alt Mode and single-hop 40 Gb/s TB4 devices work).
- **iPhone Mirroring Function:** Not implemented and unable to fix due to missing Mac Security Cip.

---

## BIOS Settings

Press `F1` at startup:
- **Security -> Secure Boot:** `Disabled`
- **Security -> Intel SGX:** `Disabled`
- **Security -> Device Guard:** `Disabled`
- **Config -> Power -> Sleep State:** `Windows 10` (Modern Standby / S0ix, required for `S0ixStandby`)
- **Config -> Thunderbolt 4 -> Thunderbolt BIOS Assist Mode:** `Disabled`
- **Config -> CPU -> Intel Virtualization Technology / VT-d:** `Enabled` (`DisableIoMapper = true` handles VT-d)

---

## Before You Boot (Required)

1. **Generate your own SMBIOS values** for `MacBookPro16,2` using `macserial` or `GenSMBIOS`:
   ```bash
   macserial -m MacBookPro16,2 -n 1
   ```
2. Open `EFI/OC/config.plist` (and `EFI/OC/config-vesa-recovery.plist` if used) and replace the placeholders under `PlatformInfo -> Generic`:
   - `SystemSerialNumber` (`GENERATE_YOUR_OWN_SERIAL`)
   - `MLB` (`GENERATE_YOUR_OWN_MLB`)
   - `SystemUUID` (`00000000-0000-0000-0000-000000000000`) — generate with `uuidgen`
   - `ROM` (`112233445566`) — set to your Ethernet/Wi-Fi MAC address (6 bytes)
3. **Important:** Do **not** disable `VoodooPS2Mouse.kext`; on the T14s Gen 2i the internal PS/2 keyboard depends on it.
4. **Touchpad note:** `config.plist` runs `VoodooI2C` in native Tiger Lake `INT34C5` GPIO interrupt mode. If your BIOS variant does not fire GPIO interrupts, add `-vi2c-force-polling` to `boot-args`.

---

## Post-Install Steps (Inside macOS)

For initial macOS installation (before `XeGfx` is installed), you can boot directly with `config.plist` (since `device-id = FFFF0000` boots cleanly in VESA mode until `XeGfx` is installed) or temporarily rename `config-vesa-recovery.plist` to `config.plist`.

### 1. Graphics Acceleration (`XeGfx v0.3.2` with AMFI ON)
1. Download `XeGfx-0.3.2.zip` and `XeGfx-Setup-0.3.2.zip` from [rodgod-rr/XeGfx-intel-drivers](https://github.com/rodgod-rr/XeGfx-intel-drivers/releases/tag/v0.3.2).
2. Open **XeGfx Setup.app**, go to **Install -> Driver signature (with AMFI on)**, and click **Make the key...** to generate your machine's local signing CA in `/Library/Application Support/XeGfx Setup Signing/`.
3. Mount your EFI partition (e.g. `/Volumes/EFI`) and run:
   ```zsh
   sudo zsh PostInstall/Scripts/setup_xegfx_amfi.zsh /path/to/XeGfx-0.3.2.zip /Volumes/EFI
   ```
   This builds your machine-specific `XeGfxSetupAnchor.kext`, adds it to `EFI/OC/config.plist`, signs `XeGfx v0.3.2` with your local CA, and rebuilds the Auxiliary Kernel Collection while keeping AMFI enabled (required so Camera & Mic permissions work on macOS Tahoe).

### 2. Audio HAL (`SimpleHDA`)
- Install `SimpleHDA-HAL-1.0.3.pkg` from [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA/releases) if audio HAL patching is needed on your build.

### 3. Fingerprint Reader (`RidgeKey`)
- Download and install `RidgeKey-1.1.2.pkg` from [labrouss/RidgeKey](https://github.com/labrouss/RidgeKey/releases).
- Open **RidgeKey** from Applications and enroll your fingers (it only manages its own prints and does not wipe Windows Hello or BIOS prints).

### 4. Fan Control (`YogaSMC` / `t14fan`)
- **GUI:** Download `YogaSMC-App-Release.dmg` (`1.5.3`) from [zhen-zen/YogaSMC](https://github.com/zhen-zen/YogaSMC/releases) and drag `YogaSMCNC.app` to `/Applications` for menu bar RPM/temp readout, manual fan levels `0-7` / `Full Speed`, and ThinkPad DYTC mode.
- **Auto fan curve daemon:** See [PostInstall/FanControl/README.md](PostInstall/FanControl/README.md) to compile and install `t14fan`.

### 5. HiDPI Scaling (`LEN40AD` 14" 1080p Panel)
```zsh
sudo zsh PostInstall/HiDPI/install_hidpi.zsh
```
Reboot and pick your preferred scaled resolution (e.g. `1536x864`) in **System Settings -> Displays**.

### 6. S0ix Modern Standby Sleep
```zsh
sudo zsh PostInstall/Scripts/configure_s0ix.zsh
```
Optionally install `S0ixStandby-0.13.0.pkg` from [labrouss/S0ixStandby](https://github.com/labrouss/S0ixStandby/releases) for the sleep-depth menu bar monitor.

---

## Updating macOS

Before installing any incremental macOS software update:
1. Temporarily set `BTLEAdvFixup.kext` to `Enabled = false` and remove `-btleadv`, `-btleadvlocalkeys`, and `-btleadvirklist` from `boot-args` (patched `bluetoothd` pages can cause incremental macOS updates to fail).
2. After the update completes, re-run `PostInstall/Scripts/setup_xegfx_amfi.zsh` if the update replaced kernel collections, then re-enable `BTLEAdvFixup.kext` and the `-btleadv*` flags.

---

## Repository Structure

- `EFI/` — Ready-to-use OpenCore `1.0.8` EFI (with sanitized SMBIOS placeholders) + `config-vesa-recovery.plist`
- `ACPI-Sources/` — ASL `.dsl` source files for all 10 compiled SSDTs in `EFI/OC/ACPI/`
- `PostInstall/HiDPI/` — Display override plist and installer for the `LEN40AD` (`0x30AE:0x40AD`) panel
- `PostInstall/FanControl/` — ThinkPad EC fan controller (`t14fan`) source, config, and LaunchDaemon
- `PostInstall/Scripts/` — Post-install scripts for `XeGfx` + local `AMFIAnchor` signing and `S0ixStandby` `pmset`

---

## Credits

- **Repository Author & Maintainer:** Kuro Shion
- [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) & [Acidanthera](https://github.com/acidanthera) (`Lilu`, `VirtualSMC`, `CPUFriend`, `NVMeFix`, `IntelMausi`, `BrcmPatchRAM`, `BrightnessKeys`, `VoodooPS2`, `WhateverGreen`)
- [rodgod-rr/XeGfx-intel-drivers](https://github.com/rodgod-rr/XeGfx-intel-drivers) for Intel Xe Linux `i915` + Mesa ANV Metal 4 graphics
- [b00t0x/AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) for local CA signing with AMFI enabled
- [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) & [OpenIntelWireless](https://github.com/OpenIntelWireless) for Wi-Fi, Bluetooth, AirDrop & Instant Hotspot
- [yuanshuai2017/OpenUSB4](https://github.com/yuanshuai2017/OpenUSB4) for native Intel Tiger Lake Thunderbolt 4 / USB4
- [labrouss/S0ixStandby](https://github.com/labrouss/S0ixStandby) & [labrouss/RidgeKey](https://github.com/labrouss/RidgeKey) for S0ix sleep and Match-on-Chip fingerprint support
- [laobamac/SimpleHDA](https://github.com/laobamac/SimpleHDA) & [Jeffrey-tech14/TGLDmicJK](https://github.com/Jeffrey-tech14/TGLDmicJK) for Tahoe audio and internal SST digital microphone
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C), [USBToolBox](https://github.com/USBToolBox/kext), [1Revenger1/ECEnabler](https://github.com/1Revenger1/ECEnabler), and [zhen-zen/YogaSMC](https://github.com/zhen-zen/YogaSMC)
- [BrunoBBS/thinkpad-T14-Gen2-hackintosh](https://github.com/BrunoBBS/thinkpad-T14-Gen2-hackintosh) for `t14fan` and ThinkPad Gen 2 tweaks
- [blackosx/BsxDarkSpace1](https://github.com/blackosx/BsxDarkSpace1) for the OpenCanopy GUI theme
