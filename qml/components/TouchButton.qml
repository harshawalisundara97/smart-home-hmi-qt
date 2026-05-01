import QtQuick
import QtQuick.Controls.Basic
import SmartHomeHMI

Button {
    id: btn
    property bool active: false
    property bool danger: false
    property string iconName: ""
    property int sizeHint: 0  // 0=md, 1=lg, -1=sm

    implicitHeight: sizeHint === 1 ? 56 : sizeHint === -1 ? 36 : Theme.touchMin
    implicitWidth: contentRow.implicitWidth + 32

    background: Rectangle {
        color: btn.active ? Theme.accentBgHi : (btn.pressed ? Theme.bgElev3 : Theme.bgElev2)
        border.width: 1
        border.color: btn.active ? Theme.accent : (btn.danger ? Theme.danger : Theme.strokeStrong)
        radius: Theme.radiusSm

        Behavior on color { ColorAnimation { duration: 100 } }
    }

    contentItem: Row {
        id: contentRow
        spacing: 8
        Text {
            visible: btn.iconName.length > 0
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.fontDisplay
            font.pixelSize: 16
            text: ""  // icon glyphs would go here — see IconGlyph
            color: btn.danger ? Theme.danger : (btn.active ? Theme.accent : Theme.textHi)
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.text
            color: btn.danger ? Theme.danger : (btn.active ? Theme.accent : Theme.textHi)
            font.family: Theme.fontDisplay
            font.pixelSize: btn.sizeHint === 1 ? 16 : 14
            font.weight: Font.DemiBold
            font.letterSpacing: 1
            font.capitalization: Font.AllUppercase
        }
    }
}
