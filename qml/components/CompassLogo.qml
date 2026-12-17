import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

// Compass brand mark: outlined ring around a filled disc with a two-tone
// needle (red north). Drawn on a 100x100 grid so it stays sharp at any size
// and follows the theme.
Item {
    id: root
    property real size: 36
    property color color: Theme.text          // ring + disc
    property color northColor: "#ff0000"      // brand red
    property color southColor: Theme.surface  // reads as a cut-out on the disc

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: 100; height: 100
        scale: root.size / 100
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        // Outer ring
        ShapePath {
            strokeColor: root.color
            strokeWidth: 5
            fillColor: "transparent"
            PathAngleArc { centerX: 50; centerY: 50; radiusX: 47.5; radiusY: 47.5; startAngle: 0; sweepAngle: 360 }
        }
        // Disc
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            PathAngleArc { centerX: 50; centerY: 50; radiusX: 39; radiusY: 39; startAngle: 0; sweepAngle: 360 }
        }
        // Needle, north half
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.northColor
            PathSvg { path: "M66 22 L45 47 L55 53 Z" }
        }
        // Needle, south half
        ShapePath {
            strokeColor: "transparent"
            fillColor: root.southColor
            PathSvg { path: "M45 47 L55 53 L34 78 Z" }
        }
    }
}
