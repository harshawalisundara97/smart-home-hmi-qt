pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Every connected device reported by the controllers, grouped by category.
// Controllable devices toggle in place; sensors and meters are read-only.
ScreenPage {
    id: page
    title: "Devices"
    subtitle: (HomeStatus.roomCount + 2 + HomeStatus.sensorCount + 2 + EnergyMonitor.consumers.length) + " devices · "
              + LightingController.activeCount + " lights on"

    property string category: "all"
    function openOverlay(name) { if (name.indexOf("light:") === 0) lightDialog.openFor(name.slice(6)) }

    readonly property var categories: [
        { v: "all", l: "All" }, { v: "lights", l: "Lights" }, { v: "climate", l: "Climate" },
        { v: "security", l: "Security" }, { v: "energy", l: "Energy" }
    ]
    function show(c) { return category === "all" || category === c }

    Flow {
        Layout.fillWidth: true
        spacing: Theme.s2
        Repeater {
            model: page.categories
            Chip {
                required property var modelData
                checkable: true
                checked: page.category === modelData.v
                text: modelData.l
                onClicked: page.category = modelData.v
            }
        }
    }

    // ---- Lights ----
    ColumnLayout {
        visible: page.show("lights")
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Lights"; detail: LightingController.activeCount + " on"; actionText: "Lighting"; onActionClicked: UiBus.navigate("lighting") }
        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(2, page.columns + 1)
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            Repeater {
                model: HomeStatus.roomIds
                DeviceTile {
                    required property string modelData
                    required property int index
                    readonly property var room: HomeStatus.room(modelData)
                    Layout.fillWidth: true
                    revealIndex: index
                    iconName: "bulb"
                    tone: "light"
                    title: HomeStatus.roomName(modelData)
                    stateText: room.on ? room.brightness + "%" : "Off"
                    on: room.on === true
                    toggleable: true
                    level: room.on ? room.brightness / 100 : 0
                    onToggled: (v) => LightingController.setOn(modelData, v)
                    onOpened: lightDialog.openFor(modelData)
                }
            }
        }
    }

    // ---- Climate ----
    ColumnLayout {
        visible: page.show("climate")
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Climate"; actionText: "Thermostat"; onActionClicked: UiBus.navigate("climate") }
        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(2, page.columns + 1)
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            DeviceTile {
                Layout.fillWidth: true
                iconName: HomeStatus.modeIcon(ClimateController.mode)
                tone: HomeStatus.modeTone(ClimateController.mode) === "mute" ? "accent" : HomeStatus.modeTone(ClimateController.mode)
                title: "Thermostat"
                subtitle: "Whole home"
                stateText: ClimateController.mode === "off" ? "Off" : HomeStatus.modeLabel(ClimateController.mode) + " · " + Theme.tempText(ClimateController.targetTemp)
                on: ClimateController.mode !== "off"
                onOpened: UiBus.navigate("climate")
            }
            DeviceTile {
                Layout.fillWidth: true
                iconName: "fan"
                tone: "accent"
                title: "Air handler"
                subtitle: "Fan"
                stateText: "Speed: " + ClimateController.fanMode.charAt(0).toUpperCase() + ClimateController.fanMode.slice(1)
                onOpened: UiBus.navigate("climate")
            }
            DeviceTile {
                Layout.fillWidth: true
                readOnly: true
                iconName: "droplet"
                tone: "cool"
                title: "Humidity sensor"
                subtitle: "Indoor"
                stateText: ClimateController.humidity.toFixed(0) + "%"
            }
        }
    }

    // ---- Security ----
    ColumnLayout {
        visible: page.show("security")
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Security"; detail: HomeStatus.openCount + " open"; actionText: "Security"; onActionClicked: UiBus.navigate("security") }
        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(2, page.columns + 1)
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            DeviceTile {
                Layout.fillWidth: true
                iconName: SecurityController.armed ? "shieldCheck" : "shieldOff"
                tone: "success"
                title: "Alarm system"
                subtitle: "PIN protected"
                stateText: SecurityController.armed ? "Armed · Stay" : "Disarmed"
                on: SecurityController.armed
                onOpened: UiBus.navigate("security")
            }
            Repeater {
                model: SecurityController.sensors
                DeviceTile {
                    required property string name
                    required property string zone
                    required property string type
                    required property bool open
                    Layout.fillWidth: true
                    readOnly: true
                    iconName: type === "door" ? "door" : "window"
                    tone: "warning"
                    title: name
                    subtitle: zone
                    stateText: open ? "Open" : "Closed"
                    alertText: open ? "Open" : ""
                }
            }
        }
    }

    // ---- Energy ----
    ColumnLayout {
        visible: page.show("energy")
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Energy"; actionText: "Energy"; onActionClicked: UiBus.navigate("energy") }
        GridLayout {
            Layout.fillWidth: true
            columns: Math.max(2, page.columns + 1)
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            DeviceTile {
                Layout.fillWidth: true
                readOnly: true
                iconName: "solar"
                tone: "light"
                title: "Solar inverter"
                stateText: EnergyMonitor.solarProduction.toFixed(1) + " kW"
                on: EnergyMonitor.solarProduction > 0.1
            }
            DeviceTile {
                Layout.fillWidth: true
                readOnly: true
                iconName: "battery"
                tone: "success"
                title: "Home battery"
                stateText: EnergyMonitor.batteryPct.toFixed(0) + "%"
                level: EnergyMonitor.batteryPct / 100
                on: true
            }
            Repeater {
                model: EnergyMonitor.consumers
                DeviceTile {
                    required property var modelData
                    Layout.fillWidth: true
                    readOnly: true
                    iconName: "plug"
                    tone: "accent"
                    title: modelData.name
                    subtitle: modelData.sub
                    stateText: (modelData.value || 0) > 0 ? modelData.value.toFixed(2) + " kW" : "Idle"
                    on: (modelData.value || 0) > 0
                }
            }
        }
    }

    LightDialog { id: lightDialog }
}
