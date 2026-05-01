import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Rectangle {
    id: root
    property string currentScreen: "dashboard"
    signal navigate(string id)

    color: Theme.bgElev1
    border.color: Theme.stroke
    border.width: 0

    // Right border only
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: parent.bottom
        width: 1; color: Theme.stroke
    }

    readonly property var navItems: [
        { id: "dashboard", label: "Dashboard", icon: "home" },
        { id: "lighting",  label: "Lighting",  icon: "bulb" },
        { id: "climate",   label: "Climate",   icon: "thermo" },
        { id: "security",  label: "Security",  icon: "shield" },
        { id: "energy",    label: "Energy",    icon: "bolt" },
        { id: "settings",  label: "Scenes",    icon: "gear" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Logo mark
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            color: "transparent"
            Rectangle {
                width: parent.width; height: 1; color: Theme.strokeSubtle
                anchors.bottom: parent.bottom
            }
            Item {
                anchors.centerIn: parent
                width: 38; height: 38
                Rectangle {
                    anchors.centerIn: parent
                    width: 28; height: 28
                    color: Theme.accentBg
                    border.color: Theme.accent
                    border.width: 1
                    rotation: 45
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 8; height: 8; radius: 4
                    color: Theme.accent
                }
            }
        }

        // Nav items
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 14
            spacing: 4

            Repeater {
                model: root.navItems
                delegate: Rectangle {
                    required property var modelData
                    property bool active: root.currentScreen === modelData.id
                    Layout.fillWidth: true
                    Layout.preferredHeight: 64
                    Layout.leftMargin: 8
                    Layout.rightMargin: 8
                    color: active ? Theme.accentBg : "transparent"
                    border.color: active ? Theme.accent : "transparent"
                    border.width: 1
                    radius: Theme.radiusSm

                    // Active indicator pip
                    Rectangle {
                        visible: parent.active
                        x: -9
                        y: (parent.height - 28) / 2
                        width: 3; height: 28; radius: 2
                        color: Theme.accent
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        IconGlyph {
                            Layout.alignment: Qt.AlignHCenter
                            name: parent.parent.modelData.icon
                            font.pixelSize: 22
                            color: parent.parent.active ? Theme.accent : Theme.textMute
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: parent.parent.modelData.label
                            color: parent.parent.active ? Theme.accent : Theme.textMute
                            font.family: Theme.fontDisplay
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1
                            font.capitalization: Font.AllUppercase
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.navigate(parent.modelData.id)
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }

        // Bottom — alert/version
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 80
            color: "transparent"
            Rectangle {
                width: parent.width; height: 1; color: Theme.strokeSubtle
            }
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    width: 44; height: 44; radius: Theme.radiusSm
                    color: Theme.warnBg
                    border.color: Theme.warn; border.width: 1
                    IconGlyph { anchors.centerIn: parent; name: "bell"; color: Theme.warn; font.pixelSize: 20 }
                    Rectangle {
                        anchors.right: parent.right; anchors.top: parent.top
                        anchors.margins: -3
                        width: 16; height: 16; radius: 8
                        color: Theme.warn
                        Text { anchors.centerIn: parent; text: "1"; color: Theme.bgBase
                               font.family: Theme.fontDisplay; font.pixelSize: 10; font.weight: Font.Bold }
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "v2.4"
                    color: Theme.textDim
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.letterSpacing: 1
                }
            }
        }
    }
}
