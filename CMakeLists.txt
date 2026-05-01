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
)

qt_add_qml_module(SmartHomeHMI
    URI SmartHomeHMI
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/Theme.qml
        qml/components/Panel.qml
        qml/components/TouchButton.qml
        qml/components/Toggle.qml
        qml/components/TouchSlider.qml
        qml/components/Segmented.qml
        qml/components/KPI.qml
        qml/components/StatusDot.qml
        qml/components/CornerBrackets.qml
        qml/components/IconGlyph.qml
        qml/components/Sparkline.qml
        qml/chrome/Sidebar.qml
        qml/chrome/StatusBar.qml
        qml/screens/DashboardScreen.qml
        qml/screens/LightingScreen.qml
        qml/screens/ClimateScreen.qml
        qml/screens/SecurityScreen.qml
        qml/screens/EnergyScreen.qml
        qml/screens/SettingsScreen.qml
    RESOURCES
        assets/fonts/README.txt
)

target_include_directories(SmartHomeHMI PRIVATE src)

target_link_libraries(SmartHomeHMI PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

install(TARGETS SmartHomeHMI
    BUNDLE  DESTINATION .
    RUNTIME DESTINATION bin
    LIBRARY DESTINATION lib
)
