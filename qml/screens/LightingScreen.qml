import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: Theme.gapMd

        // Header row
        RowLayout {
            spacing: Theme.gapMd
            Text {
                text: "Lighting Control"
                color: Theme.textHi
                font.family: Theme.fontDisplay
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            KPI {
                implicitWidth: 120
                label: "Active"
                value: LightingController.activeCount.toString()
                unit: "zones"
                tone: LightingController.activeCount > 0 ? "accent" : "mute"
            }
            TouchButton { text: "All On";  onClicked: LightingController.allOn() }
            TouchButton { text: "All Off"; onClicked: LightingController.allOff() }
        }

        // Room grid
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            rowSpacing: Theme.gapMd
            columnSpacing: Theme.gapMd

            Repeater {
                model: Object.keys(LightingController.rooms).sort()

                delegate: Panel {
                    required property string modelData
                    property var room: LightingController.rooms[modelData] || {}
                    property bool roomOn: room.on || false
                    property int roomBright: room.brightness || 80
                    property int roomCt: room.colorTemp || 4000

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    eyebrow: modelData
                    title: room.name || modelData

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.gapMd

                        // On/off row
                        RowLayout {
                            StatusDot {
                                tone: roomOn ? "accent" : "mute"
                                pulse: roomOn
                            }
                            Text {
                                text: roomOn ? "ON" : "OFF"
                                color: roomOn ? Theme.accent : Theme.textMute
                                font.family: Theme.fontDisplay
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                font.letterSpacing: 1
                            }
                            Item { Layout.fillWidth: true }
                            Toggle {
                                checked: roomOn
                                onToggled: (v) => LightingController.setOn(modelData, v)
                            }
                        }

                        // Brightness
                        ColumnLayout {
                            visible: roomOn
                            spacing: 6
                            RowLayout {
                                Text {
                                    text: "BRIGHTNESS"
                                    color: Theme.textMute
                                    font.family: Theme.fontDisplay; font.pixelSize: 10
                                    font.letterSpacing: 2; font.capitalization: Font.AllUppercase
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: roomBright + "%"
                                    color: Theme.textBase
                                    font.family: Theme.fontMono; font.pixelSize: 12
                                }
                            }
                            TouchSlider {
                                Layout.fillWidth: true
                                value: roomBright
                                from: 1; to: 100
                                onMoved: (v) => LightingController.setBrightness(modelData, Math.round(v))
                            }
                        }

                        // Color temp
                        ColumnLayout {
                            visible: roomOn
                            spacing: 6
                            RowLayout {
                                Text {
                                    text: "COLOR TEMP"
                                    color: Theme.textMute
                                    font.family: Theme.fontDisplay; font.pixelSize: 10
                                    font.letterSpacing: 2; font.capitalization: Font.AllUppercase
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: roomCt + "K"
                                    color: Theme.textBase
                                    font.family: Theme.fontMono; font.pixelSize: 12
                                }
                            }
                            TouchSlider {
                                Layout.fillWidth: true
                                value: roomCt
                                from: 2700; to: 6500
                                gradientStops: true
                                onMoved: (v) => LightingController.setColorTemp(modelData, Math.round(v))
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
