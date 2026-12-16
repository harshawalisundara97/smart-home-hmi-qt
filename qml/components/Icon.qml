import QtQuick
import QtQuick.Shapes
import SmartHomeHMI

// Vector line icon (24×24 grid, round caps) rendered on the GPU via Shape.
// Colour and size are themeable; stroke scales with the icon.
Item {
    id: root
    property string name: ""
    property color color: Theme.text
    property real size: Theme.iconMd
    property real strokeWidth: 1.8

    implicitWidth: size
    implicitHeight: size

    readonly property var paths: ({
        home:      "M3.5 10.5 12 3.5l8.5 7 M5.5 9v11h4.5v-6h4v6h4.5V9",
        grid:      "M4.5 4.5h6v6h-6z M13.5 4.5h6v6h-6z M4.5 13.5h6v6h-6z M13.5 13.5h6v6h-6z",
        bulb:      "M9 18h6 M10 21h4 M12 3a6 6 0 0 0-3.6 10.8c.7.5 1.1 1.3 1.1 2.1v.1h5v-.1c0-.8.4-1.6 1.1-2.1A6 6 0 0 0 12 3z",
        thermo:    "M10 13.6V5a2 2 0 0 1 4 0v8.6a4 4 0 1 1-4 0z M12 10v6",
        shield:    "M12 3 19.5 6v5.6c0 4.4-3.1 8.3-7.5 9.4-4.4-1.1-7.5-5-7.5-9.4V6z",
        shieldCheck: "M12 3 19.5 6v5.6c0 4.4-3.1 8.3-7.5 9.4-4.4-1.1-7.5-5-7.5-9.4V6z M8.8 12l2.2 2.2 4.2-4.4",
        shieldOff: "M12 3 19.5 6v5.6c0 4.4-3.1 8.3-7.5 9.4-4.4-1.1-7.5-5-7.5-9.4V6z M9 9l6 6 M15 9l-6 6",
        bolt:      "M13 2.5 4.5 14H11l-1 7.5L18.5 10H12z",
        sparkles:  "M11 3.5l1.7 4.8 4.8 1.7-4.8 1.7L11 16.5l-1.7-4.8L4.5 10l4.8-1.7z M18 14.5l.8 2.2 2.2.8-2.2.8-.8 2.2-.8-2.2-2.2-.8 2.2-.8z",
        sliders:   "M4 7h9 M17 7h3 M4 17h3 M11 17h9 M15 5v4 M9 15v4",
        bell:      "M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 1.5h-15z M10 21h4",
        sun:       "M12 8a4 4 0 1 1 0 8 4 4 0 1 1 0-8z M12 2.5v2 M12 19.5v2 M5.3 5.3l1.4 1.4 M17.3 17.3l1.4 1.4 M2.5 12h2 M19.5 12h2 M5.3 18.7l1.4-1.4 M17.3 6.7l1.4-1.4",
        moon:      "M19.5 14.5A7.5 7.5 0 0 1 9.5 4.5a7.5 7.5 0 1 0 10 10z",
        snow:      "M12 2.5v19 M3.8 7.3l16.4 9.4 M20.2 7.3 3.8 16.7 M9.5 4l2.5 1.8L14.5 4 M9.5 20l2.5-1.8 2.5 1.8",
        flame:     "M12 21.5a6.5 6.5 0 0 0 6.5-6.5c0-3.8-2.6-5.9-3.8-8.8-.9 1.8-1.9 2.8-2.9 2.8 0-2-.9-3.9-2.8-6-.2 4.2-4.5 7-4.5 12a6.5 6.5 0 0 0 6.5 6.5z",
        fan:       "M12 10c-1.2-3.8-.2-6.5 2.6-6.5 2 0 3 2 1 4z M14 12c3.8-1.2 6.5-.2 6.5 2.6 0 2-2 3-4 1z M12 14c1.2 3.8.2 6.5-2.6 6.5-2 0-3-2-1-4z M10 12c-3.8 1.2-6.5.2-6.5-2.6 0-2 2-3 4-1z",
        droplet:   "M12 3.5s6 6.3 6 10.7a6 6 0 0 1-12 0C6 9.8 12 3.5 12 3.5z",
        lock:      "M6 11h12v9.5H6z M8.5 11V8a3.5 3.5 0 0 1 7 0v3",
        unlock:    "M6 11h12v9.5H6z M8.5 11V8a3.5 3.5 0 0 1 6.6-1.6",
        door:      "M6.5 20.5V4.5a1 1 0 0 1 1-1h9a1 1 0 0 1 1 1v16 M4 20.5h16 M14.5 12v1",
        window:    "M4.5 4.5h15v15h-15z M12 4.5v15 M4.5 12h15",
        plug:      "M9 3v4 M15 3v4 M6.5 7h11v3.5a5.5 5.5 0 0 1-11 0z M12 16v5",
        power:     "M12 3.5v8 M6.6 6.6a7.5 7.5 0 1 0 10.8 0",
        plus:      "M12 5.5v13 M5.5 12h13",
        minus:     "M5.5 12h13",
        check:     "M5.5 12.5l4 4 9-9",
        x:         "M6.5 6.5l11 11 M17.5 6.5l-11 11",
        chevronRight: "M9.5 6l6 6-6 6",
        chevronLeft:  "M14.5 6l-6 6 6 6",
        chevronDown:  "M6 9.5l6 6 6-6",
        clock:     "M12 3.5a8.5 8.5 0 1 1 0 17 8.5 8.5 0 1 1 0-17z M12 7.5V12l3 2",
        film:      "M4.5 5h15v14h-15z M8.5 5v14 M15.5 5v14 M4.5 9.7h4 M15.5 9.7h4 M4.5 14.3h4 M15.5 14.3h4",
        wind:      "M3.5 8.5h10a2.5 2.5 0 1 0-2.5-2.5 M3.5 12.5h14a2.5 2.5 0 1 1-2.5 2.5 M3.5 16.5h6",
        battery:   "M3.5 7.5h14v9h-14z M20.5 10.5v3 M6.5 10.5v3",
        solar:     "M5 14.5l1.8-8h10.4l1.8 8z M4 14.5h16 M12 6.5v8 M5.9 10.5h12.2 M12 14.5v4 M8.5 20.5h7",
        alert:     "M12 4 2.8 19.5h18.4z M12 10v4 M12 16.8v.4",
        activity:  "M3.5 12h4l2.5-7 4 14 2.5-7h4",
        more:      "M5.5 12h.01 M12 12h.01 M18.5 12h.01",
        leaf:      "M5 19.5C5 10.5 10 5 20 4.5c0 9.5-5.3 15-14.5 15 M5 19.5l7-7",
        rooms:     "M3.5 4.5h17v15h-17z M3.5 10.5h7 M10.5 4.5v15 M10.5 14h10",
        menu:      "M4 7h16 M4 12h16 M4 17h16",
        arrowUp:   "M12 19V5.5 M6.5 11 12 5.5l5.5 5.5",
        arrowDown: "M12 5v13.5 M6.5 13l5.5 5.5 5.5-5.5",
        gauge:     "M4 17.5a8 8 0 1 1 16 0 M12 17.5l3.5-5",
        palette:   "M12 3.5a8.5 8.5 0 0 0 0 17c1 0 1.5-.7 1.5-1.5 0-1.2-1-1.5-1-2.6 0-.9.7-1.4 1.6-1.4h2.1a4.3 4.3 0 0 0 4.3-4.3c0-4-3.8-7.2-8.5-7.2z M7.5 11.5h.01 M10 7.5h.01 M14.5 7.5h.01",
        info:      "M12 3.5a8.5 8.5 0 1 1 0 17 8.5 8.5 0 1 1 0-17z M12 11v5 M12 7.8v.4",
        backspace: "M9 5.5h11v13H9l-6-6.5z M12.5 9.5l5 5 M17.5 9.5l-5 5",
        dot:       "M12 12h.01"
    })

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: root.size / 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.name] || root.paths.dot }
        }
    }
}
