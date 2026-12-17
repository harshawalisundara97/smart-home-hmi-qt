cmake_minimum_required(VERSION 3.21)
project(SmartHomeHMI VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(SmartHomeHMI
    src/main.cpp
    src/ClimateController.cpp
    src/ClimateController.h
    src/LightingController.cpp
    src/LightingController.h
    src/SecurityController.cpp
    src/SecurityController.h
    src/EnergyMonitor.cpp
    src/EnergyMonitor.h
    src/SceneManager.cpp
    src/SceneManager.h
    src/DeviceModel.cpp
    src/DeviceModel.h
    src/ScreenCapture.cpp
    src/ScreenCapture.h
)

set_source_files_properties(qml/HomeStatus.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set_source_files_properties(qml/components/UiBus.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Serve QML at the module root (qrc:/qt/qml/SmartHomeHMI/Main.qml) to match
# main.cpp and the qmake build.
set_source_files_properties(qml/Main.qml PROPERTIES QT_RESOURCE_ALIAS Main.qml)
set_source_files_properties(qml/HomeStatus.qml PROPERTIES QT_RESOURCE_ALIAS HomeStatus.qml)
set_source_files_properties(qml/Theme.qml PROPERTIES QT_RESOURCE_ALIAS Theme.qml)
set_source_files_properties(qml/chrome/BottomNav.qml PROPERTIES QT_RESOURCE_ALIAS chrome/BottomNav.qml)
set_source_files_properties(qml/chrome/NotificationDrawer.qml PROPERTIES QT_RESOURCE_ALIAS chrome/NotificationDrawer.qml)
set_source_files_properties(qml/chrome/Sidebar.qml PROPERTIES QT_RESOURCE_ALIAS chrome/Sidebar.qml)
set_source_files_properties(qml/chrome/TopBar.qml PROPERTIES QT_RESOURCE_ALIAS chrome/TopBar.qml)
set_source_files_properties(qml/components/ActivityList.qml PROPERTIES QT_RESOURCE_ALIAS components/ActivityList.qml)
set_source_files_properties(qml/components/AppButton.qml PROPERTIES QT_RESOURCE_ALIAS components/AppButton.qml)
set_source_files_properties(qml/components/AppDialog.qml PROPERTIES QT_RESOURCE_ALIAS components/AppDialog.qml)
set_source_files_properties(qml/components/AppText.qml PROPERTIES QT_RESOURCE_ALIAS components/AppText.qml)
set_source_files_properties(qml/components/BarChart.qml PROPERTIES QT_RESOURCE_ALIAS components/BarChart.qml)
set_source_files_properties(qml/components/Card.qml PROPERTIES QT_RESOURCE_ALIAS components/Card.qml)
set_source_files_properties(qml/components/Chip.qml PROPERTIES QT_RESOURCE_ALIAS components/Chip.qml)
set_source_files_properties(qml/components/DeviceTile.qml PROPERTIES QT_RESOURCE_ALIAS components/DeviceTile.qml)
set_source_files_properties(qml/components/EmptyState.qml PROPERTIES QT_RESOURCE_ALIAS components/EmptyState.qml)
set_source_files_properties(qml/components/Icon.qml PROPERTIES QT_RESOURCE_ALIAS components/Icon.qml)
set_source_files_properties(qml/components/IconButton.qml PROPERTIES QT_RESOURCE_ALIAS components/IconButton.qml)
set_source_files_properties(qml/components/LightDialog.qml PROPERTIES QT_RESOURCE_ALIAS components/LightDialog.qml)
set_source_files_properties(qml/components/PinPad.qml PROPERTIES QT_RESOURCE_ALIAS components/PinPad.qml)
set_source_files_properties(qml/components/ProgressRing.qml PROPERTIES QT_RESOURCE_ALIAS components/ProgressRing.qml)
set_source_files_properties(qml/components/ScreenPage.qml PROPERTIES QT_RESOURCE_ALIAS components/ScreenPage.qml)
set_source_files_properties(qml/components/SectionHeader.qml PROPERTIES QT_RESOURCE_ALIAS components/SectionHeader.qml)
set_source_files_properties(qml/components/Segmented.qml PROPERTIES QT_RESOURCE_ALIAS components/Segmented.qml)
set_source_files_properties(qml/components/Sparkline.qml PROPERTIES QT_RESOURCE_ALIAS components/Sparkline.qml)
set_source_files_properties(qml/components/StatTile.qml PROPERTIES QT_RESOURCE_ALIAS components/StatTile.qml)
set_source_files_properties(qml/components/CompassLogo.qml PROPERTIES QT_RESOURCE_ALIAS components/CompassLogo.qml)
set_source_files_properties(qml/components/StatusDot.qml PROPERTIES QT_RESOURCE_ALIAS components/StatusDot.qml)
set_source_files_properties(qml/components/ThermostatDial.qml PROPERTIES QT_RESOURCE_ALIAS components/ThermostatDial.qml)
set_source_files_properties(qml/components/ToastHost.qml PROPERTIES QT_RESOURCE_ALIAS components/ToastHost.qml)
set_source_files_properties(qml/components/Toggle.qml PROPERTIES QT_RESOURCE_ALIAS components/Toggle.qml)
set_source_files_properties(qml/components/TouchSlider.qml PROPERTIES QT_RESOURCE_ALIAS components/TouchSlider.qml)
set_source_files_properties(qml/components/UiBus.qml PROPERTIES QT_RESOURCE_ALIAS components/UiBus.qml)
set_source_files_properties(qml/screens/ClimateScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/ClimateScreen.qml)
set_source_files_properties(qml/screens/DashboardScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/DashboardScreen.qml)
set_source_files_properties(qml/screens/DevicesScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/DevicesScreen.qml)
set_source_files_properties(qml/screens/EnergyScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/EnergyScreen.qml)
set_source_files_properties(qml/screens/LightingScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/LightingScreen.qml)
set_source_files_properties(qml/screens/ScenesScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/ScenesScreen.qml)
set_source_files_properties(qml/screens/SecurityScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/SecurityScreen.qml)
set_source_files_properties(qml/screens/SettingsScreen.qml PROPERTIES QT_RESOURCE_ALIAS screens/SettingsScreen.qml)

qt_add_qml_module(SmartHomeHMI
    URI SmartHomeHMI
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/HomeStatus.qml
        qml/Theme.qml
        qml/chrome/BottomNav.qml
        qml/chrome/NotificationDrawer.qml
        qml/chrome/Sidebar.qml
        qml/chrome/TopBar.qml
        qml/components/ActivityList.qml
        qml/components/AppButton.qml
        qml/components/AppDialog.qml
        qml/components/AppText.qml
        qml/components/BarChart.qml
        qml/components/Card.qml
        qml/components/Chip.qml
        qml/components/DeviceTile.qml
        qml/components/EmptyState.qml
        qml/components/Icon.qml
        qml/components/IconButton.qml
        qml/components/LightDialog.qml
        qml/components/PinPad.qml
        qml/components/ProgressRing.qml
        qml/components/ScreenPage.qml
        qml/components/SectionHeader.qml
        qml/components/Segmented.qml
        qml/components/Sparkline.qml
        qml/components/StatTile.qml
        qml/components/CompassLogo.qml
        qml/components/StatusDot.qml
        qml/components/ThermostatDial.qml
        qml/components/ToastHost.qml
        qml/components/Toggle.qml
        qml/components/TouchSlider.qml
        qml/components/UiBus.qml
        qml/screens/ClimateScreen.qml
        qml/screens/DashboardScreen.qml
        qml/screens/DevicesScreen.qml
        qml/screens/EnergyScreen.qml
        qml/screens/LightingScreen.qml
        qml/screens/ScenesScreen.qml
        qml/screens/SecurityScreen.qml
        qml/screens/SettingsScreen.qml
    RESOURCES
        assets/fonts/README.txt
        assets/brand/compass-mark-dark.jpg
)

target_include_directories(SmartHomeHMI PRIVATE src)

# Windows: GUI app (no console window) with the Compass icon.
# windows/app.ico is generated by the Windows build workflow.
set_target_properties(SmartHomeHMI PROPERTIES WIN32_EXECUTABLE ON MACOSX_BUNDLE ON)
if(WIN32 AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/windows/app.ico")
    target_sources(SmartHomeHMI PRIVATE windows/app.rc)
endif()

target_link_libraries(SmartHomeHMI PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

install(TARGETS SmartHomeHMI
    BUNDLE  DESTINATION .
    RUNTIME DESTINATION bin
    LIBRARY DESTINATION lib
)
