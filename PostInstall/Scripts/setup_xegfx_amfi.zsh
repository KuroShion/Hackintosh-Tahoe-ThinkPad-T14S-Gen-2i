#!/bin/zsh
# Author: Kuro Shion
# Installs/updates XeGfx with local AMFIAnchor signing (keeps AMFI ON on macOS Tahoe 26).
# Usage: sudo zsh setup_xegfx_amfi.zsh /path/to/XeGfx-0.3.2.zip /Volumes/EFI

set -euo pipefail

if [[ $(id -u) -ne 0 ]]; then
  echo "Run with sudo: sudo zsh $0 /path/to/XeGfx-0.3.2.zip /Volumes/EFI"
  exit 1
fi

if [[ $# -lt 2 ]]; then
  echo "Usage: sudo zsh $0 <path-to-XeGfx-zip> <mounted-EFI-volume>"
  echo "Example: sudo zsh $0 ~/Downloads/XeGfx-0.3.2.zip /Volumes/EFI"
  exit 1
fi

ZIP="$1"
EFI_VOL="$2"
KEY_DIR="/Library/Application Support/XeGfx Setup Signing"
ROOT_PEM="$KEY_DIR/root.pem"
SIGN_SH="$KEY_DIR/sign.sh"
ANCHOR_KEXT="$EFI_VOL/EFI/OC/Kexts/XeGfxSetupAnchor.kext"
OC_CFG="$EFI_VOL/EFI/OC/config.plist"

if [[ ! -f "$ZIP" ]]; then
  echo "ERROR: XeGfx zip not found: $ZIP"
  exit 1
fi

if [[ ! -f "$OC_CFG" ]]; then
  echo "ERROR: OpenCore config.plist not found at: $OC_CFG"
  echo "Mount your EFI partition first and pass its mount path."
  exit 1
fi

if [[ ! -f "$ROOT_PEM" || ! -x "$SIGN_SH" ]]; then
  echo "ERROR: Local signing key not found at: $KEY_DIR"
  echo "Open XeGfx Setup.app -> Install -> Driver signature (with AMFI on) -> 'Make the key...' first."
  exit 1
fi

echo "=== [1/4] Extracting SKID & SPKI from local CA root.pem ==="
SKID_HEX=$(/usr/bin/openssl x509 -in "$ROOT_PEM" -noout -text | /usr/bin/awk '/Subject Key Identifier/{getline; gsub(/[^0-9A-Fa-f]/,""); print; exit}')
if [[ ${#SKID_HEX} -ne 40 ]]; then
  echo "ERROR: Unexpected SKID length (${#SKID_HEX}): $SKID_HEX"
  exit 1
fi
SKID_B64=$(printf '%s' "$SKID_HEX" | /usr/bin/xxd -r -p | /usr/bin/base64)
SPKI_B64=$(/usr/bin/openssl x509 -in "$ROOT_PEM" -pubkey -noout | /usr/bin/openssl pkey -pubin -outform DER | /usr/bin/base64)

echo "=== [2/4] Generating XeGfxSetupAnchor.kext in $EFI_VOL/EFI/OC/Kexts ==="
rm -rf "$ANCHOR_KEXT"
mkdir -p "$ANCHOR_KEXT/Contents"
cat > "$ANCHOR_KEXT/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleIdentifier</key>
	<string>io.github.rodgod-rr.XeGfxSetupAnchor</string>
	<key>CFBundleName</key>
	<string>XeGfxSetupAnchor</string>
	<key>CFBundlePackageType</key>
	<string>KEXT</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0.0</string>
	<key>CFBundleVersion</key>
	<string>1.0.0</string>
	<key>IOKitPersonalities</key>
	<dict>
		<key>io.github.rodgod-rr.XeGfxSetupAnchor</key>
		<dict>
			<key>AMFIAnchorConfig</key>
			<dict>
				<key>Anchors</key>
				<dict>
					<key>XeGfxSetup</key>
					<dict>
						<key>Enabled</key>
						<true/>
						<key>SKID</key>
						<data>${SKID_B64}</data>
						<key>SPKI</key>
						<data>${SPKI_B64}</data>
					</dict>
				</dict>
				<key>SchemaVersion</key>
				<integer>1</integer>
			</dict>
			<key>AMFIAnchorProviderID</key>
			<string>io.github.rodgod-rr.XeGfxSetupAnchor</string>
			<key>CFBundleIdentifier</key>
			<string>org.b00t0x.AMFIAnchor</string>
			<key>IOClass</key>
			<string>AMFIAnchorProvider</string>
			<key>IOMatchCategory</key>
			<string>io.github.rodgod-rr.XeGfxSetupAnchor</string>
			<key>IOProviderClass</key>
			<string>IOResources</string>
			<key>IOResourceMatch</key>
			<string>IOKit</string>
		</dict>
	</dict>
	<key>OSBundleLibraries</key>
	<dict>
		<key>org.b00t0x.AMFIAnchor</key>
		<string>0.1.0</string>
	</dict>
	<key>OSBundleRequired</key>
	<string>Root</string>
</dict>
</plist>
EOF
/usr/bin/plutil -lint "$ANCHOR_KEXT/Contents/Info.plist"

echo "=== [3/4] Ensuring XeGfxSetupAnchor.kext is enabled in config.plist ==="
/usr/bin/python3 - "$OC_CFG" <<'PY'
import plistlib, sys
cfg_path = sys.argv[1]
with open(cfg_path, "rb") as f:
    cfg = plistlib.load(f)
kadd = cfg["Kernel"]["Add"]
found = False
for k in kadd:
    if k.get("BundlePath") == "XeGfxSetupAnchor.kext":
        k["Enabled"] = True
        found = True
if not found:
    entry = {
        "Arch": "x86_64",
        "BundlePath": "XeGfxSetupAnchor.kext",
        "Comment": "Local XeGfx Setup AMFIAnchor CA (keeps AMFI ON)",
        "Enabled": True,
        "ExecutablePath": "",
        "MaxKernel": "25.99.99",
        "MinKernel": "20.0.0",
        "PlistPath": "Contents/Info.plist",
    }
    insert_at = 2
    for idx, k in enumerate(kadd):
        if k.get("BundlePath") == "AMFIAnchor.kext":
            insert_at = idx + 1
            break
    kadd.insert(insert_at, entry)
with open(cfg_path, "wb") as f:
    plistlib.dump(cfg, f, sort_keys=True)
print("Updated", cfg_path)
PY

echo "=== [4/4] Signing & installing XeGfx and rebuilding AuxKC ==="
rm -rf /tmp/xegfx_install
mkdir -p /tmp/xegfx_install
/usr/bin/ditto -x -k "$ZIP" /tmp/xegfx_install
PKG_DIR=$(find /tmp/xegfx_install -maxdepth 2 -name instalar.sh -exec dirname {} \; | head -n 1)
if [[ -z "$PKG_DIR" ]]; then
  echo "ERROR: instalar.sh not found inside $ZIP"
  exit 1
fi
(
  cd "$PKG_DIR"
  ASSINA="$SIGN_SH" /bin/bash ./instalar.sh instalar
)
rm -rf /tmp/xegfx_install
sync

echo ""
echo "Done. Reboot macOS to boot with XeGfx Metal 4 acceleration and AMFI ON."
