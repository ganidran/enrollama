#!/bin/bash
# Build EnroLlama and update the app bundle.
# Use: ./build.sh        — debug build (faster, for development)
# Use: ./build.sh release — release build (optimized, for packaging)
set -e

cd "$(dirname "$0")"

CONFIG="${1:-debug}"
BUILD_DIR=".build/arm64-apple-macosx/${CONFIG}"

echo "Building EnroLlama (${CONFIG})..."
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift build -c "$CONFIG"

echo "Updating app bundle..."
cp "${BUILD_DIR}/EnroLlama" EnroLlama.app/Contents/MacOS/
[ -d "${BUILD_DIR}/EnroLlama_EnroLlama.bundle" ] && \
  cp -R "${BUILD_DIR}/EnroLlama_EnroLlama.bundle" EnroLlama.app/Contents/MacOS/
rm -rf EnroLlama.app/Contents/MacOS/EnrolLlamaBuilder_EnrolLlamaBuilder.bundle 2>/dev/null || true
rm -f EnroLlama.app/Contents/MacOS/EnrolLlamaBuilder 2>/dev/null || true

echo "Done. Run with: open EnroLlama.app"
