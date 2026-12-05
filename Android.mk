# Copyright (C) 2026 Archimedes contributors
# SPDX-License-Identifier: Apache-2.0
#
# The blob manifest (ydt1-vendor.mk) is inherited from
# device/ydt1/ydt1/device.mk. It must NOT be included from here: Android.mk
# files are evaluated after product config is finalized, at which point
# PRODUCT_COPY_FILES is readonly.
#
# Runtime resource overlays can't be installed with PRODUCT_COPY_FILES on
# Android 11+, so they are declared here as prebuilts into /vendor/overlay.
# The two donor engineering apps (EmCamera, MTKThermalManager) are deliberately
# not shipped.

LOCAL_PATH := $(call my-dir)

define vendor-overlay
include $(CLEAR_VARS)
LOCAL_MODULE        := $(1)
LOCAL_MODULE_CLASS  := ETC
LOCAL_MODULE_SUFFIX := .apk
LOCAL_MODULE_PATH   := $(TARGET_OUT_VENDOR)/overlay
LOCAL_SRC_FILES     := proprietary/overlay/$(2)
include $(BUILD_PREBUILT)
endef

$(eval $(call vendor-overlay,framework-res__auto_generated_rro,framework-res__auto_generated_rro.apk))
$(eval $(call vendor-overlay,ImsFrameworkOverlay,ImsFrameworkOverlay.apk))
$(eval $(call vendor-overlay,ArchimedesVoiceCapable,ArchimedesVoiceCapable.apk))
$(eval $(call vendor-overlay,DisplayCutoutEmulationCornerOverlay,DisplayCutoutEmulationCorner/DisplayCutoutEmulationCornerOverlay.apk))
$(eval $(call vendor-overlay,DisplayCutoutEmulationDoubleOverlay,DisplayCutoutEmulationDouble/DisplayCutoutEmulationDoubleOverlay.apk))
$(eval $(call vendor-overlay,DisplayCutoutEmulationTallOverlay,DisplayCutoutEmulationTall/DisplayCutoutEmulationTallOverlay.apk))
