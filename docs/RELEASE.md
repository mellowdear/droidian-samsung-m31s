# Publishing a release

The release assets are generated into `dist/` (ignored by git):

```sh
BOOT_IMG=/path/to/boot.img scripts/build-release.sh
sha256sum -c dist/SHA256SUMS --ignore-missing
```

## GitHub steps

1. Create a new GitHub repository named `droidian-samsung-m31s` (public).
2. Push this repository:

   ```sh
   git remote add origin git@github.com:<owner>/droidian-samsung-m31s.git
   git push -u origin main
   ```

3. Create tag and release `v1.0.0`, and upload every file from `dist/`:

   ```sh
   git tag v1.0.0
   git push origin v1.0.0
   ```

   With GitHub CLI installed:

   ```sh
   gh release create v1.0.0 dist/* \
       --title "Droidian M31s 1.0.0" \
       --notes-file CHANGELOG.md
   ```

   Or use the GitHub web UI: **Releases → Draft a new release → tag `v1.0.0`**,
   title `Droidian M31s 1.0.0`, attach all files from `dist/`.

4. After publishing, update the README's download references if needed and
   verify the release asset `SHA256SUMS` matches the local copy.

## Validation performed for 1.0.0

- Clean boot with debug overrides removed: Phosh displayed.
- Fresh install from official Droidian rootfs
  `droidian-OFFICIAL-phosh-phone-rootfs-api32-arm64-101.20261023_20261022.zip`:
  - Flashed official rootfs zip in TWRP.
  - Flashed `dist/droidian-m31s-overlay-1.0.0.zip` via TWRP sideload.
  - Flashed `dist/boot.img` and verified boot partition hash
    `1734c0b89af7f858b02c77bae56678104c05032124d4c1e7432e799ce19c9839`.
  - Rebooted: Phosh displayed.
