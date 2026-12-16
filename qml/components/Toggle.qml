import QtQuick
import SmartHomeHMI

// Switch. Reflects `checked` (bind it to controller state) and emits
// `toggled(newValue)`; it never breaks its own binding, so the UI always
// shows what the backend actually holds.
Item {
    id: root
    property bool checked: false
    property string tone: "accent"
    property string accessibleName: ""
    signal toggled(bool value)

    implicitWidth: 48
    implicitHeight: 28
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: checked
    Accessible.name: accessibleName
    Accessible.onToggleAction: root.toggled(!root.checked)
    Keys.onSpacePressed: root.toggled(!root.checked)

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.tone(root.tone) : Theme.surfaceHi
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.accent : (root.checked ? "transparent" : Theme.borderStrong)
        Behavior on color { ColorAnimation { duration: Theme.durBase; easing.type: Theme.easeStandard } }
    }
    Rectangle {
        id: knob
        width: parent.height - 6
        height: width
        radius: width / 2
        y: 3
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? "#ffffff" : (Theme.dark ? "#8a93a1" : "#ffffff")
        border.width: Theme.dark ? 0 : 1
        border.color: Theme.border
        scale: tap.pressed ? 0.9 : 1
        Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeEmphasized } }
        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
        Behavior on color { ColorAnimation { duration: Theme.durBase } }
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        anchors.margins: -8       // larger hit area than the visual
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
