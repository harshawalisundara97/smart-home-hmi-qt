import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Rectangle {
    id: root
    property string label: ""
    property string value: ""
    property string unit: ""
    property string sub: ""
    property string tone: "accent"  // accent | ok | warn | mute

    color: Theme.bgElev2
    border.color: Theme.stroke
    border.width: 1
    radius: Theme.radius
    implicitHeight: 96

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 8

        Text {
            text: root.label
            color: Theme.textMute
            font.family: Theme.fontDisplay
            font.pixelSize: 11
            font.letterSpacing: 2
            font.capitalization: Font.AllUppercase
            font.weight: Font.Medium
        }

        RowLayout {
            spacing: 6
            Text {
                text: root.value
                color: root.tone === "warn" ? Theme.warn
                     : root.tone === "ok"   ? Theme.ok
                     : root.tone === "mute" ? Theme.textBase
                                            : Theme.accent
                font.family: Theme.fontDisplay
                font.pixelSize: 34
                font.weight: Font.Medium
            }
            Text {
                text: root.unit
                color: Theme.textMute
                font.family: Theme.fontMono
                font.pixelSize: 12
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: 6
            }
            Item { Layout.fillWidth: true }
        }

        Text {
            visible: root.sub.length > 0
            text: root.sub
            color: Theme.textMute
            font.pixelSize: 12
        }
    }
}
