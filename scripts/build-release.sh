#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
BOOT_IMG="${BOOT_IMG:-${1:-}}"

if [[ -z "$BOOT_IMG" || ! -f "$BOOT_IMG" ]]; then
    echo "usage: BOOT_IMG=/path/to/boot.img $0" >&2
    exit 1
fi

EXPECTED_BOOT_SHA="1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839"
ACTUAL_BOOT_SHA="$(sha256sum "$BOOT_IMG" | awk '{print $1}')"
if [[ "$ACTUAL_BOOT_SHA" != "$EXPECTED_BOOT_SHA" ]]; then
    echo "boot image hash mismatch: $ACTUAL_BOOT_SHA (expected $EXPECTED_BOOT_SHA)" >&2
    exit 1
fi

OUT="$ROOT/dist"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

rm -rf "$OUT"
mkdir -p "$OUT" "$TMP/overlay-zip"
cp -R "$ROOT/installer/META-INF" "$ROOT/overlay" "$TMP/overlay-zip/"
chmod 0755 "$TMP/overlay-zip/META-INF/com/google/android/update-binary"

(
    cd "$TMP/overlay-zip"
    zip -qr "$OUT/droidian-m31s-overlay-${VERSION}.zip" META-INF overlay
)

cp "$BOOT_IMG" "$OUT/boot.img"
cp "$ROOT/packages/adaptation-samsung-universal9611-api32-arm64_20261228.zip" "$OUT/"
cp "$ROOT/packages/adaptation-samsung-universal9611_1.0_arm64.deb" "$OUT/"
cp "$ROOT/packages/adaptation-samsung-universal9611-configs_1.0_arm64.deb" "$OUT/"

(
    cd "$OUT"
    sha256sum \
        boot.img \
        "droidian-m31s-overlay-${VERSION}.zip" \
        adaptation-samsung-universal9611-api32-arm64_20261228.zip \
        adaptation-samsung-universal9611_1.0_arm64.deb \
        adaptation-samsung-universal9611-configs_1.0_arm64.deb \
        > SHA256SUMS
)

echo "Release assets written to $OUT:"
ls -lh "$OUT"
