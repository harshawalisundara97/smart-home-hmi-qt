import QtQuick
import SmartHomeHMI

Item {
    id: root
    property real value: 0
    property real from: 0
    property real to: 100
    property color accentColor: Theme.accent
    property var gradientStops: null   // optional: [{position, color}]
    signal moved(real value)

    implicitHeight: 24

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left; anchors.right: parent.right
        height: 8
        radius: 4
        color: Theme.bgInset
        border.color: Theme.stroke
        border.width: 1

        // Solid fill (only when no gradient)
        Rectangle {
            visible: !root.gradientStops
            anchors.left: parent.left
            anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.margins: 1
            width: ((root.value - root.from) / (root.to - root.from)) * (parent.width - 2)
            radius: 3
            color: root.accentColor
        }

        // Gradient track
        Rectangle {
            visible: !!root.gradientStops
            anchors.fill: parent
            anchors.margins: 1
            radius: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0;  color: "#ffb066" }
                GradientStop { position: 0.25; color: "#ffd9a8" }
                GradientStop { position: 0.5;  color: "#fff5e6" }
                GradientStop { position: 0.75; color: "#d6e8ff" }
                GradientStop { position: 1.0;  color: "#aac8ff" }
            }
        }
    }

    Rectangle {
        id: handle
        width: 22; height: 22
        radius: 11
        color: Theme.bgBase
        border.color: root.accentColor
        border.width: 2
        x: ((root.value - root.from) / (root.to - root.from)) * (root.width - width)
        anchors.verticalCenter: parent.verticalCenter
    }

    MouseArea {
        anchors.fill: parent
        preventStealing: true
        function setFromX(mx) {
            const w = root.width - handle.width
            const px = Math.max(0, Math.min(w, mx - handle.width / 2))
            const v = root.from + (px / w) * (root.to - root.from)
            root.value = v
            root.moved(v)
        }
        onPressed: (m) => setFromX(m.x)
        onPositionChanged: (m) => { if (pressed) setFromX(m.x) }
    }
}
