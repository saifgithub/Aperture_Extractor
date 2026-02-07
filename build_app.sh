#!/bin/bash
# Build script to create Aperture Extractor app bundle
set -e

echo "🔨 Building Aperture Extractor App..."
echo ""

# Build in release mode
echo "Step 1: Compiling Swift code..."
swift build -c release

# Get the binary path
BINARY_PATH=$(swift build -c release --show-bin-path)/ApertureExtractor

if [ ! -f "$BINARY_PATH" ]; then
    echo "❌ Build failed - binary not found"
    exit 1
fi

echo "✓ Binary built: $BINARY_PATH"
echo ""

# Create .app bundle structure
echo "Step 2: Creating .app bundle..."
APP_NAME="Aperture Extractor.app"
APP_PATH="$APP_NAME"

# Clean up any existing app
rm -rf "$APP_PATH"

# Create bundle structure
mkdir -p "$APP_PATH/Contents/MacOS"
mkdir -p "$APP_PATH/Contents/Resources"

# Copy binary
cp "$BINARY_PATH" "$APP_PATH/Contents/MacOS/ApertureExtractor"
chmod +x "$APP_PATH/Contents/MacOS/ApertureExtractor"

# Copy icon if available
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "$APP_PATH/Contents/Resources/"
    echo "✓ Custom icon added"
fi

# Create Info.plist
cat > "$APP_PATH/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>ApertureExtractor</string>
    <key>CFBundleIdentifier</key>
    <string>com.aperture-extractor.apertureextractor</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Aperture Extractor</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026. All rights reserved.</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
</dict>
</plist>
EOF

echo "✓ App bundle created: $APP_PATH"
echo ""

echo "✅ Build complete!"
echo ""
echo "📍 Your app is at:"
echo "   $(pwd)/$APP_NAME"
echo ""
echo "🚀 To run:"
echo "   • Double-click: $APP_NAME"
echo "   • Or: open $APP_NAME"
echo ""
