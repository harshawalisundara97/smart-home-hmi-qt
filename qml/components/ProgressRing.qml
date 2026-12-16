import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

// Circular progress (0–1) with centred content.
Item {
    id: root
    property real progress: 0
    property color color: Theme.accent
    property real thickness: 8
    default property alias content: centre.data
    implicitWidth: 120
    implicitHeight: 120

    property real shown: progress
    Behavior on shown { NumberAnimation { duration: Theme.durSlow * 2; easing.type: Theme.easeStandard } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Theme.surfaceHi
            strokeWidth: root.thickness
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (Math.min(root.width, root.height) - root.thickness) / 2
                radiusY: radiusX
                startAngle: 0; sweepAngle: 360
            }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.thickness
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2; centerY: root.height / 2
                radiusX: (Math.min(root.width, root.height) - root.thickness) / 2
                radiusY: radiusX
                startAngle: -90
                sweepAngle: 360 * Math.max(0, Math.min(1, root.shown))
            }
        }
    }
    Item { id: centre; anchors.fill: parent }
}
