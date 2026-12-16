pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Timeline of security events ({ time, event, sub, tone }).
ColumnLayout {
    id: root
    property var events: []
    property int limit: -1
    spacing: 0

    EmptyState {
        visible: root.events.length === 0
        Layout.fillWidth: true
        iconName: "clock"
        tone: "mute"
        title: "No activity yet"
        message: "Security events will appear here."
    }

    Repeater {
        model: root.limit > 0 ? root.events.slice(0, root.limit) : root.events
        delegate: RowLayout {
            id: ev
            required property var modelData
            required property int index
            readonly property bool last: index === (root.limit > 0 ? Math.min(root.limit, root.events.length) : root.events.length) - 1
            Layout.fillWidth: true
            spacing: Theme.s3

            Item {
                Layout.preferredWidth: 32
                Layout.fillHeight: true
                implicitHeight: 60
                Rectangle {
                    id: badge
                    implicitWidth: 32; implicitHeight: 32; radius: 16
                    color: Theme.toneSoft(ev.modelData.tone === "warn" ? "warning" : ev.modelData.tone === "accent" ? "accent" : "mute")
                    Icon {
                        anchors.centerIn: parent
                        name: HomeStatus.eventIcon(ev.modelData.event)
                        size: Theme.iconSm
                        color: ev.modelData.tone === "warn" ? Theme.warning : ev.modelData.tone === "accent" ? Theme.accent : Theme.textSecondary
                    }
                }
                Rectangle {
                    visible: !ev.last
                    anchors.horizontalCenter: badge.horizontalCenter
                    anchors.top: badge.bottom
                    anchors.topMargin: 4
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                    width: 1
                    color: Theme.border
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 5
                spacing: 2
                RowLayout {
                    Layout.fillWidth: true
                    AppText { text: ev.modelData.event || ""; font.weight: Font.Medium; Layout.fillWidth: true }
                    AppText { text: ev.modelData.time || ""; variant: "caption"; subtle: true; font.features: { "tnum": 1 } }
                }
                AppText { text: ev.modelData.sub || ""; variant: "caption"; muted: true; Layout.fillWidth: true }
            }
        }
    }
}
