import QtQuick
import SmartHomeHMI

Item {
    id: root
    property bool checked: false
    signal toggled(bool value)

    implicitWidth: 56
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.bgElev3
        border.color: root.checked ? Theme.accentHi : Theme.strokeStrong
        border.width: 1

        Behavior on color { ColorAnimation { duration: 200 } }
    }

    Rectangle {
        id: knob
        width: parent.height - 6
        height: width
        radius: height / 2
        y: 3
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? Theme.bgBase : "#52647a"
        Behavior on x { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
    }
}
