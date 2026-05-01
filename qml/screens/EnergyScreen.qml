import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: Theme.gapMd

        // ---- Top: KPI row ----
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapMd

            KPI {
                Layout.fillWidth: true
                label: "Grid Draw"
                value: EnergyMonitor.currentDraw.toFixed(2)
                unit: "kW"
                tone: EnergyMonitor.currentDraw > EnergyMonitor.solarProduction ? "warn" : "accent"
                sub: EnergyMonitor.currentDraw > EnergyMonitor.solarProduction ? "Drawing from grid" : "Solar surplus"
            }
            KPI {
                Layout.fillWidth: true
                label: "Solar Production"
                value: EnergyMonitor.solarProduction.toFixed(2)
                unit: "kW"
                tone: "ok"
                sub: "Panels active"
            }
            KPI {
                Layout.fillWidth: true
                label: "Battery"
                value: EnergyMonitor.batteryPct.toFixed(0)
                unit: "%"
                tone: EnergyMonitor.batteryPct > 70 ? "ok"
                    : EnergyMonitor.batteryPct > 30 ? "warn"
                    : "danger"
                sub: EnergyMonitor.batteryPct > 50 ? "Charged" : "Discharging"
            }
            KPI {
                Layout.fillWidth: true
                label: "Net"
                value: Math.abs(EnergyMonitor.solarProduction - EnergyMonitor.currentDraw).toFixed(2)
                unit: "kW"
                tone: EnergyMonitor.solarProduction >= EnergyMonitor.currentDraw ? "ok" : "warn"
                sub: EnergyMonitor.solarProduction >= EnergyMonitor.currentDraw ? "Exporting" : "Importing"
            }
        }

        // ---- Middle: history chart ----
        Panel {
            Layout.fillWidth: true
            Layout.preferredHeight: 180
            eyebrow: "History"
            title: "Power Over Time"
            brackets: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.gapSm

                // Range selector
                RowLayout {
                    Item { Layout.fillWidth: true }
                    Segmented {
                        currentValue: EnergyMonitor.range
                        options: [
                            { value: "hour", label: "Hour" },
                            { value: "day",  label: "Day"  },
                            { value: "week", label: "Week" }
                        ]
                        onSelected: (v) => EnergyMonitor.range = v
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // Solar trace
                    Sparkline {
                        anchors.fill: parent
                        points: EnergyMonitor.history.map(e => e.solar || 0)
                        lineColor: Theme.ok
                    }
                    // Draw trace
                    Sparkline {
                        anchors.fill: parent
                        points: EnergyMonitor.history.map(e => e.draw || 0)
                        lineColor: Theme.accent
                    }
                }

                // Legend
                RowLayout {
                    spacing: Theme.gapMd
                    RowLayout { spacing: 6
                        Rectangle { width: 20; height: 2; color: Theme.accent }
                        Text { text: "Grid Draw"; color: Theme.textMute; font.family: Theme.fontMono; font.pixelSize: 10 }
                    }
                    RowLayout { spacing: 6
                        Rectangle { width: 20; height: 2; color: Theme.ok }
                        Text { text: "Solar"; color: Theme.textMute; font.family: Theme.fontMono; font.pixelSize: 10 }
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: EnergyMonitor.history.length + " samples"
                        color: Theme.textDim
                        font.family: Theme.fontMono; font.pixelSize: 10
                    }
                }
            }
        }

        // ---- Bottom: consumers ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Breakdown"
            title: "Top Consumers"

            ListView {
                anchors.fill: parent
                model: EnergyMonitor.consumers
                clip: true
                spacing: 6
                orientation: ListView.Vertical

                delegate: Item {
                    required property var modelData
                    width: ListView.view.width
                    height: 40

                    property real pct: (modelData.watts || 0) / 5000

                    RowLayout {
                        anchors.fill: parent
                        spacing: Theme.gapMd

                        IconGlyph {
                            name: "plug"
                            color: Theme.textMute
                            font.pixelSize: 16
                        }
                        Text {
                            Layout.preferredWidth: 140
                            text: modelData.name || ""
                            color: Theme.textBase
                            font.family: Theme.fontBody; font.pixelSize: 13
                            elide: Text.ElideRight
                        }

                        // Bar
                        Item {
                            Layout.fillWidth: true
                            height: 8

                            Rectangle {
                                anchors.fill: parent
                                radius: 4
                                color: Theme.bgInset
                                border.color: Theme.stroke; border.width: 1
                            }
                            Rectangle {
                                height: parent.height
                                width: parent.width * Math.min(pct, 1)
                                radius: 4
                                color: pct > 0.7 ? Theme.warn : Theme.accent
                            }
                        }

                        Text {
                            Layout.preferredWidth: 60
                            text: (modelData.watts || 0) + " W"
                            color: Theme.textBase
                            font.family: Theme.fontMono; font.pixelSize: 12
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }
        }
    }
}
