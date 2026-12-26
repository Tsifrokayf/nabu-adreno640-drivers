#!/usr/bin/env bash
set -euo pipefail

# Build flashable module zip by combining this repo's scripts/permissions with
# a directory containing the extracted vendor/lib and vendor/lib64 driver blobs.
# Usage: ./build.sh /path/to/vendor_libs_dir
ROOT="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(grep '^version=' "$ROOT/module.prop" | cut -d= -f2)"
LIBS_DIR="${1:-}"
OUT_DIR="$ROOT/dist"
OUT_ZIP="$OUT_DIR/nabu-adreno640-v819-turnip-v32-${VERSION}.zip"

if [ -z "$LIBS_DIR" ] || [ ! -d "$LIBS_DIR/lib64" ]; then
  echo "Usage: $0 <path-to-vendor-dir-with-lib-and-lib64>"
  echo "For ready-to-flash binaries, download the ZIP from GitHub Releases."
  exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

cp -R "$ROOT/META-INF" "$ROOT/module.prop" "$ROOT/customize.sh" "$STAGE/"
mkdir -p "$STAGE/system/vendor/etc/permissions"
cp "$ROOT/system/vendor/etc/permissions/"*.xml "$STAGE/system/vendor/etc/permissions/"
cp -R "$LIBS_DIR/lib" "$LIBS_DIR/lib64" "$STAGE/system/vendor/"

# Enforce Adreno 640 compatibility rules (keep stock C2D2 & app_profiles)
rm -f \
  "$STAGE/system/vendor/lib/libC2D2.so" \
  "$STAGE/system/vendor/lib64/libC2D2.so" \
  "$STAGE/system/vendor/lib/libadreno_app_profiles.so" \
  "$STAGE/system/vendor/lib64/libadreno_app_profiles.so" \
  "$STAGE/system/vendor/lib/libEGL_adreno.so" \
  "$STAGE/system/vendor/lib/libGLESv2_adreno.so" \
  "$STAGE/system/vendor/lib64/libEGL_adreno.so" \
  "$STAGE/system/vendor/lib64/libGLESv2_adreno.so"

mkdir -p "$OUT_DIR"
rm -f "$OUT_ZIP"
(cd "$STAGE" && zip -r9 "$OUT_ZIP" . -x '*.DS_Store')
echo "Built: $OUT_ZIP"
ls -lh "$OUT_ZIP"
