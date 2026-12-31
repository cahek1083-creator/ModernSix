ARCHS = armv7
TARGET = iphone:clang:latest:6.0
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ModernSix
ModernSix_FILES = Tweak.xm
ModernSix_FRAMEWORKS = UIKit Foundation
ModernSix_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
