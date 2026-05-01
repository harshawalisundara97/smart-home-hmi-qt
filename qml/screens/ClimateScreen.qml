import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: Theme.gapMd

        // ---- Left: thermostat dial area ----
        Panel {
            Layout.preferredWidth: 300
            Layout.fillHeight: true
            eyebrow: "Thermostat"
            title: "Indoor Climate"
            brackets: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.gapLg

                // Big temp display
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 180

                    Rectangle {
                        anchors.centerIn: parent
                        width: 160; height: 160; radius: 80
                        color: Theme.bgElev2
                        border.color: Theme.accent
                        border.width: 2

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 2
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: ClimateController.currentTemp.toFixed(1)
                                color: Theme.accent
                                font.family: Theme.fontDisplay
                                font.pixelSize: 40
                                font.weight: Font.Medium
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "°F  CURRENT"
                                color: Theme.textMute
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.letterSpacing: 1
                            }
                        }
                    }
                }

                // Target temp row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.gapSm
                    Text {
                        text: "TARGET"
                        color: Theme.textMute
                        font.family: Theme.fontDisplay; font.pixelSize: 11
                        font.letterSpacing: 2; font.capitalization: Font.AllUppercase
                        Layout.alignment: Qt.AlignVCenter
                    }
                    Item { Layout.fillWidth: true }
                    TouchButton {
                        text: "−"
                        sizeHint: -1
                        onClicked: ClimateController.targetTemp = ClimateController.targetTemp - 1
                    }
                    Text {
                        text: ClimateController.targetTemp.toFixed(0) + "°"
                        color: Theme.textHi
                        font.family: Theme.fontDisplay; font.pixelSize: 22
                        font.weight: Font.DemiBold
                        Layout.alignment: Qt.AlignVCenter
                    }
                    TouchButton {
                        text: "+"
                        sizeHint: -1
                        onClicked: ClimateController.targetTemp = ClimateController.targetTemp + 1
                    }
                }

                // Humidity
                KPI {
                    Layout.fillWidth: true
                    label: "Humidity"
                    value: ClimateController.humidity.toFixed(0)
                    unit: "%"
                    tone: "mute"
                    sub: ClimateController.humidity < 30 ? "Dry"
                       : ClimateController.humidity > 60 ? "Humid"
                       : "Comfortable"
                }

                Item { Layout.fillHeight: true }
            }
        }

        // ---- Right: mode selectors ----
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.gapMd

            // Mode panel
            Panel {
                Layout.fillWidth: true
                eyebrow: "Operation"
                title: "Mode"

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.gapMd

                    Segmented {
                        Layout.fillWidth: true
                        currentValue: ClimateController.mode
                        options: [
                            { value: "cool", label: "Cool" },
                            { value: "heat", label: "Heat" },
                            { value: "fan",  label: "Fan" },
                            { value: "off",  label: "Off" }
                        ]
                        onSelected: (v) => ClimateController.mode = v
                    }

                    RowLayout {
                        spacing: Theme.gapSm
                        IconGlyph {
                            name: ClimateController.mode === "cool" ? "snow"
                                : ClimateController.mode === "heat" ? "sun"
                                : ClimateController.mode === "fan"  ? "fan"
                                : "x"
                            color: ClimateController.mode === "off" ? Theme.textDim : Theme.accent
                            font.pixelSize: 20
                        }
                        Text {
                            text: ClimateController.mode === "cool" ? "Cooling active"
                                : ClimateController.mode === "heat" ? "Heating active"
                                : ClimateController.mode === "fan"  ? "Fan only"
                                : "System off"
                            color: ClimateController.mode === "off" ? Theme.textMute : Theme.textBase
                            font.family: Theme.fontBody; font.pixelSize: 13
                        }
                        Item { Layout.fillWidth: true }
                        StatusDot {
                            tone: ClimateController.mode === "off" ? "mute" : "accent"
                            pulse: ClimateController.mode !== "off"
                        }
                    }
                }
            }

            // Fan panel
            Panel {
                Layout.fillWidth: true
                eyebrow: "Ventilation"
                title: "Fan Mode"

                Segmented {
                    anchors.fill: parent
                    currentValue: ClimateController.fanMode
                    options: [
                        { value: "auto",    label: "Auto" },
                        { value: "low",     label: "Low" },
                        { value: "medium",  label: "Medium" },
                        { value: "high",    label: "High" }
                    ]
                    onSelected: (v) => ClimateController.fanMode = v
                }
            }

            // Live stats
            Panel {
                Layout.fillWidth: true
                Layout.fillHeight: true
                eyebrow: "Live Stats"
                title: "Readings"

                GridLayout {
                    anchors.fill: parent
                    columns: 2
                    columnSpacing: Theme.gapMd
                    rowSpacing: Theme.gapSm

                    KPI {
                        Layout.fillWidth: true
                        label: "Setpoint Delta"
                        value: (ClimateController.targetTemp - ClimateController.currentTemp).toFixed(1)
                        unit: "°F"
                        tone: Math.abs(ClimateController.targetTemp - ClimateController.currentTemp) < 1 ? "ok" : "warn"
                    }
                    KPI {
                        Layout.fillWidth: true
                        label: "Fan"
                        value: ClimateController.fanMode.toUpperCase()
                        tone: "mute"
                    }
                }
            }
        }
    }
}
