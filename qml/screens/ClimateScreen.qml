import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Thermostat: draggable dial + mode / fan selection + live readings.
ScreenPage {
    id: page
    title: "Climate"
    subtitle: HomeStatus.climateSummary

    readonly property real delta: ClimateController.targetTemp - ClimateController.currentTemp

    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 1 ? 1 : 2
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4

        // Dial
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            revealIndex: 0
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s4
                ThermostatDial {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: Math.min(320, parent.width)
                    Layout.preferredHeight: Layout.preferredWidth
                    target: ClimateController.targetTemp
                    current: ClimateController.currentTemp
                    mode: ClimateController.mode
                    onTargetRequested: (f) => ClimateController.targetTemp = f
                }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Theme.s6
                    IconButton {
                        iconName: "minus"; tooltip: "Lower target"; diameter: 52
                        enabled: ClimateController.targetTemp > 50
                        onClicked: ClimateController.targetTemp = Math.round(ClimateController.targetTemp) - 1
                    }
                    ColumnLayout {
                        spacing: 0
                        AppText { Layout.alignment: Qt.AlignHCenter; text: "Target"; variant: "caption"; subtle: true }
                        AppText { Layout.alignment: Qt.AlignHCenter; text: "50–90 °F"; variant: "caption"; subtle: true; visible: !Theme.useCelsius }
                        AppText { Layout.alignment: Qt.AlignHCenter; text: "10–32 °C"; variant: "caption"; subtle: true; visible: Theme.useCelsius }
                    }
                    IconButton {
                        iconName: "plus"; tooltip: "Raise target"; diameter: 52
                        enabled: ClimateController.targetTemp < 90
                        onClicked: ClimateController.targetTemp = Math.round(ClimateController.targetTemp) + 1
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            spacing: Theme.s4

            Card {
                Layout.fillWidth: true
                revealIndex: 1
                ColumnLayout {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    spacing: Theme.s3
                    AppText { text: "Mode"; variant: "h3"; font.weight: Font.DemiBold }
                    Segmented {
                        Layout.fillWidth: true
                        fill: true
                        implicitHeight: 48
                        currentValue: ClimateController.mode
                        tone: HomeStatus.modeTone(ClimateController.mode)
                        options: [
                            { value: "cool", label: "Cool", icon: "snow" },
                            { value: "heat", label: "Heat", icon: "flame" },
                            { value: "fan",  label: "Fan",  icon: "fan" },
                            { value: "off",  label: "Off",  icon: "power" }
                        ]
                        onSelected: (v) => {
                            ClimateController.mode = v
                            UiBus.toast("Mode: " + HomeStatus.modeLabel(ClimateController.mode), HomeStatus.modeTone(ClimateController.mode), HomeStatus.modeIcon(ClimateController.mode))
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.s2
                        StatusDot { tone: HomeStatus.modeTone(ClimateController.mode); pulse: ClimateController.mode !== "off" && Math.abs(page.delta) >= 0.5 }
                        AppText { text: HomeStatus.climateSummary; variant: "caption"; muted: true; Layout.fillWidth: true }
                    }
                }
            }

            Card {
                Layout.fillWidth: true
                revealIndex: 2
                ColumnLayout {
                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                    spacing: Theme.s3
                    AppText { text: "Fan speed"; variant: "h3"; font.weight: Font.DemiBold }
                    Segmented {
                        Layout.fillWidth: true
                        fill: true
                        currentValue: ClimateController.fanMode
                        options: [
                            { value: "auto",   label: "Auto" },
                            { value: "low",    label: "Low" },
                            { value: "medium", label: "Medium" },
                            { value: "high",   label: "High" }
                        ]
                        onSelected: (v) => ClimateController.fanMode = v
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.s4
                rowSpacing: Theme.s4
                StatTile {
                    Layout.fillWidth: true
                    revealIndex: 3
                    iconName: "thermo"
                    tone: "accent"
                    label: "Indoor"
                    value: Theme.temp(ClimateController.currentTemp)
                    decimals: 1
                    unit: Theme.tempUnit
                    caption: Math.abs(page.delta) < 0.5 ? "At target" : (page.delta > 0 ? "Below target" : "Above target")
                }
                StatTile {
                    Layout.fillWidth: true
                    revealIndex: 4
                    iconName: "droplet"
                    tone: "cool"
                    label: "Humidity"
                    value: ClimateController.humidity
                    unit: "%"
                    caption: ClimateController.humidity < 30 ? "Dry" : ClimateController.humidity > 60 ? "Humid" : "Comfortable"
                    captionTone: ClimateController.humidity < 30 || ClimateController.humidity > 60 ? "warning" : "success"
                }
            }
        }
    }
}
