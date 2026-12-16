import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Slim global bar: clock, live home status chips, notifications, theme.
Rectangle {
    id: root
    property bool compact: false
    property bool wide: true
    signal notificationsClicked()

    implicitHeight: compact ? 60 : 64
    color: Theme.bg
    Behavior on color { ColorAnimation { duration: Theme.durBase } }

    property date now: new Date()
    Timer { interval: 15000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.compact ? Theme.s4 : Theme.s8
        anchors.rightMargin: root.compact ? Theme.s4 : Theme.s8
        spacing: Theme.s3

        // Compact: brand mark
        Rectangle {
            visible: root.compact
            implicitWidth: 32; implicitHeight: 32; radius: 10
            color: Theme.accent
            Icon { anchors.centerIn: parent; name: "home"; size: 18; strokeWidth: 2.2; color: Theme.textOnAccent }
        }
        ColumnLayout {
            spacing: 0
            AppText {
                text: Qt.formatTime(root.now, "HH:mm")
                variant: "h3"
                font.weight: Font.DemiBold
            }
            AppText {
                text: Qt.formatDate(root.now, root.compact ? "ddd d MMM" : "dddd, d MMMM")
                variant: "caption"
                subtle: true
            }
        }

        Item { Layout.fillWidth: true }

        Chip {
            visible: root.wide
            iconName: "sparkles"
            text: SceneManager.currentScene
            tone: "accent"
        }
        Chip {
            visible: !root.compact
            iconName: HomeStatus.modeIcon(ClimateController.mode)
            text: Theme.tempText(ClimateController.currentTemp, 1) + " inside"
            tone: HomeStatus.modeTone(ClimateController.mode)
        }
        Chip {
            visible: !root.compact
            iconName: SecurityController.armed ? "shieldCheck" : "shieldOff"
            text: SecurityController.armed ? "Armed" : "Disarmed"
            tone: SecurityController.armed ? "success" : "warning"
        }
        IconButton {
            iconName: Theme.dark ? "sun" : "moon"
            tooltip: Theme.dark ? "Switch to light theme" : "Switch to dark theme"
            onClicked: Theme.dark = !Theme.dark
        }
        IconButton {
            iconName: "bell"
            tooltip: "Notifications"
            badge: HomeStatus.alertCount
            onClicked: root.notificationsClicked()
        }
    }
}
