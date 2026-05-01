pragma Singleton
import QtQuick

QtObject {
    // ---- Surfaces ----
    readonly property color bgBase:  "#0a1019"
    readonly property color bgElev1: "#0f1722"
    readonly property color bgElev2: "#15202e"
    readonly property color bgElev3: "#1c2a3a"
    readonly property color bgInset: "#060a10"

    // ---- Strokes ----
    readonly property color strokeSubtle: Qt.rgba(0.47, 0.71, 0.86, 0.08)
    readonly property color stroke:       Qt.rgba(0.47, 0.71, 0.86, 0.14)
    readonly property color strokeStrong: Qt.rgba(0.47, 0.71, 0.86, 0.24)

    // ---- Text ----
    readonly property color textHi:   "#e6f1ff"
    readonly property color textBase: "#b8c8db"
    readonly property color textMute: "#6c7e94"
    readonly property color textDim:  "#4a5868"

    // ---- Accent / status ----
    readonly property color accent:   "#22d3c5"
    readonly property color accentHi: "#5beadd"
    readonly property color accentDim:"#0e9b91"
    readonly property color accentBg: Qt.rgba(0.13, 0.83, 0.77, 0.08)
    readonly property color accentBgHi: Qt.rgba(0.13, 0.83, 0.77, 0.16)

    readonly property color warn:    "#f5b441"
    readonly property color warnBg:  Qt.rgba(0.96, 0.71, 0.25, 0.10)
    readonly property color danger:  "#ff5d6c"
    readonly property color ok:      "#5dd97a"

    // ---- Type ----
    readonly property string fontDisplay: "Rajdhani"
    readonly property string fontBody:    "Source Sans 3"
    readonly property string fontMono:    "JetBrains Mono"

    // ---- Sizes ----
    readonly property int touchMin: 44
    readonly property int radius:   4
    readonly property int radiusSm: 2
    readonly property int radiusLg: 6
    readonly property int padPanel: 16
    readonly property int gapSm:    8
    readonly property int gapMd:    12
    readonly property int gapLg:    16
}
