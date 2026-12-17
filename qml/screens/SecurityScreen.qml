pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Alarm state + PIN-protected arm/disarm, sensor overview with filters and
// the activity timeline.
ScreenPage {
    id: page
    title: "Security"
    subtitle: (SecurityController.armed ? "System armed in Stay mode" : "System disarmed")
              + " · " + HomeStatus.sensorCount + " sensors"

    property string filter: "all"

    function openOverlay(name) { if (name === "pin") openPin() }
    function openPin() { pin.reset(); pinDialog.open() }

    Connections {
        target: SecurityController
        function onPinFailed() { pin.fail(); UiBus.toast("Incorrect PIN", "danger", "alert") }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 1 ? 1 : 2
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4

        // Hero status
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            revealIndex: 0
            active: true
            tone: SecurityController.armed ? "success" : "warning"
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s4
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.s4
                    Rectangle {
                        implicitWidth: 64; implicitHeight: 64; radius: 20
                        color: Theme.tone(SecurityController.armed ? "success" : "warning")
                        Behavior on color { ColorAnimation { duration: Theme.durSlow } }
                        Icon {
                            anchors.centerIn: parent
                            name: SecurityController.armed ? "shieldCheck" : "shieldOff"
                            size: 32
                            strokeWidth: 2
                            color: Theme.dark ? "#0b1a10" : "#ffffff"
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        AppText { text: SecurityController.armed ? "Armed" : "Disarmed"; font.pixelSize: 30; font.weight: Font.DemiBold; Layout.fillWidth: true }
                        AppText {
                            text: SecurityController.armed ? "Stay mode · perimeter sensors active" : "Sensors are monitored but won't trigger the alarm"
                            variant: "caption"
                            muted: true
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }
                AppButton {
                    Layout.fillWidth: true
                    variant: SecurityController.armed ? "danger" : "primary"
                    iconName: SecurityController.armed ? "unlock" : "lock"
                    text: SecurityController.armed ? "Disarm system" : "Arm system (Stay)"
                    onClicked: page.openPin()
                }
            }
        }

        // Sensor summary
        GridLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            columns: 2
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            StatTile {
                Layout.fillWidth: true
                revealIndex: 1
                iconName: "door"
                tone: "accent"
                label: "Doors"
                value: HomeStatus.doorCount
                caption: HomeStatus.openSensors.filter(s => s.type === "door").length + " open"
            }
            StatTile {
                Layout.fillWidth: true
                revealIndex: 2
                iconName: "window"
                tone: "accent"
                label: "Windows"
                value: HomeStatus.windowCount
                caption: HomeStatus.openSensors.filter(s => s.type === "window").length + " open"
                captionTone: HomeStatus.openSensors.some(s => s.type === "window") ? "warning" : "mute"
            }
            StatTile {
                Layout.fillWidth: true
                Layout.columnSpan: 2
                revealIndex: 3
                iconName: HomeStatus.openCount > 0 ? "alert" : "check"
                tone: HomeStatus.openCount > 0 ? "warning" : "success"
                label: "Perimeter"
                valueText: HomeStatus.openCount > 0 ? HomeStatus.openCount + " open" : "Secure"
                caption: HomeStatus.openCount > 0 ? HomeStatus.openSensors.map(s => s.name).join(", ") : "Every door and window is closed"
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: page.columns === 3 ? 3 : 1
        columnSpacing: Theme.s4
        rowSpacing: Theme.s4

        // Sensors
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.columnSpan: page.columns === 3 ? 2 : 1
            revealIndex: 4
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s4
                RowLayout {
                    Layout.fillWidth: true
                    AppText { text: "Sensors"; variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.s2
                    Repeater {
                        model: [
                            { v: "all", l: "All" }, { v: "open", l: "Open" },
                            { v: "door", l: "Doors" }, { v: "window", l: "Windows" }
                        ]
                        Chip {
                            required property var modelData
                            checkable: true
                            checked: page.filter === modelData.v
                            text: modelData.l + (modelData.v === "open" ? " (" + HomeStatus.openCount + ")" : "")
                            onClicked: page.filter = modelData.v
                        }
                    }
                }
                GridLayout {
                    id: sensorGrid
                    Layout.fillWidth: true
                    columns: page.columns === 1 ? 1 : 2
                    columnSpacing: Theme.s3
                    rowSpacing: Theme.s2
                    Repeater {
                        model: SecurityController.sensors
                        delegate: Rectangle {
                            id: sensor
                            required property string name
                            required property string zone
                            required property string type
                            required property bool open
                            readonly property bool shown: page.filter === "all" || (page.filter === "open" ? open : type === page.filter)
                            visible: shown
                            Layout.fillWidth: true
                            implicitHeight: 56
                            radius: Theme.radiusMd
                            color: open ? Theme.warningSoft : Theme.surfaceAlt
                            Accessible.role: Accessible.StaticText
                            Accessible.name: name + (open ? " open" : " closed")
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.s3
                                anchors.rightMargin: Theme.s3
                                spacing: Theme.s3
                                Icon { name: sensor.type === "door" ? "door" : "window"; color: sensor.open ? Theme.warning : Theme.textSecondary }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    AppText { text: sensor.name; font.weight: Font.Medium; Layout.fillWidth: true }
                                    AppText { text: sensor.zone + " · " + (sensor.type === "door" ? "Door contact" : "Window contact"); variant: "caption"; subtle: true; Layout.fillWidth: true }
                                }
                                Chip { text: sensor.open ? "Open" : "Closed"; tone: sensor.open ? "warning" : "success"; dot: true }
                            }
                        }
                    }
                }
                EmptyState {
                    visible: page.filter === "open" && HomeStatus.openCount === 0
                    Layout.fillWidth: true
                    Layout.topMargin: Theme.s3
                    iconName: "check"
                    title: "Nothing open"
                    message: "All doors and windows are closed."
                }
            }
        }

        // Activity
        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            revealIndex: 5
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: Theme.s4
                AppText { text: "Activity"; variant: "h3"; font.weight: Font.DemiBold }
                ActivityList { Layout.fillWidth: true; events: HomeStatus.recentEvents }
            }
        }
    }

    AppDialog {
        id: pinDialog
        preferredWidth: 380
        title: SecurityController.armed ? "Disarm system" : "Arm system"
        subtitle: SecurityController.armed ? "Enter your PIN to disarm" : "Enter your PIN to arm in Stay mode"
        onOpened: pin.forceActiveFocus()
        PinPad {
            id: pin
            Layout.fillWidth: true
            onSubmitted: (code) => {
                const wasArmed = SecurityController.armed
                if (SecurityController.tryToggleArm(code)) {
                    pinDialog.close()
                    UiBus.toast(wasArmed ? "System disarmed" : "System armed · Stay",
                                wasArmed ? "warning" : "success",
                                wasArmed ? "shieldOff" : "shieldCheck")
                }
                // On failure SecurityController emits pinFailed → handled above.
            }
        }
    }
}
