#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Architecture (64-bit-only MT6789)
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := cortex-a55

# Platform
TARGET_BOARD_PLATFORM := mt6789
TARGET_BOOTLOADER_BOARD_NAME := cpday11

# No kernel or bootloader build (reusing prebuilt boot/vendor_boot/dtbo/vendor)
TARGET_NO_BOOTLOADER := true
TARGET_NO_KERNEL := true
TARGET_NO_KERNEL_OVERRIDE := true

# Display (native 720x1158, 240dpi -> 480x772dp portrait, 772x480dp landscape)
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1158
TARGET_SCREEN_DENSITY := 240

# Boot / init_boot / Recovery (header v4, recovery ramdisk in vendor_boot)
BOARD_BOOT_HEADER_VERSION := 4
BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS := --header_version 4
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_RAMDISK_USE_LZ4 := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_USES_FULL_RECOVERY_IMAGE := true
TARGET_RECOVERY_FSTAB := device/coolpad/cpday11/rootdir/etc/fstab.mt6789
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 84

# A/B & Virtual A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

BOARD_USES_METADATA_PARTITION := true

# Dynamic partitions (exact geometry from super_v15.img)
BOARD_SUPER_PARTITION_SIZE := 9663676416
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 9659482112
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    system \
    system_ext \
    product

# Partition filesystems (separate EROFS images matching vendor fstab.mt6789)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_PRODUCT := product
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs

BOARD_EROFS_COMPRESSOR := lz4hc,9
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_SPARSE_EROFS_DISABLED := true
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true
WITHOUT_RESERVED_SIZE := true

BOARD_FLASH_BLOCK_SIZE := 131072

# AVB disabled (vbmeta flags=3 from reference imgs)
BOARD_AVB_ENABLE := false

# Build flags
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
SELINUX_IGNORE_NEVERALLOWS := false

# MTK 202504 system_ext SELinux compatibility policy for prebuilt vendor_a
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += device/coolpad/cpday11/sepolicy/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/coolpad/cpday11/sepolicy/private

# Inherit PixelOS/Lineage board config
include vendor/lineage/config/BoardConfigLineage.mk
