ARCHS = armv7
TARGET = iphone:clang:latest:6.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModernSix
ModernSix_FILES = Tweak.xm
ModernSix_CFLAGS = -fblocks
ModernSix_FRAMEWORKS = UIKit Foundation MediaPlayer

BUNDLE_NAME = ModernSixPrefs
ModernSixPrefs_FILES = MSRootListController.m
ModernSixPrefs_FRAMEWORKS = UIKit
ModernSixPrefs_PRIVATE_FRAMEWORKS = Preferences
ModernSixPrefs_INSTALL_PATH = /Library/PreferenceBundles

include $(THEOS_MAKE_PATH)/tweak.mk
include $(THEOS_MAKE_PATH)/bundle.mk
