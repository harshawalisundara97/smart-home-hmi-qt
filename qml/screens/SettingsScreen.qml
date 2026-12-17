import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// App preferences (persisted) and system information.
ScreenPage {
    id: page
    title: "Settings"
    subtitle: "Appearance, accessibility and units"

    component SettingRow: Item {
        id: row
        property string iconName
        property string label
        property string detail
        default property alias trailing: trail.data
        Layout.fillWidth: true
        implicitHeight: 72
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.s5
            anchors.rightMargin: Theme.s5
            spacing: Theme.s4
            Rectangle {
                implicitWidth: 36; implicitHeight: 36; radius: 10
                color: Theme.surfaceHi
                Icon { anchors.centerIn: parent; name: row.iconName; size: 18; color: Theme.textSecondary }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                AppText { text: row.label; font.weight: Font.Medium; Layout.fillWidth: true }
                AppText { text: row.detail; variant: "caption"; muted: true; Layout.fillWidth: true; wrapMode: Text.WordWrap; maximumLineCount: 2 }
            }
            RowLayout { id: trail }
        }
    }
    component Divider: Rectangle { Layout.fillWidth: true; Layout.leftMargin: Theme.s5; height: 1; color: Theme.border }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.maximumWidth: 760
        spacing: Theme.s3
        AppText { text: "Appearance"; variant: "overline"; subtle: true }
        Card {
            Layout.fillWidth: true
            padding: 0
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: 0
                SettingRow {
                    iconName: "palette"
                    label: "Theme"
                    detail: "Dark suits wall-mounted panels; light suits bright rooms."
                    Segmented {
                        currentValue: Theme.dark ? "dark" : "light"
                        options: [{ value: "dark", label: "Dark", icon: "moon" }, { value: "light", label: "Light", icon: "sun" }]
                        onSelected: (v) => Theme.dark = (v === "dark")
                    }
                }
                Divider {}
                SettingRow {
                    iconName: "thermo"
                    label: "Temperature unit"
                    detail: "Display only — the thermostat keeps working in its native unit."
                    Segmented {
                        currentValue: Theme.useCelsius ? "c" : "f"
                        options: [{ value: "f", label: "°F" }, { value: "c", label: "°C" }]
                        onSelected: (v) => Theme.useCelsius = (v === "c")
                    }
                }
            }
        }

        AppText { text: "Accessibility"; variant: "overline"; subtle: true; Layout.topMargin: Theme.s3 }
        Card {
            Layout.fillWidth: true
            padding: 0
            revealIndex: 1
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: 0
                SettingRow {
                    iconName: "activity"
                    label: "Reduce motion"
                    detail: "Turns off transitions, entrance animations and pulsing indicators."
                    Toggle {
                        checked: Theme.reduceMotion
                        accessibleName: "Reduce motion"
                        onToggled: (v) => Theme.reduceMotion = v
                    }
                }
            }
        }

        AppText { text: "About"; variant: "overline"; subtle: true; Layout.topMargin: Theme.s3 }
        Card {
            Layout.fillWidth: true
            padding: 0
            revealIndex: 2
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: 0
                SettingRow {
                    iconName: "info"
                    label: "Compass Smart Home"
                    detail: "Version 2.4 · Built with Qt 6"
                }
                Divider {}
                SettingRow {
                    iconName: "grid"
                    label: "Connected devices"
                    detail: HomeStatus.roomCount + " light zones · " + HomeStatus.sensorCount + " security sensors · thermostat · solar & battery"
                    AppButton { text: "View"; compact: true; onClicked: UiBus.navigate("devices") }
                }
            }
        }
    }
}
