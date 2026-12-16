pragma Singleton
import QtQuick

// Design tokens for the whole app. Every colour, size and duration used by
// components and screens comes from here, so dark/light theming, reduced
// motion and the temperature unit switch in one place.
QtObject {
    id: t

    // ---- Preferences (Settings screen) ----
    property bool dark: true
    property bool reduceMotion: false
    property bool useCelsius: false

    // ---- Surfaces ----
    readonly property color bg:          dark ? "#0d0f13" : "#f3f4f6"
    readonly property color surface:     dark ? "#15181e" : "#ffffff"
    readonly property color surfaceAlt:  dark ? "#1b1f26" : "#f6f7f9"
    readonly property color surfaceHi:   dark ? "#232831" : "#eceef2"
    readonly property color surfaceSunk: dark ? "#101217" : "#e9ebef"
    readonly property color scrim:       dark ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(0.06, 0.09, 0.16, 0.32)

    // ---- Strokes ----
    readonly property color border:       dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0.06, 0.09, 0.16, 0.08)
    readonly property color borderStrong: dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0.06, 0.09, 0.16, 0.16)

    // ---- Text ----
    readonly property color text:          dark ? "#f2f4f7" : "#111827"
    readonly property color textSecondary: dark ? "#a2abb8" : "#4b5563"
    readonly property color textTertiary:  dark ? "#6c7583" : "#8a93a1"
    readonly property color textOnAccent:  dark ? "#06231f" : "#ffffff"

    // ---- Brand accent ----
    readonly property color accent:     dark ? "#3fd9c5" : "#0e9e8e"
    readonly property color accentSoft: dark ? Qt.rgba(0.25, 0.85, 0.77, 0.12) : Qt.rgba(0.05, 0.62, 0.56, 0.10)

    // ---- Semantic / category colours ----
    readonly property color light:     dark ? "#f6c35b" : "#d18f0f"   // lighting
    readonly property color lightSoft: dark ? Qt.rgba(0.96, 0.76, 0.36, 0.14) : Qt.rgba(0.82, 0.56, 0.06, 0.12)
    readonly property color cool:      dark ? "#6aa8ff" : "#2f6fdb"   // cooling
    readonly property color coolSoft:  dark ? Qt.rgba(0.42, 0.66, 1, 0.14) : Qt.rgba(0.18, 0.44, 0.86, 0.10)
    readonly property color heat:      dark ? "#ff9157" : "#d9622b"   // heating
    readonly property color heatSoft:  dark ? Qt.rgba(1, 0.57, 0.34, 0.14) : Qt.rgba(0.85, 0.38, 0.17, 0.10)
    readonly property color success:     dark ? "#4fd88a" : "#15934f"
    readonly property color successSoft: dark ? Qt.rgba(0.31, 0.85, 0.54, 0.13) : Qt.rgba(0.08, 0.58, 0.31, 0.10)
    readonly property color warning:     dark ? "#f5b544" : "#b7791f"
    readonly property color warningSoft: dark ? Qt.rgba(0.96, 0.71, 0.27, 0.14) : Qt.rgba(0.72, 0.47, 0.12, 0.12)
    readonly property color danger:      dark ? "#ff6b6b" : "#d93c3c"
    readonly property color dangerSoft:  dark ? Qt.rgba(1, 0.42, 0.42, 0.14) : Qt.rgba(0.85, 0.24, 0.24, 0.10)

    function withAlpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    function tone(name) {
        switch (name) {
        case "accent":  return accent
        case "light":   return light
        case "cool":    return cool
        case "heat":    return heat
        case "success": case "ok": return success
        case "warning": case "warn": return warning
        case "danger":  return danger
        default:        return textTertiary
        }
    }
    function toneSoft(name) {
        switch (name) {
        case "accent":  return accentSoft
        case "light":   return lightSoft
        case "cool":    return coolSoft
        case "heat":    return heatSoft
        case "success": case "ok": return successSoft
        case "warning": case "warn": return warningSoft
        case "danger":  return dangerSoft
        default:        return surfaceHi
        }
    }

    // ---- Typography ----
    // System UI font (SF Pro on macOS, Segoe UI on Windows, etc.).
    readonly property string font: Qt.application.font.family
    readonly property int fsDisplay: 44
    readonly property int fsH1: 26
    readonly property int fsH2: 19
    readonly property int fsH3: 15
    readonly property int fsBody: 14
    readonly property int fsCaption: 12
    readonly property int fsOverline: 11

    // ---- Spacing (4 pt grid) ----
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 20
    readonly property int s6: 24
    readonly property int s8: 32

    // ---- Radius ----
    readonly property int radiusSm: 8
    readonly property int radiusMd: 12
    readonly property int radiusLg: 16
    readonly property int radiusXl: 22

    // ---- Icon sizes ----
    readonly property int iconSm: 16
    readonly property int iconMd: 20
    readonly property int iconLg: 24

    // ---- Touch target ----
    readonly property int touchMin: 44

    // ---- Elevation (overlays only; cards are flat with a hairline) ----
    readonly property color shadow: dark ? Qt.rgba(0, 0, 0, 0.6) : Qt.rgba(0.06, 0.09, 0.16, 0.18)

    // ---- Motion ----
    readonly property int durFast: reduceMotion ? 0 : 120
    readonly property int durBase: reduceMotion ? 0 : 220
    readonly property int durSlow: reduceMotion ? 0 : 360
    readonly property int easeStandard: Easing.OutCubic
    readonly property int easeEmphasized: Easing.OutQuint

    // ---- Breakpoints (window width) ----
    readonly property int bpCompact: 720
    readonly property int bpWide: 1100

    // ---- Units ----
    function temp(f) { return useCelsius ? (f - 32) * 5 / 9 : f }
    function tempText(f, decimals) { return temp(f).toFixed(decimals === undefined ? 0 : decimals) + "°" }
    readonly property string tempUnit: useCelsius ? "°C" : "°F"
}
