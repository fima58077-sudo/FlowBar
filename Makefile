ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:14.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FlowBar
FlowBar_FILES = Tweak.x
FlowBar_CFLAGS = -fobjc-arc
FlowBar_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
