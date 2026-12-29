# Building release assets

## Requirements

- `bash`, `zip`, `sha256sum`
- The validated `boot.img` (SHA-256
  `1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839`)

## Build

From the repository root:

```sh
BOOT_IMG=/path/to/boot.img scripts/build-release.sh
```

The script reads `VERSION`, creates `dist/`, builds the TWRP overlay zip from
`installer/` and `overlay/`, copies the boot image and adaptation packages, and
writes `dist/SHA256SUMS`.

Upload every file in `dist/` to a GitHub Release tagged `v1.0.0` (the rootfs
image itself is intentionally not included).

## Boot image provenance

`boot.img` was built from:

- Kernel: `https://github.com/kOtusin/kernel_samsung_universal9611`
- Branch: `halium12`
- Base commit: `4a19c898fb34` (`defconfig: add console=tty0 and droidian.lvm.prefer to CONFIG_CMDLINE`)
- Local patch: `kernel/0001-m31s-halium12-droidian.patch`
- Defconfigs: `exynos9611-m31s_defconfig halium.config droidian.config debug.config`
- Build tools: `halium-generic-adaptation-build-tools`
- Device info: `kernel/deviceinfo`
- Prebuilt DTB: `m31s.dtb` from the adaptation (same DTB bytes as `m21.dtb`)

The `boot.img` is built with the standard AVB hash footer for the 61,865,984-byte
M31s boot partition. It is a prebuilt release asset; rebuilding the kernel is
possible with the Halium build tools and the patch above.

## Overlay installer

The overlay zip is generated from:

- `installer/META-INF/com/google/android/update-binary` (TWRP installer)
- `installer/META-INF/com/google/android/updater-script` (dummy)
- `overlay/` (rootfs file tree)

The installer is intentionally self-contained and does not require network
access or `package-sideload` on first boot.

## Updating the overlay

1. Edit files under `overlay/` or `installer/`.
2. Bump `VERSION` if needed and update `CHANGELOG.md`.
3. Rebuild with `scripts/build-release.sh`.
4. Test on device or against a freshly flashed official rootfs.
