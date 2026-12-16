import QtQuick
import SmartHomeHMI

// Pill label for statuses ("Armed", "Open") and filters. Set `checkable`
// for filter chips.
Rectangle {
    id: root
    property string text: ""
    property string iconName: ""
    property string tone: "mute"
    property bool dot: false
    property bool checkable: false
    property bool checked: false
    signal clicked()

    readonly property color fg: checkable ? (checked ? Theme.text : Theme.textSecondary)
                                          : (tone === "mute" ? Theme.textSecondary : Theme.tone(tone))
    implicitHeight: checkable ? 34 : 26
    implicitWidth: row.implicitWidth + (checkable ? 28 : 18)
    radius: height / 2
    color: checkable ? (checked ? Theme.surfaceHi : "transparent") : Theme.toneSoft(tone)
    border.width: checkable ? 1 : 0
    border.color: checked ? Theme.borderStrong : Theme.border
    Behavior on color { ColorAnimation { duration: Theme.durBase } }

    activeFocusOnTab: checkable
    Accessible.role: checkable ? Accessible.RadioButton : Accessible.StaticText
    Accessible.name: text
    Keys.onSpacePressed: if (checkable) root.clicked()

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        StatusDot { visible: root.dot; tone: root.tone; anchors.verticalCenter: parent.verticalCenter; dotSize: 6 }
        Icon {
            visible: root.iconName.length > 0
            name: root.iconName
            size: 14
            color: root.fg
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.fg
            font.family: Theme.font
            font.pixelSize: Theme.fsCaption
            font.weight: Font.DemiBold
        }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.checkable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
