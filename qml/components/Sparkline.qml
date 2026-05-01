import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

Item {
    id: root
    property var points: []
    property color lineColor: Theme.accent
    implicitHeight: 32

    Shape {
        anchors.fill: parent
        ShapePath {
            strokeWidth: 1.5
            strokeColor: root.lineColor
            fillColor: "transparent"
            startX: 0
            startY: root.height
            PathSvg {
                path: {
                    if (root.points.length < 2) return "M 0 " + root.height
                    const w = root.width, h = root.height
                    const min = Math.min.apply(null, root.points)
                    const max = Math.max.apply(null, root.points)
                    const range = max - min || 1
                    let d = ""
                    for (let i = 0; i < root.points.length; i++) {
                        const x = (i / (root.points.length - 1)) * w
                        const y = h - ((root.points[i] - min) / range) * h * 0.85 - h * 0.075
                        d += (i === 0 ? "M " : " L ") + x.toFixed(2) + " " + y.toFixed(2)
                    }
                    return d
                }
            }
        }
    }
}
