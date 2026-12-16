pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import SmartHomeHMI

// Right-hand panel: active alerts (open doors/windows) and the security
// activity log, both read live from SecurityController.
Drawer {
    id: root
    edge: Qt.RightEdge
    width: Math.min(400, parent ? parent.width : 400)
    height: parent ? parent.height : 0
    padding: 0
    dim: true
    Overlay.modal: Rectangle { color: Theme.scrim }

    background: Rectangle {
        color: Theme.surface
        Rectangle { width: 1; height: parent.height; color: Theme.border }
    }

    contentItem: Flickable {
        contentHeight: col.implicitHeight + Theme.s6 * 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: col
            x: Theme.s5
            y: Theme.s5
            width: parent.width - Theme.s5 * 2
            spacing: Theme.s5

            RowLayout {
                Layout.fillWidth: true
                AppText { text: "Notifications"; variant: "h2"; Layout.fillWidth: true }
                IconButton { iconName: "x"; tooltip: "Close"; diameter: 36; onClicked: root.close() }
            }

            AppText { text: "Alerts"; variant: "overline"; subtle: true }
            EmptyState {
                visible: HomeStatus.openCount === 0
                Layout.fillWidth: true
                Layout.topMargin: Theme.s2
                Layout.bottomMargin: Theme.s2
                iconName: "check"
                title: "No active alerts"
                message: "All doors and windows are closed."
            }
            Repeater {
                model: HomeStatus.openSensors
                delegate: Rectangle {
                    id: alertRow
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: Theme.radiusMd
                    color: Theme.warningSoft
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: Theme.s3
                        spacing: Theme.s3
                        Icon { name: alertRow.modelData.type === "door" ? "door" : "window"; color: Theme.warning }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            AppText { text: alertRow.modelData.name + " is open"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                            AppText { text: "Sensor " + alertRow.modelData.zone + (SecurityController.armed ? " · system armed" : ""); variant: "caption"; muted: true; Layout.fillWidth: true }
                        }
                    }
                }
            }

            AppText { text: "Recent activity"; variant: "overline"; subtle: true; Layout.topMargin: Theme.s2 }
            ActivityList {
                Layout.fillWidth: true
                events: HomeStatus.recentEvents
            }
            AppButton {
                Layout.fillWidth: true
                text: "Open security"
                iconName: "shield"
                onClicked: { root.close(); UiBus.navigate("security") }
            }
        }
    }
}
