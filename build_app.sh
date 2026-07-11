#!/bin/bash
set -e

APP_NAME="MacCleaner"
APP_DIR="${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "Creating App Bundle Directory Structure..."
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "Generating Iconset..."
ICONSET_DIR="AppIcon.iconset"
mkdir -p "$ICONSET_DIR"

sips -z 16 16     logo.png --out "${ICONSET_DIR}/icon_16x16.png" > /dev/null 2>&1
sips -z 32 32     logo.png --out "${ICONSET_DIR}/icon_16x16@2x.png" > /dev/null 2>&1
sips -z 32 32     logo.png --out "${ICONSET_DIR}/icon_32x32.png" > /dev/null 2>&1
sips -z 64 64     logo.png --out "${ICONSET_DIR}/icon_32x32@2x.png" > /dev/null 2>&1
sips -z 128 128   logo.png --out "${ICONSET_DIR}/icon_128x128.png" > /dev/null 2>&1
sips -z 256 256   logo.png --out "${ICONSET_DIR}/icon_128x128@2x.png" > /dev/null 2>&1
sips -z 256 256   logo.png --out "${ICONSET_DIR}/icon_256x256.png" > /dev/null 2>&1
sips -z 512 512   logo.png --out "${ICONSET_DIR}/icon_256x256@2x.png" > /dev/null 2>&1
sips -z 512 512   logo.png --out "${ICONSET_DIR}/icon_512x512.png" > /dev/null 2>&1
sips -z 1024 1024 logo.png --out "${ICONSET_DIR}/icon_512x512@2x.png" > /dev/null 2>&1

iconutil -c icns "$ICONSET_DIR"
mv AppIcon.icns "$RESOURCES_DIR/"
rm -rf "$ICONSET_DIR"

echo "Creating Info.plist..."
cat > "${CONTENTS_DIR}/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.maccleaner.${APP_NAME}</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

echo "Compiling Swift files..."
swiftc \
    Sources/MacCleanerApp.swift \
    Sources/Models/ScannerManager.swift \
    Sources/Utils/SizeFormatter.swift \
    Sources/ViewModels/SystemJunkViewModel.swift \
    Sources/ViewModels/GenericScannerViewModel.swift \
    Sources/Views/DashboardView.swift \
    Sources/Views/LargeFilesView.swift \
    Sources/Views/SidebarView.swift \
    Sources/Views/SystemJunkView.swift \
    Sources/Views/FeaturePlaceholderView.swift \
    Sources/Views/GenericScannerView.swift \
    Sources/Views/AppUninstallerView.swift \
    Sources/Views/LaunchAgentsView.swift \
    Sources/Views/DuplicateFinderView.swift \
    Sources/Views/OldFilesView.swift \
    Sources/Views/RAMFreerView.swift \
    Sources/Views/SystemMonitorView.swift \
    -o "$MACOS_DIR/$APP_NAME"

echo "Code signing with entitlements..."
codesign --force --sign - --entitlements MacCleanerPro.entitlements "$APP_DIR"

echo "App bundle creation complete at ${APP_DIR}"
