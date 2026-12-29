# Changelog

## 1.0.0

- First public build for Samsung Galaxy M31s (SM-M317F / m31s).
- Boots official Droidian API 32 arm64 Phosh rootfs on Exynos 9611.
- Added offline TWRP rootfs overlay with:
  - `ReadKMsg=no` journald fix for the `sm5440-charger` uevent log loop
  - M31s adaptation configs (udev rules, `samsung-hwc.service`, init overlay)
  - `phosh.service` and `samsung-hwc.service` enabled
  - `systemd-resolved` and `systemd-timesyncd` masked
- Added release tooling and installation documentation.
- Known issue: touchscreen input does not work.
