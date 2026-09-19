# === Lunaris flags ===
LUNARIS_BUILD_TYPE := Community
WITH_GMS := false
TARGET_OPTIMIZED_DEXOPT := true
TARGET_BOOT_ANIMATION_RES := 1080
USE_REALITY_ENGINE := true
# TARGET_CUSTOM_UDFPS := true   # НЕ для vayu: сканер боковой, не подэкранный

#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit some common Lineage stuff.
$(call inherit-product, vendor/lineage/config/common_full_phone.mk)

# Inherit from vayu device
$(call inherit-product, device/xiaomi/vayu/device.mk)

PRODUCT_NAME := lineage_vayu
PRODUCT_DEVICE := vayu
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_BRAND := POCO
PRODUCT_MODEL := POCO X3 Pro

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="vayu_global-user 13 RKQ1.200826.002 V14.0.3.0.TJUMIXM release-keys" \
    BuildFingerprint=Xiaomi/vayu_global/vayu:13/RKQ1.200826.002/V14.0.3.0.TJUMIXM:user/release-keys

# Lunaris About overlay
PRODUCT_PACKAGES += VayuSettingsResTarget

# Kernel is 4.14 fork without upstream 5.x mm features (HAVE_MOVE_PMD/PUD)
# required by VINTF FCM level 6; disable strict kernel VINTF enforcement.
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
