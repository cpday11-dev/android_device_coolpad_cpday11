# android_device_coolpad_cpday11 (`pixelos-17-qpr2`)

Pure-source device tree for **Coolpad CPDAY11** (`MT6789V/CD`, 64-bit-only, `720×1158` 120Hz IPS LCD, `2946 mAh`).

> Multi-ROM branch convention: this branch targets **PixelOS 17 QPR2** (`seventeen-qpr2`). Future ROMs use separate branches (e.g., `lineage-23.2`).

## What Works
- Native full A/B OTA build (`m pixelos` → signed `PixelOS_cpday11-17.2-*.zip` with all 14 partitions in `payload.bin`)
- Boot, 120Hz/90Hz/60Hz display, cutout-aware tablet mode (`240dpi`), calibrated auto-brightness (`display_id_4627039422300187648.xml`)
- Stamped GKI `6.12.92-android16-6` (`KMI_GENERATION=6`, 362/362 vendor modules verified, ZRAM active), reproducible from [`cpday11-dev/kernel_manifest`](https://github.com/cpday11-dev/kernel_manifest)
- Live OPP-calibrated `power_profile.xml` (`2946 mAh`, 6×A55 + 2×A76)
- Native headless removable eUICC (eSIM) management (`OpenEUICC` + atomic Settings switch fixes)
- Clean stock MTK IMS (`VoLTE` / `VoWiFi`, `mtkIms` + `mwis` live under SELinux `Enforcing`) with pure open-source `Cpday11MtkImsCompat` protected broadcasts and no-op VT/nativecheck JNI stubs
- PixelOS 17 Recovery inside `vendor_boot` (`fastbootd`, `update_engine_sideload`, build-time merged `202504` recovery SELinux via `se_policy_binary`)
- Certified stock fingerprint, header v4 `init_boot` (`Coolpad`/`CPDAY11` + `snapuserd`), `android.hidl.allocator@1.0-service` VINTF compliance, and native PixelOS `Updater` pointing at `cpday11-dev/ota`

## Build From Scratch
1. *(Optional)* Rebuild the GKI 6.12 kernel from source using [`cpday11-dev/kernel_manifest`](https://github.com/cpday11-dev/kernel_manifest) and export `Image` + 111 `system_dlkm/*.ko` into `device/coolpad/cpday11-kernel`.
2. Sync PixelOS 17 QPR2 with [`cpday11-dev/local_manifests`](https://github.com/cpday11-dev/local_manifests) (`pixelos-17-qpr2.xml`).
3. Apply source patches:
   ```bash
   ./device/coolpad/cpday11/patches/apply-patches.sh .
   ```
4. Export mandatory `ccache` variables and build the complete OTA package:
   ```bash
   export USE_CCACHE=1
   export CCACHE_EXEC=/usr/bin/ccache
   export CCACHE_DIR=/path/to/.ccache
   source build/envsetup.sh
   lunch custom_cpday11-cp4a-userdebug
   m pixelos
   ```

The build natively outputs `out/target/product/cpday11/PixelOS_cpday11-17.2-*.zip` plus `boot.img`, `init_boot.img`, `vendor_boot.img`, `dtbo.img`, `vbmeta.img`, `vbmeta_system.img`, and `vbmeta_vendor.img`.
