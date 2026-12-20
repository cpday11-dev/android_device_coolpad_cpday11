#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# 1. 64-bit-only base (MUST be inherited first!)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# 2. Full telephony base
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# 3. Dalvik heap (matches 12GB RAM / reference OS tuning)
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)

# 4. Updatable APEX, generic ramdisk (init_boot w/ snapuserd), & Virtual A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/vabc_features.mk)
PRODUCT_VIRTUAL_AB_COMPRESSION_METHOD := lz4

# Dynamic partitions & boot images
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_BOOT_IMAGE := true
PRODUCT_BUILD_INIT_BOOT_IMAGE := true
PRODUCT_BUILD_VENDOR_BOOT_IMAGE := true
TARGET_ENFORCE_AB_OTA_PARTITION_LIST := false
PRODUCT_ENFORCE_ARTIFACT_PATH_REQUIREMENTS :=

# Shipping API level (matches vendor/odm first_api_level)
PRODUCT_SHIPPING_API_LEVEL := 36

# Tablet characteristics (wide 720x1158 / ~16:10 display)
PRODUCT_CHARACTERISTICS := nosdcard,tablet

# AAPT density config
PRODUCT_AAPT_CONFIG := normal large xlarge mdpi hdpi xhdpi
PRODUCT_AAPT_PREF_CONFIG := hdpi

# Kernel Image & first-stage fstab (vendor_boot)
PRODUCT_COPY_FILES += \
    device/coolpad/cpday11-kernel/Image:kernel \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6789:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.mt6789

# System properties (non-vendor-conflicting defaults)
PRODUCT_SYSTEM_PROPERTIES += \
    ro.telephony.default_network=9,9 \
    ro.telephony.sim.count=2 \
    ro.telephony.sim_slots.count=2 \
    persist.dbg.ims_volte_enable=1 \
    persist.dbg.volte_avail_ovr=1 \
    persist.dbg.wfc_avail_ovr=1 \
    ro.dalvik.vm.enable_uffd_gc=true \
    persist.sys.zram_enabled=1

# Product properties (loaded AFTER /vendor/build.prop in init property_service,
# so these override vendor's 15.6ms SF durations and dalvik heap; keeps 240dpi
# where landscape is 772x480dp, still >=720dp for 2-pane tablet Settings)
PRODUCT_PRODUCT_PROPERTIES += \
    ro.sf.lcd_density=240 \
    ro.surface_flinger.max_frame_buffer_acquired_buffers=3 \
    ro.surface_flinger.force_hwc_copy_for_virtual_displays=true \
    ro.surface_flinger.use_color_management=false \
    ro.surface_flinger.has_HDR_display=false \
    ro.surface_flinger.protected_contents=true \
    ro.surface_flinger.primary_display_orientation=ORIENTATION_0 \
    ro.surface_flinger.set_idle_timer_ms=0 \
    debug.sf.use_phase_offsets_as_durations=1 \
    debug.sf.early.app.duration=8300000 \
    debug.sf.early.sf.duration=6500000 \
    debug.sf.earlyGl.app.duration=8300000 \
    debug.sf.earlyGl.sf.duration=6500000 \
    debug.sf.late.app.duration=8300000 \
    debug.sf.late.sf.duration=6500000 \
    debug.sf.hwc.min.duration=2000000 \
    debug.sf.auto_latch_unsignaled=true \
    debug.sf.latch_unsignaled=1 \
    debug.sf.enable_adpf_cpu_hint=true \
    debug.sf.enable_hwc_vds=0 \
    debug.sf.disable_backpressure=0 \
    debug.sf.predict_hwc_composition_strategy=0 \
    debug.sf.treat_170m_as_sRGB=1 \
    persist.sys.sf.color_saturation=1.0 \
    persist.vendor.sys.pq.disp.aal.bypass=1 \
    persist.vendor.sys.pq.mdp.dre.en=0 \
    dalvik.vm.heapstartsize=16m \
    dalvik.vm.heapgrowthlimit=384m \
    dalvik.vm.heapsize=512m \
    dalvik.vm.heaptargetutilization=0.5 \
    dalvik.vm.heapminfree=8m \
    dalvik.vm.heapmaxfree=32m \
    persist.settings.large_screen_opt.enabled=true \
    persist.wm.debug.desktop_mode=true \
    net.pixelos.build_type=unofficial

# MT6789 120Hz scheduler / cpuset / GPU / VM tuning
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/cpday11_perf.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/cpday11_perf.rc

# Display device configuration (nits mapping & auto-brightness curve for IL79505A + stk6a7x_als)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/displayconfig/display_id_4627039422300187648.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/displayconfig/display_id_4627039422300187648.xml

# Proprietary vendor (ROM-agnostic MTK IMS + vendor_ramdisk HALs + prebuilt vendor/dlkm)
$(call inherit-product, vendor/coolpad/cpday11/cpday11-vendor.mk)

# MTK IMS compatibility (protected broadcasts + no-op VT/nativecheck JNI stubs)
PRODUCT_PACKAGES += \
    Cpday11MtkImsCompat \
    libmtk_vt_wrapper \
    libnativecheck-jni \
    android.hidl.allocator@1.0-service

# Merged recovery SELinux policy (PixelOS 17 recovery + stock 202504 vendor_sepolicy.cil)
PRODUCT_PACKAGES += \
    cpday11_merged_recovery_sepolicy

# Recovery HALs, A/B OTA runtime, OTA sideload, and PixelOS Updater (cpday11-dev/ota)
PRODUCT_PACKAGES += \
    android.hardware.health-service.example_recovery \
    update_engine \
    update_engine_client \
    update_verifier \
    otapreopt_script \
    bootctl \
    update_engine_sideload \
    Updater \
    Cpday11UpdaterOverlay

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-mtk-ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-mtk-ims.xml \
    $(LOCAL_PATH)/configs/sysconfig/com.mediatek.ims.config.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/com.mediatek.ims.config.xml \
    $(LOCAL_PATH)/rootdir/etc/init.recovery.mt6789.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6789.rc \
    vendor/custom/config/permissions/privapp-permissions-custom.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-custom.xml

# Removable eUICC / eSIM management (OpenEUICC privileged LPA + eUICC feature)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.xml

PRODUCT_PACKAGES += \
    OpenEUICC

# Runtime Resource Overlays
PRODUCT_PACKAGES += \
    Cpday11FrameworkOverlay \
    Cpday11SystemUIOverlay \
    Cpday11SettingsOverlay \
    Cpday11TelephonyOverlay
