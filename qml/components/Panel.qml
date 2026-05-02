import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

Rectangle {
    id: root
    property string title: ""
    property string eyebrow: ""
    property bool brackets: false
    default property alias content: contentArea.data

    color: Theme.bgElev1
    border.color: Theme.stroke
    border.width: 1
    radius: Theme.radius

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.padPanel
        spacing: 14

        ColumnLayout {
            visible: root.title.length > 0 || root.eyebrow.length > 0
            spacing: 4
            Layout.fillWidth: true
            Text {
                visible: root.eyebrow.length > 0
                text: root.eyebrow
                color: Theme.textMute
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.letterSpacing: 2
                font.capitalization: Font.AllUppercase
                font.weight: Font.Medium
            }
            Text {
                visible: root.title.length > 0
                text: root.title
                color: Theme.textHi
                font.family: Theme.fontDisplay
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
        }

        Item {
            id: contentArea
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            clip: true
        }
    }

    CornerBrackets {
        visible: root.brackets
        anchors.fill: parent
    }
}
