import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Item {
    id: root

    property bool showPinPad: false
    property string pinEntry: ""
    property bool pinError: false

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: Theme.gapMd

        // ---- Left: arm status + pin pad ----
        ColumnLayout {
            Layout.preferredWidth: 260
            Layout.fillHeight: true
            spacing: Theme.gapMd

            // Status card
            Panel {
                Layout.fillWidth: true
                eyebrow: "System"
                title: "Security Status"
                brackets: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.gapMd

                    // Big status indicator
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 80
                        radius: Theme.radius
                        color: SecurityController.armed ? Theme.warnBg : Theme.accentBg
                        border.color: SecurityController.armed ? Theme.warn : Theme.ok
                        border.width: 1

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Theme.gapMd
                            StatusDot {
                                tone: SecurityController.armed ? "warn" : "ok"
                                pulse: SecurityController.armed
                                dotSize: 12
                            }
                            ColumnLayout {
                                spacing: 2
                                Text {
                                    text: SecurityController.armed ? "ARMED" : "DISARMED"
                                    color: SecurityController.armed ? Theme.warn : Theme.ok
                                    font.family: Theme.fontDisplay; font.pixelSize: 20
                                    font.weight: Font.Bold; font.letterSpacing: 2
                                }
                                Text {
                                    text: SecurityController.armMode
                                    color: Theme.textMute
                                    font.family: Theme.fontMono; font.pixelSize: 11
                                }
                            }
                        }
                    }

                    TouchButton {
                        Layout.fillWidth: true
                        sizeHint: 1
                        text: SecurityController.armed ? "Disarm System" : "Arm System"
                        active: !SecurityController.armed
                        danger: SecurityController.armed
                        onClicked: {
                            root.pinEntry = ""
                            root.pinError = false
                            root.showPinPad = true
                        }
                    }
                }
            }

            // PIN pad overlay
            Panel {
                Layout.fillWidth: true
                visible: root.showPinPad
                eyebrow: "Authentication"
                title: "Enter PIN"

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.gapMd

                    // PIN display
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        color: Theme.bgInset
                        border.color: root.pinError ? Theme.danger : Theme.strokeStrong
                        border.width: 1
                        radius: Theme.radiusSm

                        Row {
                            anchors.centerIn: parent
                            spacing: 12
                            Repeater {
                                model: 4
                                Rectangle {
                                    width: 10; height: 10; radius: 5
                                    color: index < root.pinEntry.length
                                           ? (root.pinError ? Theme.danger : Theme.accent)
                                           : Theme.bgElev3
                                    border.color: root.pinError ? Theme.danger : Theme.strokeStrong
                                    border.width: 1
                                }
                            }
                        }

                        Text {
                            visible: root.pinError
                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: 12
                            text: "WRONG PIN"
                            color: Theme.danger
                            font.family: Theme.fontMono; font.pixelSize: 10
                            font.letterSpacing: 1
                        }
                    }

                    // Numpad
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 3
                        columnSpacing: 6; rowSpacing: 6

                        Repeater {
                            model: ["1","2","3","4","5","6","7","8","9","","0","⌫"]
                            delegate: TouchButton {
                                required property string modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                text: modelData
                                enabled: modelData !== ""
                                opacity: modelData === "" ? 0 : 1
                                onClicked: {
                                    root.pinError = false
                                    if (modelData === "⌫") {
                                        root.pinEntry = root.pinEntry.slice(0, -1)
                                    } else if (root.pinEntry.length < 4) {
                                        root.pinEntry += modelData
                                        if (root.pinEntry.length === 4) {
                                            if (!SecurityController.tryToggleArm(root.pinEntry)) {
                                                root.pinError = true
                                                root.pinEntry = ""
                                            } else {
                                                root.showPinPad = false
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    TouchButton {
                        Layout.fillWidth: true
                        text: "Cancel"
                        onClicked: root.showPinPad = false
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }

        // ---- Centre: sensor list ----
        Panel {
            Layout.fillWidth: true
            Layout.fillHeight: true
            eyebrow: "Sensors"
            title: "Zone Status"

            ListView {
                anchors.fill: parent
                model: SecurityController.sensors
                clip: true
                spacing: 6

                delegate: Rectangle {
                    required property string name
                    required property string zone
                    required property string type
                    required property bool open

                    width: ListView.view.width
                    height: 48
                    color: open ? Theme.warnBg : Theme.bgElev2
                    border.color: open ? Theme.warn : Theme.stroke
                    border.width: 1
                    radius: Theme.radiusSm

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12; anchors.rightMargin: 12
                        spacing: Theme.gapMd

                        IconGlyph {
                            name: type === "door" ? "door" : "window"
                            color: open ? Theme.warn : Theme.textMute
                            font.pixelSize: 18
                        }
                        ColumnLayout {
                            spacing: 2
                            Text {
                                text: name
                                color: open ? Theme.warn : Theme.textBase
                                font.family: Theme.fontDisplay; font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: zone + " · " + type.toUpperCase()
                                color: Theme.textMute
                                font.family: Theme.fontMono; font.pixelSize: 10
                                font.letterSpacing: 1
                            }
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            width: 72; height: 26; radius: Theme.radiusSm
                            color: open ? Theme.warnBg : Theme.accentBg
                            border.color: open ? Theme.warn : Theme.ok
                            border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: open ? "OPEN" : "CLOSED"
                                color: open ? Theme.warn : Theme.ok
                                font.family: Theme.fontDisplay; font.pixelSize: 11
                                font.weight: Font.Bold; font.letterSpacing: 1
                            }
                        }
                    }
                }
            }
        }

        // ---- Right: event log ----
        Panel {
            Layout.preferredWidth: 260
            Layout.fillHeight: true
            eyebrow: "Activity"
            title: "Event Log"

            ListView {
                anchors.fill: parent
                model: SecurityController.eventLog
                clip: true
                spacing: 4
                verticalLayoutDirection: ListView.BottomToTop

                delegate: Rectangle {
                    required property var modelData
                    width: ListView.view.width
                    height: eventCol.implicitHeight + 16
                    color: Theme.bgElev2
                    border.color: {
                        const t = modelData.tone || "mute"
                        return t === "warn" ? Theme.warn
                             : t === "ok"   ? Theme.ok
                             : t === "danger" ? Theme.danger
                             : Theme.stroke
                    }
                    border.width: 1
                    radius: Theme.radiusSm

                    ColumnLayout {
                        id: eventCol
                        anchors.left: parent.left; anchors.right: parent.right
                        anchors.top: parent.top; anchors.margins: 8
                        spacing: 2
                        Text {
                            Layout.fillWidth: true
                            text: modelData.event || ""
                            color: Theme.textBase
                            font.family: Theme.fontBody; font.pixelSize: 12
                            wrapMode: Text.Wrap
                        }
                        RowLayout {
                            Text {
                                text: modelData.time || ""
                                color: Theme.textDim
                                font.family: Theme.fontMono; font.pixelSize: 10
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: (modelData.sub || "").toUpperCase()
                                color: Theme.textDim
                                font.family: Theme.fontMono; font.pixelSize: 10
                                font.letterSpacing: 1
                            }
                        }
                    }
                }
            }
        }
    }
}
