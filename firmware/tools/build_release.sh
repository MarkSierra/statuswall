#!/usr/bin/env bash
# Baut die Firmware und legt die Dateien für den Browser-Installer in ../installer/firmware ab.
#   statuswall-factory.bin  komplettes Abbild (Erstinstallation über den Browser, Offset 0)
#   statuswall-update.bin   nur die App (Update über die Weboberfläche der StatusWall)
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${SW_VERSION:-dev}"
export SW_VERSION="$VERSION"
pio run -e esp32c3

B=.pio/build/esp32c3
OUT=../installer/firmware
mkdir -p "$OUT"
BOOT_APP0="${PLATFORMIO_CORE_DIR:-$HOME/.platformio}/packages/framework-arduinoespressif32/tools/partitions/boot_app0.bin"

pio pkg exec -p tool-esptoolpy -- esptool.py --chip esp32c3 merge_bin \
  -o "$OUT/statuswall-factory.bin" --flash_mode dio --flash_size 4MB \
  0x0 "$B/bootloader.bin" 0x8000 "$B/partitions.bin" 0xe000 "$BOOT_APP0" 0x10000 "$B/firmware.bin"
cp "$B/firmware.bin" "$OUT/statuswall-update.bin"

cat > "$OUT/manifest.json" <<EOF
{
  "name": "StatusWall",
  "version": "$VERSION",
  "new_install_prompt_erase": true,
  "builds": [
    { "chipFamily": "ESP32-C3", "parts": [ { "path": "statuswall-factory.bin", "offset": 0 } ] }
  ]
}
EOF
echo "Fertig: $OUT (Version $VERSION)"
