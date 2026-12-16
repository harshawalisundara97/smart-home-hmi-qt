pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Live power flow, usage history and the largest loads.
ScreenPage {
    id: page
    title: "Energy"
    subtitle: HomeStatus.netPower >= 0
              ? "Solar is covering your home — exporting " + HomeStatus.netPower.toFixed(1) + " kW"
              : "Importing " + (-HomeStatus.netPower).toFixed(1) + " kW from the grid"

    readonly property var historyLabels: {
        const n = EnergyMonitor.history.length
        const out = []
        if (EnergyMonitor.range === "day") for (let i = 0; i < n; ++i) out.push((i < 10 ? "0" : "") + i + ":00")
        else if (EnergyMonitor.range === "week") { const d = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]; for (let i = 0; i < n; ++i) out.push(d[i % 7]) }
        else for (let i = 0; i < n; ++i) out.push(String(i + 1))
        return out
    }
    readonly property real historyTotal: EnergyMonitor.history.reduce((a, b) => a + b, 0)
    readonly property int peakIndex: {
        const h = EnergyMonitor.history
        let idx = -1, max = -Infinity
        for (let i = 0; i < h.length; ++i) if (h[i] > max) { max = h[i]; idx = i }
        return idx
    }

    // ---- Live tiles ----
    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 1 ? 2 : 4
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4
        StatTile {
            Layout.fillWidth: true
            revealIndex: 0
            iconName: "plug"; tone: "accent"
            label: "Home demand"
            value: EnergyMonitor.currentDraw; decimals: 2; unit: "kW"
            caption: "Live · updates every 2 s"
        }
        StatTile {
            Layout.fillWidth: true
            revealIndex: 1
            iconName: "solar"; tone: "light"
            label: "Solar"
            value: EnergyMonitor.solarProduction; decimals: 2; unit: "kW"
            caption: EnergyMonitor.solarProduction > 0.1 ? "Producing" : "Not producing"
        }
        StatTile {
            Layout.fillWidth: true
            revealIndex: 2
            iconName: HomeStatus.netPower >= 0 ? "arrowUp" : "arrowDown"
            tone: HomeStatus.netPower >= 0 ? "success" : "warning"
            label: HomeStatus.netPower >= 0 ? "Exporting" : "Importing"
            value: Math.abs(HomeStatus.netPower); decimals: 2; unit: "kW"
            caption: HomeStatus.netPower >= 0 ? "Surplus to grid" : "From grid"
            captionTone: HomeStatus.netPower >= 0 ? "success" : "mute"
        }
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 3
            padding: Theme.s4
            RowLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s3
                ProgressRing {
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 64
                    thickness: 7
                    progress: EnergyMonitor.batteryPct / 100
                    color: EnergyMonitor.batteryPct > 30 ? Theme.success : Theme.warning
                    Icon { anchors.centerIn: parent; name: "battery"; size: 20; color: Theme.textSecondary }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    AppText { text: "Battery"; variant: "caption"; muted: true }
                    AppText { text: EnergyMonitor.batteryPct.toFixed(0) + "%"; font.pixelSize: 28; font.weight: Font.DemiBold }
                }
            }
        }
    }

    // ---- History ----
    Card {
        Layout.fillWidth: true
        revealIndex: 4
        ColumnLayout {
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            spacing: Theme.s4
            GridLayout {
                Layout.fillWidth: true
                columns: page.compact ? 1 : 2
                rowSpacing: Theme.s3
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    AppText { text: "Consumption"; variant: "h3"; font.weight: Font.DemiBold }
                    AppText {
                        text: EnergyMonitor.range === "day"
                              ? "Hourly · " + page.historyTotal.toFixed(1) + " kWh total"
                              : (EnergyMonitor.range === "week" ? "Daily · " : "Daily · ") + page.historyTotal.toFixed(0) + " kWh total"
                        variant: "caption"; muted: true
                    }
                }
                Segmented {
                    Layout.alignment: page.compact ? Qt.AlignLeft : Qt.AlignRight
                    currentValue: EnergyMonitor.range
                    options: [
                        { value: "day",   label: "Day" },
                        { value: "week",  label: "Week" },
                        { value: "month", label: "Month" }
                    ]
                    onSelected: (v) => EnergyMonitor.range = v
                }
            }
            BarChart {
                Layout.fillWidth: true
                Layout.preferredHeight: 220
                points: EnergyMonitor.history
                labels: page.historyLabels
                unit: EnergyMonitor.range === "day" ? "kWh" : "kWh"
                highlightIndex: page.peakIndex
                barColor: Theme.accent
            }
            RowLayout {
                Layout.fillWidth: true
                Rectangle { implicitWidth: 10; implicitHeight: 10; radius: 3; color: Theme.accent }
                AppText {
                    text: page.peakIndex >= 0 ? "Peak " + page.historyLabels[page.peakIndex] + " · " + EnergyMonitor.history[page.peakIndex].toFixed(1) + " kWh" : ""
                    variant: "caption"; muted: true
                    Layout.fillWidth: true
                }
            }
        }
    }

    // ---- Top consumers ----
    Card {
        Layout.fillWidth: true
        revealIndex: 5
        ColumnLayout {
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            spacing: Theme.s4
            AppText { text: "Top consumers"; variant: "h3"; font.weight: Font.DemiBold }
            Repeater {
                model: EnergyMonitor.consumers
                delegate: RowLayout {
                    id: c
                    required property var modelData
                    readonly property bool idle: (modelData.value || 0) <= 0
                    Layout.fillWidth: true
                    spacing: Theme.s3
                    Rectangle {
                        implicitWidth: 36; implicitHeight: 36; radius: 10
                        color: c.idle ? Theme.surfaceHi : Theme.accentSoft
                        Icon {
                            anchors.centerIn: parent
                            size: 18
                            color: c.idle ? Theme.textTertiary : Theme.accent
                            name: {
                                const n = c.modelData.name.toLowerCase()
                                return n.indexOf("hvac") >= 0 ? "snow" : n.indexOf("charger") >= 0 ? "bolt"
                                     : n.indexOf("heater") >= 0 ? "flame" : n.indexOf("light") >= 0 ? "bulb"
                                     : n.indexOf("network") >= 0 ? "activity" : "plug"
                            }
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        RowLayout {
                            Layout.fillWidth: true
                            AppText { text: c.modelData.name; font.weight: Font.Medium; Layout.fillWidth: true }
                            AppText { text: (c.modelData.value || 0).toFixed(2) + " kW"; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.s3
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 6; radius: 3
                                color: Theme.surfaceHi
                                Rectangle {
                                    height: parent.height; radius: 3
                                    width: parent.width * Math.min(1, (c.modelData.pct || 0) / 100)
                                    color: (c.modelData.pct || 0) > 70 ? Theme.warning : Theme.accent
                                    Behavior on width { NumberAnimation { duration: Theme.durSlow * 2; easing.type: Theme.easeEmphasized } }
                                }
                            }
                            AppText { text: c.modelData.sub || ""; variant: "caption"; subtle: true; Layout.preferredWidth: page.compact ? 90 : 140; horizontalAlignment: Text.AlignRight }
                        }
                    }
                }
            }
        }
    }
}
