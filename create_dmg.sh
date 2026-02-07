#!/bin/bash
# Create a compressed DMG containing the built .app
set -euo pipefail

# Defaults
APP_NAME="Aperture Extractor.app"
APP_DIR="$(pwd)"
OUTPUT_DMG="Aperture-Extractor-1.0.dmg"
VOLUME_NAME="Aperture Extractor"

if [ ! -d "$APP_DIR/$APP_NAME" ]; then
    echo "❌ App bundle not found: $APP_DIR/$APP_NAME"
    echo "Run ./build_app.sh first to create the app bundle."
    exit 1
fi

STAGING_DIR="$APP_DIR/.dmg_temp"
rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR"

echo "📦 Preparing staging area..."
# Copy the app bundle
cp -R "$APP_DIR/$APP_NAME" "$STAGING_DIR/"

# Create Applications symlink for user convenience
ln -s /Applications "$STAGING_DIR/Applications"

echo "🔒 Creating compressed DMG: $OUTPUT_DMG"
# Create the dmg (compressed, read-only)
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$STAGING_DIR" -ov -format UDZO "$OUTPUT_DMG"

echo "🧹 Cleaning up staging area"
rm -rf "$STAGING_DIR"

echo "✅ DMG created: $APP_DIR/$OUTPUT_DMG"
echo "You can find the DMG at: $APP_DIR/$OUTPUT_DMG"
