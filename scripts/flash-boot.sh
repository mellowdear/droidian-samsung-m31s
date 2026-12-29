#!/usr/bin/env bash
set -euo pipefail

BOOT_IMG="${1:-boot.img}"
EXPECTED_SHA="1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839"

if [[ ! -f "$BOOT_IMG" ]]; then
    echo "boot image not found: $BOOT_IMG" >&2
    exit 1
fi

ACTUAL_SHA="$(sha256sum "$BOOT_IMG" | awk '{print $1}')"
if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
    echo "boot image hash mismatch: $ACTUAL_SHA" >&2
    exit 1
fi

state="$(adb get-state 2>/dev/null || true)"
if [[ "$state" != "recovery" ]]; then
    echo "device must be in TWRP recovery (adb state: ${state:-none})" >&2
    exit 1
fi

echo "Pushing $BOOT_IMG to /tmp/boot.img..."
adb push "$BOOT_IMG" /tmp/boot.img

echo "Flashing /dev/block/by-name/boot..."
adb shell 'dd if=/tmp/boot.img of=/dev/block/by-name/boot bs=1M conv=fsync && sync'

echo "Verifying boot partition..."
partition_sha="$(adb shell 'sha256sum /dev/block/by-name/boot' | awk '{print $1}')"
if [[ "$partition_sha" != "$EXPECTED_SHA" ]]; then
    echo "partition hash mismatch: $partition_sha" >&2
    exit 1
fi
echo "Boot partition verified: $partition_sha"
