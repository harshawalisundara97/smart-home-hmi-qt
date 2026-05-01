import QtQuick
import SmartHomeHMI

// Glyph icon — uses unicode characters as a simple, dependency-free
// alternative to bundling an icon font. Replace with a real icon font
// (FontAwesome, Material Symbols) for production.
Text {
    property string name: ""
    font.family: Theme.fontDisplay
    font.pixelSize: 18
    color: Theme.textBase
    text: ({
        home: "⌂", bulb: "◉", thermo: "◐", shield: "◈", bolt: "⚡",
        gear: "⚙", wifi: "≋", bell: "◔", cloud: "☁", sun: "☀",
        moon: "☾", droplet: "◇", wind: "≈", play: "▶", plus: "+",
        minus: "−", check: "✓", x: "✕", lock: "▣", unlock: "▢",
        cam: "◫", door: "▯", window: "▦", motion: "✦", film: "▭",
        clock: "◷", arrowUp: "↑", arrowDn: "↓", chevR: "›",
        plug: "▤", fan: "✱", snow: "❄", zap: "⚡", users: "◍",
        router: "▤", drag: "⋮⋮", trash: "✕", edit: "✎"
    })[name] || "•"
}
