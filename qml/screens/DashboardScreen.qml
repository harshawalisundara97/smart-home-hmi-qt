import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    GridLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        columns: 2
        rowSpacing: Theme.gapMd
        columnSpacing: Theme.gapMd

        // ---- Climate ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Indoor Climate"
            title: "Thermal"
            brackets: true

            RowLayout {
                anchors.fill: parent
                spacing: Theme.gapMd

                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "Current"
                    value: ClimateController.currentTemp.toFixed(1)
                    unit: "°F"
                    tone: "accent"
                }
                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "Target"
                    value: ClimateController.targetTemp.toFixed(0)
                    unit: "°F"
                    tone: "ok"
                }
                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "Humidity"
                    value: ClimateController.humidity.toFixed(0)
                    unit: "%"
                    tone: "mute"
                    sub: ClimateController.mode.toUpperCase() + " · " + ClimateController.fanMode.toUpperCase()
                }
            }
        }

        // ---- Lighting ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Lighting"
            title: "Zones"

            RowLayout {
                anchors.fill: parent
                spacing: Theme.gapMd

                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "Active Lights"
                    value: LightingController.activeCount.toString()
                    unit: "on"
                    tone: LightingController.activeCount > 0 ? "accent" : "mute"
                    sub: LightingController.activeCount === 0 ? "All off" : "Rooms lit"
                }

                Item { Layout.fillWidth: true }

                ColumnLayout {
                    spacing: Theme.gapSm
                    TouchButton {
                        text: "All On"
                        active: LightingController.activeCount > 0
                        onClicked: LightingController.allOn()
                    }
                    TouchButton {
                        text: "All Off"
                        onClicked: LightingController.allOff()
                    }
                }
            }
        }

        // ---- Security ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Security"
            title: "System Status"

            RowLayout {
                anchors.fill: parent
                spacing: Theme.gapMd

                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "State"
                    value: SecurityController.armed ? "ARMED" : "DISARMED"
                    tone: SecurityController.armed ? "warn" : "ok"
                    sub: SecurityController.armMode
                }
                KPI {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    label: "Events"
                    value: SecurityController.eventLog.length.toString()
                    unit: "logged"
                    tone: "mute"
                }
            }
        }

        // ---- Energy ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Energy"
            title: "Live Power"

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.gapMd

                RowLayout {
                    spacing: Theme.gapMd

                    KPI {
                        Layout.fillWidth: true
                        label: "Grid Draw"
                        value: EnergyMonitor.currentDraw.toFixed(1)
                        unit: "kW"
                        tone: "accent"
                    }
                    KPI {
                        Layout.fillWidth: true
                        label: "Solar"
                        value: EnergyMonitor.solarProduction.toFixed(1)
                        unit: "kW"
                        tone: "ok"
                    }
                    KPI {
                        Layout.fillWidth: true
                        label: "Battery"
                        value: EnergyMonitor.batteryPct.toFixed(0)
                        unit: "%"
                        tone: EnergyMonitor.batteryPct > 50 ? "ok" : "warn"
                    }
                }

                Sparkline {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    points: {
                        const h = EnergyMonitor.history
                        return h.map(e => e.draw || 0)
                    }
                    lineColor: Theme.accent
                }
            }
        }
    }
}
