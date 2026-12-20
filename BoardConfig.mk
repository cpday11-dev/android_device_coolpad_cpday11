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

# Bootloader is prebuilt on device
TARGET_NO_BOOTLOADER := true

# Display (native 720x1158, 240dpi -> 480x772dp portrait, 772x480dp landscape)
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1158
TARGET_SCREEN_DENSITY := 240

# GKI 6.12 Kernel (KMI_GENERATION=6, built via cpday11-dev/kernel_manifest)
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_KERNEL_IMAGE_NAME := Image
TARGET_NO_KERNEL_OVERRIDE := true
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_BOOTCONFIG := \
    kernel.rcu_nocbs=all \
    kernel.rcutree.enable_rcu_lazy=1 \
    kernel.rcupdate.rcu_cpu_stall_cputime=1
BOARD_MKBOOTIMG_ARGS := \
    --header_version 4 \
    --kernel_offset 0x00000000 \
    --ramdisk_offset 0x26f00000 \
    --tags_offset 0x07c80000 \
    --dtb_offset 0x07c80000

# Prebuilt DTB & DTBO from cpday11-kernel
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := device/coolpad/cpday11-kernel/dtb
BOARD_PREBUILT_DTBOIMAGE := device/coolpad/cpday11-kernel/dtbo.img
BOARD_DTBOIMG_PARTITION_SIZE := 8388608

# Boot / init_boot / vendor_boot / Recovery (header v4, recovery ramdisk in vendor_boot)
BOARD_BOOT_HEADER_VERSION := 4
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864

BOARD_INIT_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_INIT_ARGS := --header_version 4
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608

BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_RAMDISK_USE_LZ4 := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_USES_FULL_RECOVERY_IMAGE := true
TARGET_RECOVERY_FSTAB := device/coolpad/cpday11/rootdir/etc/fstab.mt6789
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_UI_MARGIN_HEIGHT := 84
# Install merged recovery SELinux policy and stock MTK vendor/odm contexts into
# recovery ramdisk (vendor_ramdisk01) right before packing so they are not
# clobbered by AOSP generic recovery stubs (which lack MTK /dev/block/* labels).
BOARD_RECOVERY_IMAGE_PREPARE = \
    cp -f $(TARGET_RECOVERY_ROOT_OUT)/sepolicy.cpday11_merged $(TARGET_RECOVERY_ROOT_OUT)/sepolicy && \
    cp -f vendor/coolpad/cpday11/prebuilt/selinux/vendor_file_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_file_contexts && \
    cp -f vendor/coolpad/cpday11/prebuilt/selinux/vendor_property_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_property_contexts && \
    cp -f vendor/coolpad/cpday11/prebuilt/selinux/vendor_service_contexts $(TARGET_RECOVERY_ROOT_OUT)/vendor_service_contexts && \
    cp -f vendor/coolpad/cpday11/proprietary/vendor_ramdisk/odm_property_contexts $(TARGET_RECOVERY_ROOT_OUT)/odm_property_contexts

# Kernel modules (174 stock 120Hz vendor_ramdisk + 111 stamped GKI system_dlkm)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(wildcard device/coolpad/cpday11-kernel/vendor_ramdisk/*.ko)
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(shell cat device/coolpad/cpday11-kernel/vendor_ramdisk/modules.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(shell cat device/coolpad/cpday11-kernel/vendor_ramdisk/modules.load.recovery))
BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true

BOARD_USES_SYSTEM_DLKMIMAGE := true
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_KERNEL_MODULES := $(wildcard device/coolpad/cpday11-kernel/system_dlkm/*.ko)
BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat device/coolpad/cpday11-kernel/system_dlkm/modules.load))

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

# Dynamic partitions (exact geometry from stock super.img lpdump)
BOARD_SUPER_PARTITION_SIZE := 9663676416
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 9661579264
BOARD_MAIN_PARTITION_LIST := \
    system \
    system_ext \
    product \
    system_dlkm \
    vendor \
    vendor_dlkm \
    odm_dlkm

# Partition filesystems (separate EROFS images matching vendor fstab.mt6789)
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_PRODUCT := product
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := erofs
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm
TARGET_COPY_OUT_ODM_DLKM := odm_dlkm
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm

BOARD_EROFS_COMPRESSOR := lz4hc,9
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USERIMAGES_SPARSE_EROFS_DISABLED := true
TARGET_USERIMAGES_SPARSE_EXT_DISABLED := true
WITHOUT_RESERVED_SIZE := true

BOARD_FLASH_BLOCK_SIZE := 131072

# AVB enabled with flags=3 (verification + hashtree disabled for unlocked MT6789 bootloader)
BOARD_AVB_ENABLE := true
BOARD_AVB_ALGORITHM := SHA256_RSA2048
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3

BOARD_AVB_VBMETA_SYSTEM := system system_ext product
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := 0
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
BOARD_AVB_MAKE_VBMETA_SYSTEM_IMAGE_ARGS += --flags 3

BOARD_AVB_VBMETA_VENDOR := vendor
BOARD_AVB_VBMETA_VENDOR_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_VENDOR_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX := 0
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX_LOCATION := 4
BOARD_AVB_MAKE_VBMETA_VENDOR_IMAGE_ARGS += --flags 3

# Build flags
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
SELINUX_IGNORE_NEVERALLOWS := false

# MTK 202504 system_ext SELinux compatibility policy for prebuilt vendor_a
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += device/coolpad/cpday11/sepolicy/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += device/coolpad/cpday11/sepolicy/private

# Prebuilt frozen stock Treble vendor partitions (vendor, vendor_dlkm, odm_dlkm)
include vendor/coolpad/cpday11/BoardConfigVendor.mk

# Inherit PixelOS/Lineage board config
include vendor/lineage/config/BoardConfigLineage.mk
