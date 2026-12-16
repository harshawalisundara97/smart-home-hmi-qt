import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Device card: icon badge, name, location, live state and an optional power
// switch. Tapping the card opens its detail (`opened`), the switch toggles.
Card {
    id: root
    property string iconName: "plug"
    property string title: ""
    property string subtitle: ""
    property string stateText: ""
    property bool on: false
    property bool toggleable: false
    property bool readOnly: false        // sensor-type devices
    property string alertText: ""        // e.g. "Open" — shown as a warning chip
    property real level: -1              // 0–1 level bar (brightness etc.), -1 = none
    signal toggled(bool value)
    signal opened()

    interactive: !readOnly
    active: on
    padding: Theme.s4
    accessibleName: title + ", " + stateText
    onClicked: root.opened()

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Theme.s3

        RowLayout {
            Layout.fillWidth: true
            Rectangle {
                implicitWidth: 40; implicitHeight: 40; radius: 12
                color: root.on ? Theme.tone(root.tone) : Theme.surfaceHi
                Behavior on color { ColorAnimation { duration: Theme.durBase } }
                Icon {
                    anchors.centerIn: parent
                    name: root.iconName
                    color: root.on ? (Theme.dark ? "#14110a" : "#ffffff") : Theme.textSecondary
                }
            }
            Item { Layout.fillWidth: true }
            Chip { visible: root.alertText.length > 0; text: root.alertText; tone: "warning"; dot: true }
            Toggle {
                visible: root.toggleable
                checked: root.on
                tone: root.tone
                accessibleName: root.title
                onToggled: (v) => root.toggled(v)
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            AppText { Layout.fillWidth: true; text: root.title; variant: "h3"; font.weight: Font.DemiBold }
            AppText {
                Layout.fillWidth: true
                text: root.subtitle.length ? root.subtitle + "  ·  " + root.stateText : root.stateText
                variant: "caption"
                color: root.on ? Theme.tone(root.tone) : Theme.textTertiary
            }
        }
        Rectangle {
            visible: root.level >= 0
            Layout.fillWidth: true
            implicitHeight: 4
            radius: 2
            color: Theme.surfaceHi
            Rectangle {
                height: parent.height
                radius: 2
                width: parent.width * Math.max(0, Math.min(1, root.level))
                color: Theme.tone(root.tone)
                opacity: root.on ? 1 : 0
                Behavior on width { NumberAnimation { duration: Theme.durSlow; easing.type: Theme.easeStandard } }
                Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
            }
        }
    }
}
