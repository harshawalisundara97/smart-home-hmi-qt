QT += quick quickcontrols2

CONFIG += c++17 qmltypes

TARGET   = SmartHomeHMI
TEMPLATE = app

# QML module identity — used by QML_ELEMENT / QML_SINGLETON macros
QML_IMPORT_NAME          = SmartHomeHMI
QML_IMPORT_MAJOR_VERSION = 1

SOURCES += \
    src/main.cpp \
    src/ScreenCapture.cpp \
    src/ClimateController.cpp \
    src/DeviceModel.cpp \
    src/EnergyMonitor.cpp \
    src/LightingController.cpp \
    src/SceneManager.cpp \
    src/SecurityController.cpp

HEADERS += \
    src/ClimateController.h \
    src/DeviceModel.h \
    src/EnergyMonitor.h \
    src/LightingController.h \
    src/SceneManager.h \
    src/ScreenCapture.h \
    src/SecurityController.h

INCLUDEPATH += $$PWD/src

RESOURCES += \
    qml.qrc \
    assets.qrc

# Default install rules
qnx:                            target.path = /tmp/$${TARGET}/bin
else: unix:!android:            target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

android {
    ANDROID_ABIS = armeabi-v7a arm64-v8a x86 x86_64
}

# Qt 6.10.x bug: qyieldcpu.h uses __yield() on ARM without including <arm_acle.h>.
# Demote the error on Apple Silicon; harmless on x86_64.
macos: QMAKE_CXXFLAGS += -Wno-error=implicit-function-declaration
