pragma Singleton
import QtQuick
import QtQml.Models
import SmartHomeHMI

// Read-only view-model derived from the C++ controllers: room names, sensor
// summaries and formatted values shared by several screens. It never invents
// state — everything here is computed from controller properties.
QtObject {
    id: hs

    // ---- Rooms (LightingController keys → display metadata) ----
    readonly property var roomMeta: ({
        lr:  { name: "Living Room", floor: "Ground floor" },
        kt:  { name: "Kitchen",     floor: "Ground floor" },
        dn:  { name: "Dining Room", floor: "Ground floor" },
        ha:  { name: "Hallway",     floor: "Ground floor" },
        br1: { name: "Bedroom",     floor: "Upper floor" },
        br2: { name: "Guest Room",  floor: "Upper floor" },
        bt:  { name: "Bathroom",    floor: "Upper floor" },
        gr:  { name: "Garage",      floor: "Outbuilding" }
    })
    readonly property var roomOrder: ["lr", "kt", "dn", "ha", "br1", "br2", "bt", "gr"]
    readonly property var roomIds: roomOrder.filter(id => LightingController.rooms[id] !== undefined)

    function roomName(id) { return roomMeta[id] ? roomMeta[id].name : id.toUpperCase() }
    function roomFloor(id) { return roomMeta[id] ? roomMeta[id].floor : "" }
    function room(id) { return LightingController.rooms[id] || ({ on: false, brightness: 0, colorTemp: 50 }) }
    // LightingController stores colour temperature as 0–100 (warm → cool).
    function kelvin(ct) { return Math.round((2700 + ct * 38) / 100) * 100 }
    function warmth(ct) { return ct < 35 ? "Warm" : ct < 65 ? "Neutral" : "Cool" }
    readonly property int roomCount: roomIds.length

    // ---- Climate ----
    function modeLabel(m) {
        return m === "cool" ? "Cooling" : m === "heat" ? "Heating" : m === "fan" ? "Fan only" : "Off"
    }
    function modeTone(m) { return m === "cool" ? "cool" : m === "heat" ? "heat" : m === "fan" ? "accent" : "mute" }
    function modeIcon(m) { return m === "cool" ? "snow" : m === "heat" ? "flame" : m === "fan" ? "fan" : "power" }
    readonly property string climateSummary: {
        const m = ClimateController.mode
        if (m === "off") return "System off"
        const d = ClimateController.targetTemp - ClimateController.currentTemp
        if (m === "fan") return "Circulating air"
        if (Math.abs(d) < 0.5) return "Holding at target"
        return (m === "cool" ? "Cooling to " : "Heating to ") + Theme.tempText(ClimateController.targetTemp)
    }

    // ---- Security sensors ----
    property var openSensors: []
    property int doorCount: 0
    property int windowCount: 0
    readonly property int openCount: openSensors.length
    readonly property int sensorCount: doorCount + windowCount

    property Instantiator sensorWatcher: Instantiator {
        model: SecurityController.sensors
        delegate: QtObject {
            required property string name
            required property string zone
            required property string type
            required property bool open
            onOpenChanged: hs.recomputeSensors()
        }
        onObjectAdded: hs.recomputeSensors()
        onObjectRemoved: hs.recomputeSensors()
    }

    function recomputeSensors() {
        const out = []
        let doors = 0, windows = 0
        for (let i = 0; i < sensorWatcher.count; ++i) {
            const s = sensorWatcher.objectAt(i)
            if (!s) continue
            if (s.type === "door") doors++; else windows++
            if (s.open) out.push({ name: s.name, zone: s.zone, type: s.type })
        }
        doorCount = doors
        windowCount = windows
        openSensors = out
    }

    // ---- Security events: newest first ----
    readonly property var recentEvents: SecurityController.eventLog.slice().reverse()

    function eventIcon(text) {
        const t = (text || "").toLowerCase()
        if (t.indexOf("motion") >= 0) return "activity"
        if (t.indexOf("unlock") >= 0) return "unlock"
        if (t.indexOf("door") >= 0) return "door"
        if (t.indexOf("disarm") >= 0) return "shieldOff"
        if (t.indexOf("arm") >= 0) return "shieldCheck"
        return "info"
    }

    // ---- Notification count: real alerts only (open doors/windows) ----
    readonly property int alertCount: openCount

    // ---- Scenes ----
    function activateScene(scene) {
        SceneManager.currentScene = scene.name
        if (scene.preset && scene.preset.length > 0)
            LightingController.applyScene(scene.preset)
        // Report what actually happened, read back from the controllers.
        if (SceneManager.currentScene === scene.name)
            UiBus.toast(scene.name + " activated", "accent", "sparkles")
        else
            UiBus.toast("Couldn't activate " + scene.name, "danger", "alert")
    }

    // ---- Energy ----
    readonly property real netPower: EnergyMonitor.solarProduction - EnergyMonitor.currentDraw
    readonly property real dayTotalKWh: {
        if (EnergyMonitor.range !== "day") return -1
        let s = 0
        const h = EnergyMonitor.history
        for (let i = 0; i < h.length; ++i) s += h[i]
        return s
    }

    // ---- Greeting ----
    function greeting(d) {
        const h = d.getHours()
        return h < 5 ? "Good night" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }
}
