#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/vayu
LOCAL_PATH := $(DEVICE_PATH)

TARGET_HAS_FM := true
TARGET_HAS_IR := true

# Inherit from sm8150-common
$(call inherit-product, device/xiaomi/sm8150-common/msmnile.mk)

# AAPT
PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := xxhdpi

# Audio configs
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/audio/,$(TARGET_COPY_OUT_VENDOR)/etc)

# Boot animation
TARGET_SCREEN_HEIGHT := 2400
TARGET_SCREEN_WIDTH := 1080

# Camera
PRODUCT_PACKAGES += \
    libpiex_shim \
    camera.device@1.0-impl \
    camera.device@3.2-impl \
    camera.device@3.3-impl \
    camera.device@3.4-impl \
    camera.device@3.4-external-impl \
    camera.device@3.5-impl \
    camera.device@3.5-external-impl \
    camera.device@3.6-external-impl

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/camera/camera_cnf.txt:$(TARGET_COPY_OUT_VENDOR)/etc/camera/camera_cnf.txt

# Fingerprint
PRODUCT_PACKAGES += \
    libkeymaster_messages.vendor \
    vendor.xiaomi.hardware.fx.tunnel@1.0.vendor

# Init
$(call soong_config_set,xiaomi_msmnile,variant_lib,//$(LOCAL_PATH):libvariant_xiaomi_vayu)

# NFC configs
PRODUCT_PACKAGES += \
    libnfc-nci.conf \
    libnfc-nxp_RF.conf \
    libnfc-nxp.conf

# Overlays
PRODUCT_PACKAGES += \
    ApertureOverlayDevice \
    FrameworkResOverlayDevice \
    LineageSDKOverlayDevice \
    LineageSettingsOverlayDevice \
    SettingsOverlayDevice \
    SystemUIOverlayDevice

# QDCM
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/qdcm/,$(TARGET_COPY_OUT_VENDOR)/etc)

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 30

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Inherit from vendor blobs

#Maintainer
PRODUCT_PROPERTY_OVERRIDES += \
    ro.lunaris.maintainer=Xiaomi-13T-Hype | モトテーパー


# SELinux policies for vayu

# Fingerprint vayu: only Xiaomi AIDL service (hardware/xiaomi)
PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint-service.xiaomi

PRODUCT_PACKAGES_REMOVE += \
    android.hardware.biometrics.fingerprint-service.default \
    android.hardware.biometrics.fingerprint-service.lineage \
    android.hardware.biometrics.fingerprint@2.0-service \
    android.hardware.biometrics.fingerprint@2.1-service \
    android.hardware.biometrics.fingerprint@2.2-service.example \
    android.hardware.biometrics.fingerprint@2.3-service.xiaomi

# Prebuilt Applications (SukiSU Ultra, Project Raco & N0Kontzzz Kernel Manager)
PRODUCT_PACKAGES += \
    SukiSU \
    ProjectRaco \
    N0KontzzzManager \
    LinkToWindows \
    DeviceIntegrationService \
    CrossDeviceServiceBroker

# CrossDevice / Link to Windows sysconfig
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/apps/crossdevice-sysconfig.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/crossdevice-sysconfig.xml

# SukiSU Nova Native Libraries & ksud daemon
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libadbroot.so:$(TARGET_COPY_OUT_PRODUCT)/app/SukiSU/lib/arm64/libadbroot.so \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libkptools.so:$(TARGET_COPY_OUT_PRODUCT)/app/SukiSU/lib/arm64/libkptools.so \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libqjzrqrjatag.so:$(TARGET_COPY_OUT_PRODUCT)/app/SukiSU/lib/arm64/libqjzrqrjatag.so \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libflokmmzetq.so:$(TARGET_COPY_OUT_PRODUCT)/app/SukiSU/lib/arm64/libflokmmzetq.so \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libflokmmzetq.so:$(TARGET_COPY_OUT_PRODUCT)/app/SukiSU/lib/arm64/libksud.so \
    $(DEVICE_PATH)/apps/SukiSU/lib/arm64/libflokmmzetq.so:$(TARGET_COPY_OUT_PRODUCT)/bin/ksud

# Preinstalled KernelSU Modules (Project Raco, SUSFS & KSU Allowlist)
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/preinstalled_modules/init.preinstalled_modules.sh:$(TARGET_COPY_OUT_PRODUCT)/bin/init.preinstalled_modules.sh \
    $(DEVICE_PATH)/preinstalled_modules/init.preinstalled_modules.rc:$(TARGET_COPY_OUT_PRODUCT)/etc/init/init.preinstalled_modules.rc \
    $(DEVICE_PATH)/preinstalled_modules/ksu_allowlist:$(TARGET_COPY_OUT_PRODUCT)/etc/preinstalled_modules/ksu_allowlist \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/preinstalled_modules/ProjectRaco,$(TARGET_COPY_OUT_PRODUCT)/etc/preinstalled_modules/ProjectRaco) \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/preinstalled_modules/susfs4ksu,$(TARGET_COPY_OUT_PRODUCT)/etc/preinstalled_modules/susfs4ksu)

# Leica Camera Mod (Infinity-X)
$(call inherit-product, $(LOCAL_PATH)/leica-camera/leica-camera.mk)

# Proprietary vendor blobs
$(call inherit-product, vendor/xiaomi/vayu/vayu-vendor.mk)
