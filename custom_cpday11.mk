#
# SPDX-FileCopyrightText: 2026 The PixelOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit device configuration
$(call inherit-product, device/coolpad/cpday11/device.mk)

# Build flags
TARGET_DISABLE_EPPE := true
TARGET_FACE_UNLOCK_SUPPORTED := true
TARGET_SUPPORTS_QUICK_TAP := false
TARGET_BOOT_ANIMATION_RES := 720
TARGET_SCREEN_WIDTH := 720
TARGET_SCREEN_HEIGHT := 1158

# Inherit PixelOS full tablet configuration (includes telephony, GMS, large_screen_common)
$(call inherit-product, vendor/custom/config/common_full_tablet.mk)

# Product identity
PRODUCT_NAME := custom_cpday11
PRODUCT_DEVICE := cpday11
PRODUCT_BRAND := Coolpad
PRODUCT_MODEL := CPDAY11
PRODUCT_MANUFACTURER := Coolpad

PRODUCT_GMS_CLIENTID_BASE := android-coolpad

# Certified stock build identity
PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceName=CPDAY11 \
    DeviceProduct=CPDAY11 \
    BuildDesc="CPDAY11-user 16 BP2A.250605.031.A3 1793781667 release-keys" \
    BuildFingerprint=coolpad/CPDAY11/CPDAY11:16/BP2A.250605.031.A3/1793781667:user/release-keys
