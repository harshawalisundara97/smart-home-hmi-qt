import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Rectangle {
    id: root
    color: Theme.bgElev1

    Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Theme.stroke }

    property string timeText: Qt.formatDateTime(new Date(), "HH:mm")
    property string dateText: Qt.formatDateTime(new Date(), "ddd MMM d").toUpperCase()

    Timer {
        interval: 30000; running: true; repeat: true
        onTriggered: {
            root.timeText = Qt.formatDateTime(new Date(), "HH:mm")
            root.dateText = Qt.formatDateTime(new Date(), "ddd MMM d").toUpperCase()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        spacing: 20

        // Time + date
        RowLayout {
            spacing: 10
            Text {
                text: root.timeText; color: Theme.textHi
                font.family: Theme.fontDisplay; font.pixelSize: 22
                font.weight: Font.Medium
            }
            Text {
                text: root.dateText; color: Theme.textMute
                font.family: Theme.fontMono; font.pixelSize: 11
            }
        }

        Rectangle { width: 1; Layout.preferredHeight: 22; color: Theme.stroke }

        // Weather
        RowLayout {
            spacing: 8
            IconGlyph { name: "cloud"; color: Theme.accent; font.pixelSize: 18 }
            Text { text: "64°"; color: Theme.textHi; font.family: Theme.fontDisplay; font.pixelSize: 16 }
            Text { text: "Partly cloudy"; color: Theme.textMute; font.pixelSize: 12 }
        }

        Rectangle { width: 1; Layout.preferredHeight: 22; color: Theme.stroke }

        // Active scene chip
        Rectangle {
            Layout.preferredHeight: 32
            implicitWidth: sceneRow.implicitWidth + 28
            color: Theme.accentBg
            border.color: Theme.accent
            border.width: 1
            radius: Theme.radiusSm
            Row {
                id: sceneRow
                anchors.centerIn: parent
                spacing: 8
                StatusDot { tone: "accent"; pulse: true; dotSize: 6; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SCENE"; color: Theme.accent
                    font.family: Theme.fontDisplay; font.pixelSize: 10
                    font.letterSpacing: 2
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: SceneManager.currentScene
                    color: Theme.accent
                    font.family: Theme.fontDisplay; font.pixelSize: 13
                    font.weight: Font.DemiBold; font.letterSpacing: 1
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Right indicators
        RowLayout {
            spacing: 16
            RowLayout {
                spacing: 6
                IconGlyph { name: "router"; color: Theme.textMute; font.pixelSize: 16 }
                Text { text: "24 NODES"; color: Theme.textMute; font.family: Theme.fontMono; font.pixelSize: 11 }
            }
            RowLayout {
                spacing: 6
                IconGlyph { name: "wifi"; color: Theme.ok; font.pixelSize: 16 }
                Text { text: "5.0 GHz"; color: Theme.textMute; font.family: Theme.fontMono; font.pixelSize: 11 }
            }
            RowLayout {
                spacing: 6
                StatusDot { tone: "ok"; pulse: true }
                Text { text: "SYSTEM OK"; color: Theme.ok; font.family: Theme.fontDisplay; font.pixelSize: 11; font.letterSpacing: 2 }
            }
        }
    }
}
