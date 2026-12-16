pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Home hub: status at a glance, quick scenes, and the controls used most.
ScreenPage {
    id: page
    eyebrow: Qt.formatDate(new Date(), "dddd, d MMMM")
    title: HomeStatus.greeting(new Date())
    subtitle: {
        const parts = []
        parts.push(LightingController.activeCount === 0 ? "All lights off"
                   : LightingController.activeCount + " of " + HomeStatus.roomCount + " light zones on")
        parts.push(SecurityController.armed ? "security armed" : "security disarmed")
        if (HomeStatus.openCount > 0) parts.push(HomeStatus.openCount + (HomeStatus.openCount === 1 ? " window or door open" : " windows or doors open"))
        return parts.join(" · ")
    }

    function openOverlay(name) {
        if (name.indexOf("light:") === 0) lightDialog.openFor(name.slice(6))
    }

    // ---- Alert banner (only when something needs attention) ----
    Card {
        visible: HomeStatus.openCount > 0
        Layout.fillWidth: true
        active: true
        tone: "warning"
        interactive: true
        padding: Theme.s4
        accessibleName: "Open sensors alert"
        onClicked: UiBus.navigate("security")
        RowLayout {
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            spacing: Theme.s3
            Icon { name: "alert"; color: Theme.warning }
            AppText {
                Layout.fillWidth: true
                text: HomeStatus.openSensors.map(s => s.name).join(", ") + (HomeStatus.openCount === 1 ? " is open" : " are open")
                font.weight: Font.DemiBold
            }
            AppText { visible: !page.compact; text: "View security"; variant: "caption"; color: Theme.warning }
            Icon { name: "chevronRight"; size: Theme.iconSm; color: Theme.warning }
        }
    }

    // ---- Overview tiles ----
    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 1 ? 2 : 4
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4
        StatTile {
            Layout.fillWidth: true
            revealIndex: 0
            interactive: true
            onClicked: UiBus.navigate("climate")
            iconName: "thermo"
            tone: HomeStatus.modeTone(ClimateController.mode) === "mute" ? "accent" : HomeStatus.modeTone(ClimateController.mode)
            label: "Indoor"
            value: Theme.temp(ClimateController.currentTemp)
            decimals: 1
            unit: Theme.tempUnit
            caption: HomeStatus.climateSummary
        }
        StatTile {
            Layout.fillWidth: true
            revealIndex: 1
            interactive: true
            onClicked: UiBus.navigate("lighting")
            iconName: "bulb"
            tone: "light"
            label: "Lights"
            value: LightingController.activeCount
            unit: "of " + HomeStatus.roomCount + " on"
            caption: LightingController.activeCount === 0 ? "Everything is off" : "Tap to adjust zones"
        }
        StatTile {
            Layout.fillWidth: true
            revealIndex: 2
            interactive: true
            onClicked: UiBus.navigate("security")
            iconName: SecurityController.armed ? "shieldCheck" : "shieldOff"
            tone: SecurityController.armed ? "success" : "warning"
            label: "Security"
            valueText: SecurityController.armed ? "Armed" : "Off"
            caption: HomeStatus.openCount > 0 ? HomeStatus.openCount + " open sensor" + (HomeStatus.openCount > 1 ? "s" : "") : "All " + HomeStatus.sensorCount + " sensors closed"
            captionTone: HomeStatus.openCount > 0 ? "warning" : "mute"
        }
        StatTile {
            Layout.fillWidth: true
            revealIndex: 3
            interactive: true
            onClicked: UiBus.navigate("energy")
            iconName: "bolt"
            tone: "accent"
            label: "Power use"
            value: EnergyMonitor.currentDraw
            decimals: 1
            unit: "kW"
            caption: HomeStatus.netPower >= 0 ? "Solar covering demand" : "Importing " + (-HomeStatus.netPower).toFixed(1) + " kW"
            captionTone: HomeStatus.netPower >= 0 ? "success" : "mute"
        }
    }

    // ---- Quick scenes ----
    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Scenes"; actionText: "All scenes"; onActionClicked: UiBus.navigate("scenes") }
        Flickable {
            Layout.fillWidth: true
            implicitHeight: 52
            contentWidth: sceneRow.implicitWidth
            clip: true
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            Row {
                id: sceneRow
                spacing: Theme.s2
                Repeater {
                    model: SceneManager.scenes
                    delegate: Rectangle {
                        id: sc
                        required property var modelData
                        readonly property bool active: SceneManager.currentScene === modelData.name
                        height: 48
                        width: scRow.implicitWidth + 32
                        radius: 24
                        color: active ? Theme.accent : (scArea.containsMouse ? Theme.surfaceAlt : Theme.surface)
                        border.width: active ? 0 : 1
                        border.color: Theme.border
                        scale: scArea.pressed ? 0.96 : 1
                        Behavior on color { ColorAnimation { duration: Theme.durBase } }
                        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
                        Accessible.role: Accessible.Button
                        Accessible.name: "Activate " + modelData.name
                        Row {
                            id: scRow
                            anchors.centerIn: parent
                            spacing: 8
                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: sc.modelData.icon === "bulb" ? "bulb" : sc.modelData.icon
                                size: 18
                                color: sc.active ? Theme.textOnAccent : Theme.textSecondary
                            }
                            AppText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: sc.modelData.name
                                font.weight: Font.DemiBold
                                color: sc.active ? Theme.textOnAccent : Theme.text
                            }
                        }
                        MouseArea {
                            id: scArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: HomeStatus.activateScene(sc.modelData)
                        }
                    }
                }
            }
        }
    }

    // ---- Main control grid ----
    GridLayout {
        Layout.fillWidth: true
        columns: page.columns
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4

        // Climate quick control
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 4
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s4
                RowLayout {
                    Layout.fillWidth: true
                    AppText { text: "Climate"; variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                    Chip { text: HomeStatus.modeLabel(ClimateController.mode); tone: HomeStatus.modeTone(ClimateController.mode); iconName: HomeStatus.modeIcon(ClimateController.mode) }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.s3
                    IconButton {
                        iconName: "minus"; tooltip: "Lower target"
                        enabled: ClimateController.targetTemp > 50
                        onClicked: ClimateController.targetTemp = Math.round(ClimateController.targetTemp) - 1
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        AppText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Theme.tempText(ClimateController.targetTemp)
                            font.pixelSize: 44; font.weight: Font.Light; font.letterSpacing: -1.5
                            elide: Text.ElideNone
                        }
                        AppText { Layout.alignment: Qt.AlignHCenter; text: "Target · now " + Theme.tempText(ClimateController.currentTemp, 1); variant: "caption"; muted: true }
                    }
                    IconButton {
                        iconName: "plus"; tooltip: "Raise target"
                        enabled: ClimateController.targetTemp < 90
                        onClicked: ClimateController.targetTemp = Math.round(ClimateController.targetTemp) + 1
                    }
                }
                Segmented {
                    Layout.fillWidth: true
                    fill: true
                    currentValue: ClimateController.mode
                    tone: HomeStatus.modeTone(ClimateController.mode)
                    options: [
                        { value: "cool", label: "Cool", icon: "snow" },
                        { value: "heat", label: "Heat", icon: "flame" },
                        { value: "fan",  label: "Fan",  icon: "fan" },
                        { value: "off",  label: "Off",  icon: "power" }
                    ]
                    onSelected: (v) => ClimateController.mode = v
                }
                RowLayout {
                    Layout.fillWidth: true
                    Icon { name: "droplet"; size: Theme.iconSm; color: Theme.cool }
                    AppText { text: "Humidity " + ClimateController.humidity.toFixed(0) + "%"; variant: "caption"; muted: true; Layout.fillWidth: true }
                    Icon { name: "fan"; size: Theme.iconSm; color: Theme.textSecondary }
                    AppText { text: "Fan " + ClimateController.fanMode; variant: "caption"; muted: true }
                }
            }
        }

        // Lights quick control
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 5
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s2
                RowLayout {
                    Layout.fillWidth: true
                    Layout.bottomMargin: Theme.s2
                    AppText { text: "Lights"; variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                    AppButton {
                        compact: true
                        variant: "ghost"
                        text: LightingController.activeCount > 0 ? "All off" : "All on"
                        iconName: "power"
                        onClicked: {
                            if (LightingController.activeCount > 0) LightingController.allOff()
                            else LightingController.allOn()
                            UiBus.toast(LightingController.activeCount > 0 ? LightingController.activeCount + " zones on" : "All lights off", "light", "bulb")
                        }
                    }
                }
                Repeater {
                    model: HomeStatus.roomIds.slice(0, 5)
                    delegate: RowLayout {
                        id: lr
                        required property string modelData
                        readonly property var room: HomeStatus.room(modelData)
                        Layout.fillWidth: true
                        spacing: Theme.s3
                        Rectangle {
                            implicitWidth: 34; implicitHeight: 34; radius: 10
                            color: lr.room.on ? Theme.lightSoft : Theme.surfaceHi
                            Behavior on color { ColorAnimation { duration: Theme.durBase } }
                            Icon { anchors.centerIn: parent; name: "bulb"; size: 18; color: lr.room.on ? Theme.light : Theme.textTertiary }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            AppText { text: HomeStatus.roomName(lr.modelData); font.weight: Font.Medium; Layout.fillWidth: true }
                            AppText { text: lr.room.on ? lr.room.brightness + "% · " + HomeStatus.warmth(lr.room.colorTemp) : "Off"; variant: "caption"; subtle: !lr.room.on; color: lr.room.on ? Theme.light : Theme.textTertiary }
                        }
                        Toggle {
                            checked: lr.room.on === true
                            tone: "light"
                            accessibleName: HomeStatus.roomName(lr.modelData)
                            onToggled: (v) => LightingController.setOn(lr.modelData, v)
                        }
                        MouseArea {
                            Layout.preferredWidth: 28
                            Layout.fillHeight: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: lightDialog.openFor(lr.modelData)
                            Icon { anchors.centerIn: parent; name: "chevronRight"; size: Theme.iconSm; color: Theme.textTertiary }
                        }
                    }
                }
            }
        }

        // Energy snapshot
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.columnSpan: page.columns === 2 ? 2 : 1
            revealIndex: 6
            interactive: true
            accessibleName: "Energy details"
            onClicked: UiBus.navigate("energy")
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s3
                RowLayout {
                    Layout.fillWidth: true
                    AppText { text: "Energy"; variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                    Icon { name: "chevronRight"; size: Theme.iconSm; color: Theme.textTertiary }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.s5
                    Repeater {
                        model: [
                            { label: "Grid", value: EnergyMonitor.currentDraw.toFixed(1) + " kW", tone: "accent" },
                            { label: "Solar", value: EnergyMonitor.solarProduction.toFixed(1) + " kW", tone: "light" },
                            { label: "Battery", value: EnergyMonitor.batteryPct.toFixed(0) + "%", tone: "success" }
                        ]
                        ColumnLayout {
                            id: metric
                            required property var modelData
                            spacing: 2
                            RowLayout {
                                spacing: 6
                                Rectangle { implicitWidth: 6; implicitHeight: 6; radius: 3; color: Theme.tone(metric.modelData.tone) }
                                AppText { text: metric.modelData.label; variant: "caption"; muted: true }
                            }
                            AppText { text: metric.modelData.value; variant: "h3"; font.weight: Font.DemiBold }
                        }
                    }
                    Item { Layout.fillWidth: true }
                }
                Sparkline {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 64
                    points: EnergyMonitor.history
                    lineColor: Theme.accent
                }
                AppText {
                    text: HomeStatus.dayTotalKWh >= 0 ? "Today's profile · " + HomeStatus.dayTotalKWh.toFixed(1) + " kWh" : "Usage history (" + EnergyMonitor.range + ")"
                    variant: "caption"
                    subtle: true
                }
            }
        }
    }

    // ---- Activity + automations ----
    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 1 ? 1 : 2
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 7
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s3
                SectionHeader { Layout.fillWidth: true; title: "Recent activity"; actionText: "View all"; onActionClicked: UiBus.openNotifications() }
                ActivityList { Layout.fillWidth: true; events: HomeStatus.recentEvents; limit: 4 }
            }
        }
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 8
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s3
                SectionHeader {
                    Layout.fillWidth: true
                    title: "Automations"
                    detail: SceneManager.automations.filter(a => a.enabled).length + " of " + SceneManager.automations.length + " active"
                    actionText: "Manage"
                    onActionClicked: UiBus.navigate("scenes")
                }
                Repeater {
                    model: SceneManager.automations.filter(a => a.enabled).slice(0, 4)
                    delegate: RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: Theme.s3
                        Rectangle {
                            implicitWidth: 32; implicitHeight: 32; radius: 16
                            color: Theme.accentSoft
                            Icon { anchors.centerIn: parent; name: "sparkles"; size: Theme.iconSm; color: Theme.accent }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            AppText { text: modelData.trig; font.weight: Font.Medium; Layout.fillWidth: true }
                            AppText { text: modelData.then; variant: "caption"; muted: true; Layout.fillWidth: true }
                        }
                    }
                }
            }
        }
    }

    LightDialog { id: lightDialog }
}
