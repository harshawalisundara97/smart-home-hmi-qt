import QtQuick
import SmartHomeHMI

// Slider. `value` is bound to controller state; while dragging the thumb
// follows the finger and `moved(v)` is emitted. External changes animate.
Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string tone: "accent"
    property bool temperatureGradient: false
    property string accessibleName: ""
    signal moved(real value)

    readonly property bool dragging: area.pressed
    property real dragValue: value
    readonly property real shown: dragging ? dragValue : animatedValue
    property real animatedValue: value
    Behavior on animatedValue { enabled: !root.dragging; NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeStandard } }

    readonly property real ratio: Math.max(0, Math.min(1, (shown - from) / ((to - from) || 1)))

    implicitHeight: 32
    implicitWidth: 200
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: accessibleName
    Keys.onLeftPressed: step(-stepSize * 5)
    Keys.onRightPressed: step(stepSize * 5)
    function step(d) {
        const v = Math.max(from, Math.min(to, value + d))
        root.moved(v)
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        height: 8
        radius: 4
        color: Theme.surfaceHi
        gradient: root.temperatureGradient ? ctGradient : null
        Gradient {
            id: ctGradient
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0;  color: "#ffab5c" }
            GradientStop { position: 0.45; color: "#ffe9c9" }
            GradientStop { position: 0.7;  color: "#f2f6ff" }
            GradientStop { position: 1.0;  color: "#a9c9ff" }
        }

        Rectangle {
            visible: !root.temperatureGradient
            height: parent.height
            width: Math.max(height, root.ratio * parent.width)
            radius: height / 2
            color: Theme.tone(root.tone)
        }
    }

    Rectangle {
        id: thumb
        width: area.pressed ? 26 : 22
        height: width
        radius: width / 2
        x: root.ratio * (root.width - 22) - (width - 22) / 2
        anchors.verticalCenter: parent.verticalCenter
        color: "#ffffff"
        border.width: root.activeFocus ? 3 : 1
        border.color: root.activeFocus ? Theme.accent : Qt.rgba(0, 0, 0, 0.12)
        Behavior on width { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeStandard } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.topMargin: -6
        anchors.bottomMargin: -6
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function setFromX(mx) {
            const w = root.width - 22
            const px = Math.max(0, Math.min(w, mx - 11))
            let v = root.from + (px / w) * (root.to - root.from)
            v = Math.round(v / root.stepSize) * root.stepSize
            if (v !== root.dragValue) {
                root.dragValue = v
                root.moved(v)
            }
        }
        onPressed: (m) => { root.dragValue = root.value; root.forceActiveFocus(); setFromX(m.x) }
        onPositionChanged: (m) => { if (pressed) setFromX(m.x) }
    }
}
