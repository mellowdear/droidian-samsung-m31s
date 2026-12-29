# Installation guide

Target device: **Samsung Galaxy M31s (SM-M317F / m31s)** with an unlocked
bootloader and TWRP recovery (tested with TWRP `3.7.1_12-Galaxieo`).

> Warning: this procedure wipes Android and all data on `/data`. Back up
> anything important first. Linux kernel / Droidian / TWRP flashing is at your
> own risk.
>
> This port is for **experimental use only** and is not a daily-driver
> release. If flashing or using it damages your device or data, don't blame the
> maintainer; the maintainer reserves the right to laugh. No warranty or
> guarantee is provided.

## Requirements

- Unlocked Galaxy M31s (SM-M317F)
- TWRP recovery for `m31s`
- A Linux host with `adb` and `sha256sum`
- Official Droidian rootfs zip:
  - `droidian-OFFICIAL-phosh-phone-rootfs-api32-arm64-101.20261023_20261022.zip`
  - SHA-256: `1f3b916d563a63b8e4cff663c4296c6ccfc0fd26f6fc8b125ed7c5fc304f4fd4`
- Release assets from this repository:
  - `boot.img`
  - `droidian-m31s-overlay-1.0.0.zip`
  - `SHA256SUMS`

Verify what you downloaded:

```sh
sha256sum -c SHA256SUMS
```

`boot.img` must also match:

```text
1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839  boot.img
```

## 1. Enter TWRP and verify ADB

Connect the phone over USB and boot into TWRP (or run `adb reboot recovery`
from an existing system). Confirm:

```sh
adb devices
# RZ8N818T3NW    recovery
```

The commands below use `adb shell` as root inside TWRP.

## 2. Format Data

In TWRP: **Wipe → Format Data → yes**.

This removes old Android data and gives the Droidian rootfs room to expand to
8 GB. If you prefer the shell, use TWRP's own UI; do not format `/data` from
inside the Droidian rootfs.

## 3. Flash the official Droidian rootfs

In TWRP: **Advanced → ADB Sideload**, swipe to start, then:

```sh
adb sideload droidian-OFFICIAL-phosh-phone-rootfs-api32-arm64-101.20261023_20261022.zip
```

Wait for it to finish. The installer writes `/data/rootfs.img`, resizes it to
8 GB, and creates `/data/android-rootfs.img`.

## 4. Flash the M31s overlay

Start **ADB Sideload** again and flash:

```sh
adb sideload droidian-m31s-overlay-1.0.0.zip
```

The overlay installer:

- mounts `/data/rootfs.img`
- removes any leftover temporary debug services/drop-ins if present
- installs the M31s adaptation files
- installs the `ReadKMsg=no` journald fix
- enables `phosh.service` and `samsung-hwc.service`
- masks `systemd-resolved.service` and `systemd-timesyncd.service`

Do **not** flash `adaptation-samsung-universal9611-api32-arm64-20261228.zip`
on top of this build. The overlay already contains the required adaptation
files; the original bundle is included only for reference.

If you prefer to run the installer from a TWRP shell:

```sh
adb push droidian-m31s-overlay-1.0.0.zip /tmp/overlay.zip
adb shell 'mkdir -p /tmp/ov && cd /tmp/ov && \
  unzip -o /tmp/overlay.zip "META-INF/*" >/dev/null && \
  sh /tmp/ov/META-INF/com/google/android/update-binary 3 1 /tmp/overlay.zip'
```

The `ui_print` warnings from that manual invocation are harmless.

## 5. Flash the boot image

Still in TWRP:

```sh
adb push boot.img /tmp/boot.img
adb shell 'sha256sum /tmp/boot.img'
adb shell 'dd if=/tmp/boot.img of=/dev/block/by-name/boot bs=1M conv=fsync && sync'
adb shell 'sha256sum /dev/block/by-name/boot'
```

The partition hash must be:

```text
1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839
```

`boot.img` embeds the kernel, Halium ramdisk and DTB. Do not flash `dtbo` or
`vbmeta`; the release is tested against the stock M31s DTBO and VBMETA.

## 6. Reboot

In TWRP: **Reboot → System**.

The first boot may take a few minutes. When it completes, Phosh should appear
on the display.

Default Droidian login (SSH/terminal) is typically:

```text
user:     droidian
password: 1234
```

Change the password after first login if you enable SSH.

## Known limitations

- Touchscreen input does not work in 1.0.0. Use `ssh` or a USB keyboard/OTG
  device for interaction if needed.
- This is an experimental port; do not expect a daily-driver device yet.
