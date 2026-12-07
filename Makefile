FINALPACKAGE=1

# 无根（rootless）包，装到 /var/jb —— Dopamine / palera1n rootless / XinaA15 都用这个。
# roothide 需要打 tweaksupport 路径的包，把下面一行去掉再按 roothide 的方式打包。
THEOS_PACKAGE_SCHEME=rootless

TARGET := iphone:clang:16.5:15.0

# macOS / GitHub Actions 上可以双切片；Linux 上的 ld64.lld 生成不了正确的 arm64e，
# 在 Linux 编就把这行改成 ARCHS = arm64
ARCHS = arm64 arm64e

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = RemoteCompanionCN
RemoteCompanionCN_FILES = RemoteCompanionCN.x
RemoteCompanionCN_CFLAGS = -fobjc-arc -Wno-unused-function
RemoteCompanionCN_FRAMEWORKS = UIKit Foundation

include $(THEOS_MAKE_PATH)/tweak.mk
