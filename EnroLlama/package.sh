#!/bin/bash
# Package EnroLlama v1.0 for local deployment.
# Creates a release build and a distributable zip.
set -e

cd "$(dirname "$0")"
SCRIPT_DIR="$(pwd)"

# Version from Info.plist
VERSION="1.0.0"
OUTPUT_NAME="EnroLlama-v${VERSION}"
ZIP_NAME="${OUTPUT_NAME}.zip"

echo "== EnroLlama v${VERSION} Packaging =="

# 1. Build release (optimized)
echo ""
echo "Building release..."
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c release

# 2. Update app bundle with release binary and resources
echo ""
echo "Updating app bundle..."
RELEASE_BINARY=".build/arm64-apple-macosx/release/EnroLlama"
RESOURCE_BUNDLE=".build/arm64-apple-macosx/release/EnroLlama_EnroLlama.bundle"

if [ ! -f "$RELEASE_BINARY" ]; then
    echo "Error: Release binary not found at $RELEASE_BINARY"
    exit 1
fi

cp "$RELEASE_BINARY" EnroLlama.app/Contents/MacOS/
if [ -d "$RESOURCE_BUNDLE" ]; then
    cp -R "$RESOURCE_BUNDLE" EnroLlama.app/Contents/MacOS/
fi
rm -rf EnroLlama.app/Contents/MacOS/EnrolLlamaBuilder_EnrolLlamaBuilder.bundle 2>/dev/null || true
rm -f EnroLlama.app/Contents/MacOS/EnrolLlamaBuilder 2>/dev/null || true

# 3. Create distributable
echo ""
echo "Creating ${ZIP_NAME}..."
rm -f "$ZIP_NAME"
ditto -c -k --keepParent EnroLlama.app "$ZIP_NAME"

echo ""
echo "Done."
echo ""
echo "Distributable: ${SCRIPT_DIR}/${ZIP_NAME}"
echo ""
echo "To install:"
echo "  1. Copy EnroLlama.app to /Applications (or anywhere)"
echo "  2. Open it (double-click or: open EnroLlama.app)"
echo ""
echo "If macOS blocks the app (unidentified developer):"
echo "  Right-click → Open, then click Open in the dialog."
echo ""
