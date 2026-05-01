import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Rectangle {
    id: root
    property var options: []   // [{value, label}, ...]
    property string currentValue: ""
    property int sizeHint: 0
    signal selected(string value)

    implicitHeight: sizeHint === 1 ? 44 : 36
    implicitWidth: row.implicitWidth + 6
    color: Theme.bgInset
    border.color: Theme.stroke
    border.width: 1
    radius: Theme.radiusSm

    Row {
        id: row
        anchors.fill: parent
        anchors.margins: 3
        spacing: 0

        Repeater {
            model: root.options
            delegate: Rectangle {
                required property var modelData
                property bool active: root.currentValue === modelData.value
                height: parent.height
                width: lbl.implicitWidth + 28
                color: active ? Theme.accentBgHi : "transparent"
                radius: Theme.radiusSm
                border.color: active ? Theme.accent : "transparent"
                border.width: 1

                Text {
                    id: lbl
                    anchors.centerIn: parent
                    text: modelData.label
                    color: active ? Theme.accent : Theme.textMute
                    font.family: Theme.fontDisplay
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1
                    font.capitalization: Font.AllUppercase
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selected(modelData.value)
                }
            }
        }
    }
}
