#!/bin/bash
set -e

APP_NAME="SoundCraft"
BUNDLE_DIR="${APP_NAME}.app"

echo "🔨 Building ${APP_NAME} for macOS Monterey (12.0+), Ventura, Sonoma & Sequoia..."

# Create directory structure
mkdir -p "${BUNDLE_DIR}/Contents/MacOS"
mkdir -p "${BUNDLE_DIR}/Contents/Resources"

# Compile Swift code
swiftc -parse-as-library -O \
    -target x86_64-apple-macosx12.0 \
    src/*.swift \
    -o "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"

# Copy Info.plist
cp Info.plist "${BUNDLE_DIR}/Contents/Info.plist"

echo "✅ Built successfully! App bundle located at: ${BUNDLE_DIR}"
echo "🚀 You can launch it with: open ${BUNDLE_DIR}"
