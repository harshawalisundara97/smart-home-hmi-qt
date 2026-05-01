import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Effects
import SmartHomeHMI

ApplicationWindow {
    id: app
    width: 1280
    height: 800
    visible: true
    title: "Smart Home HMI"
    color: Theme.bgBase

    property string currentScreen: "dashboard"

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            Layout.preferredWidth: 84
            Layout.fillHeight: true
            currentScreen: app.currentScreen
            onNavigate: (id) => {
                app.currentScreen = id
                stack.replaceCurrent(id)
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            StatusBar {
                Layout.fillWidth: true
                Layout.preferredHeight: 48
            }

            StackView {
                id: stack
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                function replaceCurrent(id) {
                    var src = ({
                        dashboard: "screens/DashboardScreen.qml",
                        lighting:  "screens/LightingScreen.qml",
                        climate:   "screens/ClimateScreen.qml",
                        security:  "screens/SecurityScreen.qml",
                        energy:    "screens/EnergyScreen.qml",
                        settings:  "screens/SettingsScreen.qml"
                    })[id]
                    if (src) replace(src)
                }
                initialItem: "screens/DashboardScreen.qml"

                replaceEnter: Transition {
                    ParallelAnimation {
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
                        NumberAnimation { property: "y"; from: 8; to: 0; duration: 220; easing.type: Easing.OutCubic }
                    }
                }
                replaceExit: Transition {
                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 120 }
                }
            }
        }
    }
}
