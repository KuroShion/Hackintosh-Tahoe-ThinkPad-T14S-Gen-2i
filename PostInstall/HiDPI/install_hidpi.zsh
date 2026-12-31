#!/bin/zsh
# Author: Kuro Shion
# Installs the HiDPI display override for the ThinkPad T14s Gen 2 LEN40AD 14" 1080p panel (0x30AE:0x40AD).

set -euo pipefail

if [[ $(id -u) -ne 0 ]]; then
  echo "Run with sudo: sudo zsh $0"
  exit 1
fi

SCRIPT_DIR="${0:A:h}"
SRC="$SCRIPT_DIR/DisplayVendorID-30ae"
DST="/Library/Displays/Contents/Resources/Overrides"

mkdir -p "$DST"
rm -rf "$DST/DisplayVendorID-30ae"
cp -R "$SRC" "$DST/"
chown -R root:wheel "$DST/DisplayVendorID-30ae"
chmod 755 "$DST/DisplayVendorID-30ae"
chmod 644 "$DST/DisplayVendorID-30ae/DisplayProductID-40ad"
/usr/bin/plutil -lint "$DST/DisplayVendorID-30ae/DisplayProductID-40ad"

echo "Installed HiDPI override for LEN40AD. Reboot and select a scaled resolution in System Settings -> Displays."
echo "To undo: sudo rm -rf /Library/Displays/Contents/Resources/Overrides/DisplayVendorID-30ae"
