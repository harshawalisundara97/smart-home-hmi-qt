import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Metric card: icon, label, animated value with unit, caption.
Card {
    id: root
    property string label: ""
    property real value: 0
    property int decimals: 0
    property string valueText: ""        // overrides the numeric value when set
    property string unit: ""
    property string caption: ""
    property string iconName: ""
    property string tone: "accent"
    property string captionTone: "mute"

    padding: Theme.s4
    accessibleName: label + " " + (valueText.length ? valueText : value.toFixed(decimals)) + " " + unit

    property real shownValue: value
    Behavior on shownValue { NumberAnimation { duration: Theme.durSlow * 2; easing.type: Theme.easeStandard } }

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Theme.s2

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.s2
            Rectangle {
                visible: root.iconName.length > 0
                implicitWidth: 28; implicitHeight: 28; radius: 9
                color: Theme.toneSoft(root.tone)
                Icon { anchors.centerIn: parent; name: root.iconName; size: Theme.iconSm; color: Theme.tone(root.tone) }
            }
            AppText { text: root.label; variant: "caption"; muted: true; Layout.fillWidth: true }
        }
        RowLayout {
            spacing: 4
            Layout.topMargin: 2
            AppText {
                text: root.valueText.length ? root.valueText : root.shownValue.toFixed(root.decimals)
                font.pixelSize: 28
                font.weight: Font.DemiBold
                font.letterSpacing: -0.5
                elide: Text.ElideNone
            }
            AppText {
                visible: root.unit.length > 0
                text: root.unit
                variant: "caption"
                muted: true
                Layout.alignment: Qt.AlignBaseline
            }
        }
        AppText {
            visible: root.caption.length > 0
            Layout.fillWidth: true
            text: root.caption
            variant: "caption"
            color: root.captionTone === "mute" ? Theme.textTertiary : Theme.tone(root.captionTone)
        }
    }
}
