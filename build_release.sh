#!/bin/bash
set -e

APP_NAME="FlowBoard"
BUNDLE_ID="com.flowboard.app"
BUILD_DIR=".build/release"
APP_BUNDLE="$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

SIGN_IDENTITY="${SIGN_IDENTITY:-Developer ID Application: Simon-Pierre Boucher (3YM54G49SN)}"
TEAM_ID="${TEAM_ID:-3YM54G49SN}"
APPLE_ID="${APPLE_ID:-}"
APP_PASSWORD="${APP_PASSWORD:-}"

if [ -z "$APPLE_ID" ] || [ -z "$APP_PASSWORD" ]; then
    echo "Set APPLE_ID and APP_PASSWORD environment variables for notarization."
    echo "  export APPLE_ID=your@email.com"
    echo "  export APP_PASSWORD=your-app-specific-password"
    echo ""
    echo "Continuing without notarization..."
    SKIP_NOTARIZE=true
fi

DMG_NAME="FlowBoard-1.0.0.dmg"

echo "=== Step 1: Build release binary ==="
swift build -c release 2>&1

echo ""
echo "=== Step 2: Create app bundle ==="
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy binary
cp "$BUILD_DIR/$APP_NAME" "$MACOS/$APP_NAME"

# Copy icon
cp "Assets/FlowBoard.icns" "$RESOURCES/AppIcon.icns"

# Create Info.plist
cat > "$CONTENTS/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>FlowBoard</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.flowboard.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>FlowBoard</string>
    <key>CFBundleDisplayName</key>
    <string>FlowBoard</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <true/>
    <key>NSSupportsSuddenTermination</key>
    <false/>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026 Simon-Pierre Boucher. All rights reserved.</string>
</dict>
</plist>
PLIST

# Create entitlements
cat > "entitlements.plist" << 'ENT'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.cs.allow-unsigned-executable-memory</key>
    <true/>
    <key>com.apple.security.cs.disable-library-validation</key>
    <true/>
</dict>
</plist>
ENT

echo "   App bundle created."

echo ""
echo "=== Step 3: Code sign app bundle ==="
codesign --force \
    --options runtime \
    --entitlements entitlements.plist \
    --sign "$SIGN_IDENTITY" \
    --timestamp \
    "$APP_BUNDLE"

echo "   Verifying signature..."
codesign --verify --deep --strict "$APP_BUNDLE"
echo "   Signature valid."

echo ""
echo "=== Step 4: Create DMG ==="
rm -f "$DMG_NAME"

# Create a temporary DMG directory
DMG_DIR="dmg_contents"
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"
cp -R "$APP_BUNDLE" "$DMG_DIR/"

# Create symlink to Applications
ln -s /Applications "$DMG_DIR/Applications"

# Create the DMG
hdiutil create -volname "FlowBoard" \
    -srcfolder "$DMG_DIR" \
    -ov -format UDZO \
    "$DMG_NAME"

rm -rf "$DMG_DIR"

echo "   DMG created."

echo ""
echo "=== Step 5: Sign DMG ==="
codesign --force --sign "$SIGN_IDENTITY" --timestamp "$DMG_NAME"
echo "   DMG signed."

if [ "$SKIP_NOTARIZE" != "true" ]; then
    echo ""
    echo "=== Step 6: Notarize ==="
    echo "   Submitting to Apple for notarization..."
    xcrun notarytool submit "$DMG_NAME" \
        --apple-id "$APPLE_ID" \
        --team-id "$TEAM_ID" \
        --password "$APP_PASSWORD" \
        --wait

    echo ""
    echo "=== Step 7: Staple ==="
    xcrun stapler staple "$DMG_NAME"
else
    echo ""
    echo "=== Skipped: Notarization (no credentials) ==="
fi

echo ""
echo "============================================"
echo "  FlowBoard is ready for distribution!"
echo "  DMG: $DMG_NAME"
echo "============================================"
