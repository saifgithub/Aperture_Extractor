#!/bin/bash
# Create a multi-resolution macOS .icns from a source PNG (dependency-free)
set -euo pipefail

SOURCE_PNG=${1:-aperture_extractor_icon.png}
OUTPUT_ICNS=${2:-AppIcon.icns}
ICONSET_DIR="AppIcon.iconset"
TMP_1024=".icon_1024_tmp.png"

if [ ! -f "$SOURCE_PNG" ]; then
    echo "❌ Source icon not found: $SOURCE_PNG"
    exit 1
fi

echo "🎨 Generating multi-resolution .icns from: $SOURCE_PNG"

# Ensure we have a square 1024x1024 base. Center the image while preserving aspect ratio.
rm -f "$TMP_1024"
sips -Z 900 "$SOURCE_PNG" --out "${SOURCE_PNG}.scaled.png" >/dev/null 2>&1
# Create a 1024x1024 canvas and composite the scaled image centered by resizing canvas
sips -z 1024 1024 "${SOURCE_PNG}.scaled.png" --out "$TMP_1024" >/dev/null 2>&1
rm -f "${SOURCE_PNG}.scaled.png"

echo "✓ Prepared 1024x1024 base image"

# Prepare iconset
rm -rf "$ICONSET_DIR"
mkdir "$ICONSET_DIR"

declare -a SIZES=(16 32 128 256 512 1024)
for sz in "${SIZES[@]}"; do
    if [ "$sz" -eq 16 ]; then
        sips -z 16 16     "$TMP_1024" --out "$ICONSET_DIR/icon_16x16.png" >/dev/null 2>&1
        sips -z 32 32     "$TMP_1024" --out "$ICONSET_DIR/icon_16x16@2x.png" >/dev/null 2>&1
    elif [ "$sz" -eq 32 ]; then
        sips -z 32 32     "$TMP_1024" --out "$ICONSET_DIR/icon_32x32.png" >/dev/null 2>&1
        sips -z 64 64     "$TMP_1024" --out "$ICONSET_DIR/icon_32x32@2x.png" >/dev/null 2>&1
    elif [ "$sz" -eq 128 ]; then
        sips -z 128 128   "$TMP_1024" --out "$ICONSET_DIR/icon_128x128.png" >/dev/null 2>&1
        sips -z 256 256   "$TMP_1024" --out "$ICONSET_DIR/icon_128x128@2x.png" >/dev/null 2>&1
    elif [ "$sz" -eq 256 ]; then
        sips -z 256 256   "$TMP_1024" --out "$ICONSET_DIR/icon_256x256.png" >/dev/null 2>&1
        sips -z 512 512   "$TMP_1024" --out "$ICONSET_DIR/icon_256x256@2x.png" >/dev/null 2>&1
    elif [ "$sz" -eq 512 ]; then
        sips -z 512 512   "$TMP_1024" --out "$ICONSET_DIR/icon_512x512.png" >/dev/null 2>&1
        sips -z 1024 1024 "$TMP_1024" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null 2>&1
    elif [ "$sz" -eq 1024 ]; then
        # already created as base
        sips -z 1024 1024 "$TMP_1024" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null 2>&1 || true
    fi
done

echo "✓ Generated iconset sizes"

# Build .icns
iconutil -c icns "$ICONSET_DIR" -o "$OUTPUT_ICNS"
echo "✓ Created $OUTPUT_ICNS"

# Cleanup
rm -f "$TMP_1024"
rm -rf "$ICONSET_DIR"

echo "✅ Icon generation complete. Output: $OUTPUT_ICNS"

echo "Note: macOS automatically applies the rounded-corner mask (squircle) when displaying icons."
