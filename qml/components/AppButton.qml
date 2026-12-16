import QtQuick
import QtQuick.Controls.Basic
import SmartHomeHMI

// Button with variants: primary | secondary | ghost | danger.
Button {
    id: btn
    property string variant: "secondary"
    property string iconName: ""
    property bool compact: false

    implicitHeight: compact ? 36 : Theme.touchMin
    implicitWidth: Math.max(implicitHeight, row.implicitWidth + (compact ? 24 : 32))
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true

    readonly property color fg: !enabled ? Theme.textTertiary
                              : variant === "primary" ? Theme.textOnAccent
                              : variant === "danger"  ? Theme.danger
                              : Theme.text

    background: Rectangle {
        radius: Theme.radiusMd
        color: btn.variant === "primary" ? (btn.enabled ? Theme.accent : Theme.surfaceHi)
             : btn.variant === "danger"  ? Theme.dangerSoft
             : btn.variant === "ghost"   ? (btn.hovered ? Theme.surfaceHi : "transparent")
             : (btn.hovered ? Theme.surfaceHi : Theme.surfaceAlt)
        border.width: btn.visualFocus ? 2 : (btn.variant === "secondary" ? 1 : 0)
        border.color: btn.visualFocus ? Theme.accent : Theme.border
        opacity: btn.pressed ? 0.85 : 1
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    scale: pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeStandard } }

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8
            Icon {
                visible: btn.iconName.length > 0
                anchors.verticalCenter: parent.verticalCenter
                name: btn.iconName
                size: btn.compact ? Theme.iconSm : 18
                color: btn.fg
            }
            Text {
                visible: btn.text.length > 0
                anchors.verticalCenter: parent.verticalCenter
                text: btn.text
                color: btn.fg
                font.family: Theme.font
                font.pixelSize: btn.compact ? Theme.fsCaption + 1 : Theme.fsBody
                font.weight: Font.DemiBold
            }
        }
    }
    Accessible.name: text
}
