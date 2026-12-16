import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

// Smoothed line chart with a soft area fill. `points` is an array of numbers.
Item {
    id: root
    property var points: []
    property color lineColor: Theme.accent
    property bool area: true
    property real minValue: NaN          // fixed scale (optional)
    implicitHeight: 48

    readonly property var coords: {
        const p = points || []
        const n = p.length
        if (n < 2 || width <= 0 || height <= 0) return []
        const lo = isNaN(minValue) ? Math.min.apply(null, p) : minValue
        const hi = Math.max.apply(null, p)
        const range = (hi - lo) || 1
        const out = []
        for (let i = 0; i < n; ++i)
            out.push({ x: (i / (n - 1)) * width, y: height - ((p[i] - lo) / range) * height * 0.86 - height * 0.07 })
        return out
    }
    function linePath() {
        const c = coords
        if (c.length < 2) return ""
        let d = "M " + c[0].x.toFixed(1) + " " + c[0].y.toFixed(1)
        for (let i = 1; i < c.length; ++i) {
            const mx = (c[i - 1].x + c[i].x) / 2
            d += " C " + mx.toFixed(1) + " " + c[i - 1].y.toFixed(1) + " " + mx.toFixed(1) + " " + c[i].y.toFixed(1)
               + " " + c[i].x.toFixed(1) + " " + c[i].y.toFixed(1)
        }
        return d
    }

    Shape {
        anchors.fill: parent
        visible: root.coords.length > 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: 0; y2: root.height
                GradientStop { position: 0; color: Theme.withAlpha(root.lineColor, root.area ? 0.22 : 0) }
                GradientStop { position: 1; color: Theme.withAlpha(root.lineColor, 0) }
            }
            PathSvg { path: root.coords.length > 1 ? root.linePath() + " L " + root.width + " " + root.height + " L 0 " + root.height + " Z" : "" }
        }
        ShapePath {
            strokeColor: root.lineColor
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.linePath() }
        }
    }
}
