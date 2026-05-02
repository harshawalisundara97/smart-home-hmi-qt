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
    clip: true
    implicitHeight: 112

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 4

        Text {
            Layout.fillWidth: true
            text: root.label
            color: Theme.textMute
            font.family: Theme.fontDisplay
            font.pixelSize: 11
            font.letterSpacing: 2
            font.capitalization: Font.AllUppercase
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        RowLayout {
            Layout.fillWidth: true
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
                elide: Text.ElideRight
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

        Item { Layout.fillHeight: true }

        Text {
            Layout.fillWidth: true
            visible: root.sub.length > 0
            text: root.sub
            color: Theme.textMute
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
}
