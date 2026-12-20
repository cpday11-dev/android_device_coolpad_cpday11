# android_device_coolpad_cpday11 (`pixelos-17-qpr2`)

Pure-source device tree for **Coolpad CPDAY11** (`MT6789V/CD`, 64-bit-only, `720×1158` 120Hz IPS LCD, `2946 mAh`).

> Multi-ROM branch convention: this branch targets **PixelOS 17 QPR2** (`seventeen-qpr2`). Future ROMs use separate branches (e.g., `lineage-23.2`).

## What Works
- Boot, 120Hz/90Hz/60Hz display, cutout-aware tablet mode (`240dpi`), calibrated auto-brightness (`display_id_4627039422300187648.xml`)
- Self-compiled stamped GKI `6.12.92-android16-6` (`KMI_GENERATION=6`, 362 vendor modules verified, ZRAM active)
- Live OPP-calibrated `power_profile.xml`
- Native headless removable eUICC (eSIM) management (`OpenEUICC` + atomic Settings switch fixes)
- Clean stock MTK IMS (`VoLTE` / `VoWiFi`, `mtkIms` + `mwis` live under SELinux `Enforcing`) with pure open-source `Cpday11MtkImsCompat` protected broadcasts and no-op VT/nativecheck JNI stubs
- PixelOS 17 Recovery inside `vendor_boot` (`fastbootd`, `update_engine_sideload`, merged `secilc`-verified SELinux)
- Native PixelOS `Updater` pointing at `cpday11-dev/ota` (`pixelos/seventeen/API/updater/cpday11.json`)
- Certified stock fingerprint, `ro.adb.secure=1`, `ro.debuggable=0`

## Build
1. Sync PixelOS 17 QPR2 with [`cpday11-dev/local_manifests`](https://github.com/cpday11-dev/local_manifests) (`pixelos-17-qpr2.xml`).
2. Apply source patches:
   ```bash
   ./device/coolpad/cpday11/patches/apply-patches.sh .
   ```
3. Export mandatory `ccache` variables and build:
   ```bash
   export USE_CCACHE=1
   export CCACHE_EXEC=/usr/bin/ccache
   export CCACHE_DIR=/path/to/.ccache
   source build/envsetup.sh
   lunch custom_cpday11-cp4a-userdebug
   m systemimage systemextimage productimage initbootimage out/target/product/cpday11/ramdisk-recovery.img sepolicy.recovery recovery_sepolicy.cil
   ```
4. Gate-check & pack images using `./device/coolpad/cpday11/scripts/pack_images.sh`.
