import QtQuick
import QtQuick.Controls.Basic
import SmartHomeHMI

// Circular icon-only button with optional badge and tooltip.
AbstractButton {
    id: btn
    property string iconName: ""
    property string tooltip: ""
    property int badge: 0
    property bool filled: true
    property color iconColor: Theme.text
    property int diameter: Theme.touchMin

    implicitWidth: diameter
    implicitHeight: diameter
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.name: tooltip

    background: Rectangle {
        radius: width / 2
        color: btn.hovered || btn.pressed ? Theme.surfaceHi : (btn.filled ? Theme.surfaceAlt : "transparent")
        border.width: btn.visualFocus ? 2 : (btn.filled ? 1 : 0)
        border.color: btn.visualFocus ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }
    contentItem: Item {
        Icon { anchors.centerIn: parent; name: btn.iconName; color: btn.iconColor; size: Theme.iconMd }
    }
    scale: pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast } }

    Rectangle {
        visible: btn.badge > 0
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -2
        anchors.topMargin: -2
        height: 18
        width: Math.max(18, badgeText.implicitWidth + 8)
        radius: 9
        color: Theme.warning
        border.width: 2
        border.color: Theme.bg
        Text {
            id: badgeText
            anchors.centerIn: parent
            text: btn.badge > 9 ? "9+" : btn.badge
            color: "#1a1204"
            font.family: Theme.font
            font.pixelSize: 10
            font.weight: Font.Bold
        }
    }

    ToolTip.visible: hovered && tooltip.length > 0
    ToolTip.text: tooltip
    ToolTip.delay: 600
}
