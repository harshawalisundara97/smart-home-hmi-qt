import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: Theme.gapMd

        // ---- Left: scenes ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Scenes"
            title: "Room Presets"
            brackets: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.gapSm

                // Active scene indicator
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 48
                    radius: Theme.radiusSm
                    color: Theme.accentBg
                    border.color: Theme.accent; border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12; anchors.rightMargin: 12
                        StatusDot { tone: "accent"; pulse: true }
                        Text {
                            text: "ACTIVE SCENE"
                            color: Theme.textMute
                            font.family: Theme.fontDisplay; font.pixelSize: 10
                            font.letterSpacing: 2; font.capitalization: Font.AllUppercase
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: SceneManager.currentScene
                            color: Theme.accent
                            font.family: Theme.fontDisplay; font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }
                    }
                }

                // Scene list
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: SceneManager.scenes
                    clip: true
                    spacing: 6

                    delegate: Rectangle {
                        required property var modelData
                        property bool isActive: SceneManager.currentScene === (modelData.name || "")

                        width: ListView.view.width
                        height: 64
                        radius: Theme.radiusSm
                        color: isActive ? Theme.accentBg : Theme.bgElev2
                        border.color: isActive ? Theme.accent : Theme.stroke
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12; anchors.rightMargin: 12
                            spacing: Theme.gapMd

                            // Icon circle
                            Rectangle {
                                width: 40; height: 40; radius: 20
                                color: isActive ? Theme.accentBgHi : Theme.bgElev3
                                border.color: isActive ? Theme.accent : Theme.strokeStrong
                                border.width: 1
                                IconGlyph {
                                    anchors.centerIn: parent
                                    name: modelData.icon || "gear"
                                    color: isActive ? Theme.accent : Theme.textMute
                                    font.pixelSize: 18
                                }
                            }

                            ColumnLayout {
                                spacing: 3
                                Text {
                                    text: modelData.name || ""
                                    color: isActive ? Theme.accent : Theme.textBase
                                    font.family: Theme.fontDisplay; font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: modelData.description || ""
                                    color: Theme.textMute
                                    font.family: Theme.fontBody; font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }

                            Item { Layout.fillWidth: true }

                            TouchButton {
                                text: isActive ? "Active" : "Activate"
                                active: isActive
                                onClicked: {
                                    SceneManager.currentScene = modelData.name
                                    LightingController.applyScene(modelData.name)
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---- Right: automations ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Automations"
            title: "Scheduled Rules"

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.gapSm

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: SceneManager.automations
                    clip: true
                    spacing: 6

                    delegate: Rectangle {
                        required property var modelData
                        property bool enabled: modelData.enabled !== false

                        width: ListView.view.width
                        height: 72
                        radius: Theme.radiusSm
                        color: Theme.bgElev2
                        border.color: enabled ? Theme.stroke : Theme.strokeSubtle
                        border.width: 1
                        opacity: enabled ? 1.0 : 0.5

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12; anchors.rightMargin: 12
                            spacing: Theme.gapMd

                            // Time chip
                            Rectangle {
                                width: 56; height: 56; radius: Theme.radiusSm
                                color: Theme.bgElev3
                                border.color: Theme.strokeStrong; border.width: 1
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 0
                                    IconGlyph {
                                        Layout.alignment: Qt.AlignHCenter
                                        name: "clock"; color: Theme.textMute; font.pixelSize: 16
                                    }
                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: modelData.time || "--:--"
                                        color: Theme.textBase
                                        font.family: Theme.fontMono; font.pixelSize: 11
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.name || ""
                                    color: Theme.textHi
                                    font.family: Theme.fontDisplay; font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.description || ""
                                    color: Theme.textMute
                                    font.family: Theme.fontBody; font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                                RowLayout {
                                    spacing: 6
                                    Repeater {
                                        model: modelData.days || []
                                        delegate: Rectangle {
                                            required property string modelData
                                            width: 28; height: 18; radius: Theme.radiusSm
                                            color: Theme.bgElev3
                                            border.color: Theme.strokeStrong; border.width: 1
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData
                                                color: Theme.textMute
                                                font.family: Theme.fontMono; font.pixelSize: 9
                                            }
                                        }
                                    }
                                }
                            }

                            Toggle {
                                checked: enabled
                            }
                        }
                    }
                }
            }
        }
    }
}
