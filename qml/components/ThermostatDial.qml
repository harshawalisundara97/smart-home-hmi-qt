pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

// Draggable thermostat. 270° arc maps the controller's 50–90 °F range.
// Shows the target large, the current reading and a marker on the arc.
// Emits `targetRequested(f)` while dragging (°F, whole degrees).
Item {
    id: root
    property real target: 72
    property real current: 72
    property string mode: "cool"
    property real minF: 50
    property real maxF: 90
    signal targetRequested(real f)

    implicitWidth: 280
    implicitHeight: 280

    readonly property color modeColor: Theme.tone(HomeStatus.modeTone(mode))
    readonly property real size: Math.min(width, height)
    readonly property real thickness: Math.max(10, size * 0.05)
    readonly property real r: (size - thickness) / 2 - 10
    readonly property real cx: width / 2
    readonly property real cy: height / 2

    property real shownTarget: target
    Behavior on shownTarget { enabled: !drag.pressed; NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeStandard } }

    function angleFor(f) { return 135 + (Math.max(minF, Math.min(maxF, f)) - minF) / (maxF - minF) * 270 }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        // Track
        ShapePath {
            strokeColor: Theme.surfaceHi
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: root.cx; centerY: root.cy; radiusX: root.r; radiusY: root.r; startAngle: 135; sweepAngle: 270 }
        }
        // Active span (from current to target)
        ShapePath {
            strokeColor: root.mode === "off" ? Theme.textTertiary : root.modeColor
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.cx; centerY: root.cy; radiusX: root.r; radiusY: root.r
                startAngle: 135
                sweepAngle: Math.max(0.5, root.angleFor(root.shownTarget) - 135)
            }
        }
    }

    // Tick marks every 5°F
    Repeater {
        model: Math.floor((root.maxF - root.minF) / 5) + 1
        Rectangle {
            required property int index
            readonly property real a: (135 + index * (270 / ((root.maxF - root.minF) / 5))) * Math.PI / 180
            readonly property real rr: root.r - root.thickness - 6
            implicitWidth: 2; implicitHeight: 6; radius: 1
            color: Theme.textTertiary
            opacity: 0.6
            x: root.cx + Math.cos(a) * rr - width / 2
            y: root.cy + Math.sin(a) * rr - height / 2
            rotation: (a * 180 / Math.PI) + 90
        }
    }

    // Current-temperature marker
    Rectangle {
        readonly property real a: root.angleFor(root.current) * Math.PI / 180
        implicitWidth: 10; implicitHeight: 10; radius: 5
        color: Theme.text
        border.width: 2
        border.color: Theme.surface
        x: root.cx + Math.cos(a) * root.r - width / 2
        y: root.cy + Math.sin(a) * root.r - height / 2
        Behavior on x { NumberAnimation { duration: Theme.durSlow } }
        Behavior on y { NumberAnimation { duration: Theme.durSlow } }
    }

    // Target handle
    Rectangle {
        readonly property real a: root.angleFor(root.shownTarget) * Math.PI / 180
        width: root.thickness + 12; height: width; radius: width / 2
        color: "#ffffff"
        border.width: 3
        border.color: root.mode === "off" ? Theme.textTertiary : root.modeColor
        x: root.cx + Math.cos(a) * root.r - width / 2
        y: root.cy + Math.sin(a) * root.r - height / 2
        scale: drag.pressed ? 1.12 : 1
        Behavior on scale { NumberAnimation { duration: Theme.durFast } }
    }

    Column {
        anchors.centerIn: parent
        spacing: 2
        AppText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: HomeStatus.modeLabel(root.mode)
            variant: "overline"
            color: root.mode === "off" ? Theme.textTertiary : root.modeColor
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            AppText {
                text: Theme.temp(Math.round(root.shownTarget)).toFixed(0)
                font.pixelSize: Math.max(40, root.size * 0.22)
                font.weight: Font.Light
                font.letterSpacing: -2
                elide: Text.ElideNone
            }
            AppText {
                text: Theme.tempUnit
                variant: "h2"
                muted: true
                font.weight: Font.Normal
                y: 10
            }
        }
        AppText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Indoor " + Theme.tempText(root.current, 1)
            variant: "caption"
            muted: true
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        function apply(mx, my) {
            const dx = mx - root.cx, dy = my - root.cy
            // Ignore touches in the centre — they aren't on the ring.
            if (Math.sqrt(dx * dx + dy * dy) < root.r * 0.55) return
            let deg = Math.atan2(dy, dx) * 180 / Math.PI
            if (deg < 0) deg += 360
            let rel = deg - 135
            if (rel < 0) rel += 360
            if (rel > 270) rel = rel > 315 ? 0 : 270     // dead zone at the bottom
            const f = Math.round(root.minF + rel / 270 * (root.maxF - root.minF))
            if (f !== Math.round(root.target)) root.targetRequested(f)
        }
        onPressed: (m) => apply(m.x, m.y)
        onPositionChanged: (m) => { if (pressed) apply(m.x, m.y) }
    }

    Accessible.role: Accessible.Dial
    Accessible.name: "Target temperature " + Theme.tempText(root.target)
    activeFocusOnTab: true
    Keys.onUpPressed: root.targetRequested(Math.round(root.target) + 1)
    Keys.onDownPressed: root.targetRequested(Math.round(root.target) - 1)
}
