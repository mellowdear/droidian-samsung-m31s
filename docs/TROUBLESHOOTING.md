# Troubleshooting

## Phosh does not appear / boot hangs

1. Boot into TWRP.
2. Mount the rootfs and check the journald fix is present:

   ```sh
   adb shell 'mkdir -p /tmp/r && mount /data/rootfs.img /tmp/r && \
     cat /tmp/r/etc/systemd/journald.conf.d/10-readkmsg-no.conf && \
     ls -l /tmp/r/etc/systemd/system/graphical.target.wants/phosh.service && \
     ls -l /tmp/r/etc/systemd/system/systemd-journald.service 2>&1; \
     umount /tmp/r'
   ```

   Expected:
   - `/etc/systemd/journald.conf.d/10-readkmsg-no.conf` exists with
     `ReadKMsg=no`.
   - `phosh.service` is linked in `graphical.target.wants`.
   - `systemd-journald.service` is **not** masked in `/etc/systemd/system`.

3. Re-run the overlay installer from TWRP:
   `adb sideload droidian-m31s-overlay-1.0.0.zip`.

## Debug logs

The old debug logger (`boot-debug.service`, `/usr/local/sbin/boot-debug.sh`,
`/data/boot-debug.log`, `/data/phosh.log`) is removed by the overlay. For manual
diagnosis in TWRP, mount the rootfs and inspect:

```sh
adb shell 'mkdir -p /tmp/r && mount /data/rootfs.img /tmp/r'
adb shell 'cat /tmp/r/etc/systemd/journald.conf.d/10-readkmsg-no.conf'
adb shell 'ls -l /tmp/r/etc/systemd/system/phosh.service.d/'
adb shell 'umount /tmp/r'
```

## Touchscreen

Touch input is a known issue in 1.0.0. The panel is detected by the kernel
(`mss_ts 4-0048`, `/dev/input/event5`), but no touch events are delivered.
No workaround is included.

## Roll back to Android

Restore your stock Samsung firmware with Odin (or your previous TWRP backup).
The Droidian install formats `/data`, so keep an Android backup/firmware image
available before flashing.
