# Droidian for Samsung Galaxy M31s (SM-M317F)

Community Droidian/Phosh port for the Samsung Galaxy M31s (`m31s`,
Exynos 9611 / universal9611).

> Status: **experimental** / **WIP**. Phosh boots and displays on the device, but
> the touchscreen is not working. Do not use as a daily driver.

> **Experimental use only — flash at your own risk.** This port is provided
> without warranty or guarantees. If something goes wrong, don't blame the
> maintainer; the maintainer reserves the right to laugh.

## What works

- Boots the official Droidian API 32 arm64 Phosh rootfs.
- Phosh/Phoc starts and displays the UI on the M31s panel.
- Rootfs adaptation is applied offline as a small TWRP overlay, with no
  first-boot `package-sideload` network dependency.

## Known issues

- **Touchscreen does not work.** The Melfas panel is detected, but touch input
  does not register; fixing it is future work.
- This is a WIP community adaptation. Camera, telephony, mobile data, audio,
  Bluetooth, sensors, suspend and other hardware are not verified.
- First boot can take several minutes.

## Fix included since 1.0.0

On this device `systemd-journald` reading `/dev/kmsg` interacts badly with the
`sm5440-charger` driver: reading the charger `uevent` emits more kernel log
messages, creating a log feedback loop. Journald then saturates `/dev/log`
and blocks `systemd --user`, so the session bus and Phosh never start.

The overlay ships:

```ini
# /etc/systemd/journald.conf.d/10-readkmsg-no.conf
[Journal]
ReadKMsg=no
```

With that single journald fix, Phosh boots cleanly with stock systemd units
and no debug overrides.

## Release assets

The release contains:

| Asset | Purpose |
| --- | --- |
| `boot.img` | Kernel + Halium ramdisk + prebuilt DTB, flashed to the `boot` partition |
| `droidian-m31s-overlay-1.0.0.zip` | TWRP flashable rootfs overlay (apply after the official rootfs) |
| `adaptation-samsung-universal9611-api32-arm64-20261228.zip` | Original community adaptation sideload bundle (reference) |
| `adaptation-samsung-universal9611_1.0_arm64.deb` | Adaptation metapackage (reference) |
| `adaptation-samsung-universal9611-configs_1.0_arm64.deb` | Adaptation config package (reference) |
| `SHA256SUMS` | Checksums for all release files |

The official Droidian rootfs image is **not** re-uploaded here. Download this
exact official build and verify its checksum:

- File: `droidian-OFFICIAL-phosh-phone-rootfs-api32-arm64-101.20261023_20261022.zip`
- SHA-256: `1f3b916d563a63b8e4cff663c4296c6ccfc0fd26f6fc8b125ed7c5fc304f4fd4`

Get it from Droidian's official release/CI downloads. The build has been
validated against that exact rootfs image.

## Installation

See [docs/INSTALL.md](docs/INSTALL.md) for the full step-by-step guide.
Short version, from TWRP on an unlocked SM-M317F:

1. Format Data (this wipes Android and all user data).
2. Flash the official Droidian rootfs zip.
3. Flash `droidian-m31s-overlay-1.0.0.zip`.
4. Flash `boot.img` to `/dev/block/by-name/boot`.
5. Reboot to system and wait for Phosh.

## Repository layout

- `overlay/` — files installed into the Droidian rootfs.
- `installer/` — TWRP installer (`META-INF/.../update-binary`) for the overlay zip.
- `packages/` — community adaptation packages and sideload bundle.
- `kernel/` — kernel patch and `deviceinfo` used for the boot image.
- `scripts/` — release builder and boot flash helper.
- `docs/` — installation, build and troubleshooting notes.

## Building the release assets

See [docs/BUILD.md](docs/BUILD.md). In short:

```sh
BOOT_IMG=/path/to/boot.img scripts/build-release.sh
```

This recreates `dist/` with the overlay zip, binaries and `SHA256SUMS`.

## Credits

- mellowdear for creating and maintaining this Samsung Galaxy M31s port.
- opencode (DeepSeek) for contributing to the port and repository work.
- kOtusin for the Samsung Exynos 9611 Droidian adaptation and Halium port.
- The Droidian, Halium and UBports communities.
- TWRP maintainers for the M31s recovery used for flashing.

## License

BSD-3-Clause for this repository's scripts and overlay; see [LICENSE](LICENSE)
and [NOTICE.md](NOTICE.md) for third-party components.
