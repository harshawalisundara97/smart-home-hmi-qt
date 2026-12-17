import QtCore
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import SmartHomeHMI

ApplicationWindow {
    id: app
    width: 1280
    height: 800
    minimumWidth: 360
    minimumHeight: 600
    visible: true
    title: "Compass Smart Home"
    color: Theme.bg

    // ---- Layout mode ----
    readonly property bool compact: width < Theme.bpCompact
    readonly property bool wide: width >= Theme.bpWide

    // ---- Navigation ----
    property string currentScreen: "dashboard"
    readonly property var navItems: [
        { id: "dashboard", label: "Home",     short: "Home",    icon: "home" },
        { id: "devices",   label: "Devices",  short: "Devices", icon: "grid" },
        { id: "lighting",  label: "Lighting", short: "Lights",  icon: "bulb" },
        { id: "climate",   label: "Climate",  short: "Climate", icon: "thermo" },
        { id: "security",  label: "Security", short: "Security", icon: "shield", badge: HomeStatus.openCount },
        { id: "energy",    label: "Energy",   short: "Energy",  icon: "bolt" },
        { id: "scenes",    label: "Scenes & Automations", short: "Scenes", icon: "sparkles" },
        { id: "settings",  label: "Settings", short: "Settings", icon: "sliders" }
    ]
    readonly property var primaryIds: ["dashboard", "lighting", "climate", "security"]
    readonly property var screenSources: ({
        dashboard: "screens/DashboardScreen.qml",
        devices:   "screens/DevicesScreen.qml",
        lighting:  "screens/LightingScreen.qml",
        climate:   "screens/ClimateScreen.qml",
        security:  "screens/SecurityScreen.qml",
        energy:    "screens/EnergyScreen.qml",
        scenes:    "screens/ScenesScreen.qml",
        settings:  "screens/SettingsScreen.qml"
    })

    function navigateTo(id) {
        if (!screenSources[id]) return
        moreSheet.close()
        if (id === currentScreen && stack.depth > 0) return
        currentScreen = id
        stack.replace(null, screenSources[id])
    }

    // Used by the --capture-plan developer tool (src/ScreenCapture.cpp).
    function applyCaptureState(screen, dark, overlay) {
        drawer.close()
        moreSheet.close()
        Theme.dark = dark
        navigateTo(screen)
        if (overlay === "notifications") drawer.open()
        else if (overlay === "more") moreSheet.open()
        else if (overlay && overlay.length)
            Qt.callLater(() => { const page = stack.currentItem as ScreenPage; if (page) page.openOverlay(overlay) })
    }

    Connections {
        target: UiBus
        function onNavigateRequested(screenId) { app.navigateTo(screenId) }
        function onNotificationsRequested() { drawer.open() }
    }

    // ---- Persisted preferences ----
    readonly property bool capturing: Qt.application.arguments.indexOf("--capture-plan") >= 0
    Settings {
        id: prefs
        category: "appearance"
        property bool dark: true
        property bool reduceMotion: false
        property bool useCelsius: false
    }
    Component.onCompleted: {
        if (capturing) return
        Theme.dark = prefs.dark
        Theme.reduceMotion = prefs.reduceMotion
        Theme.useCelsius = prefs.useCelsius
    }
    Connections {
        target: Theme
        enabled: !app.capturing
        function onDarkChanged() { prefs.dark = Theme.dark }
        function onReduceMotionChanged() { prefs.reduceMotion = Theme.reduceMotion }
        function onUseCelsiusChanged() { prefs.useCelsius = Theme.useCelsius }
    }

    // ---- Shell ----
    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            visible: !app.compact
            Layout.preferredWidth: app.wide ? 248 : 92
            Layout.fillHeight: true
            expanded: app.wide
            items: app.navItems
            currentScreen: app.currentScreen
            onNavigate: (id) => app.navigateTo(id)
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            TopBar {
                Layout.fillWidth: true
                compact: app.compact
                wide: app.wide
                onNotificationsClicked: drawer.open()
            }

            StackView {
                id: stack
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                initialItem: "screens/DashboardScreen.qml"

                replaceEnter: Transition {
                    ParallelAnimation {
                        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durSlow; easing.type: Theme.easeStandard }
                        NumberAnimation { property: "y"; from: Theme.reduceMotion ? 0 : 16; to: 0; duration: Theme.durSlow; easing.type: Theme.easeEmphasized }
                    }
                }
                replaceExit: Transition {
                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durFast; easing.type: Easing.InCubic }
                }
            }

            BottomNav {
                visible: app.compact
                Layout.fillWidth: true
                items: app.navItems.filter(n => app.primaryIds.indexOf(n.id) >= 0)
                currentScreen: app.currentScreen
                moreActive: app.primaryIds.indexOf(app.currentScreen) < 0
                onNavigate: (id) => app.navigateTo(id)
                onMoreRequested: moreSheet.open()
            }
        }
    }

    NotificationDrawer { id: drawer }

    // Phone "More" sheet with the remaining destinations.
    AppDialog {
        id: moreSheet
        title: "More"
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.s3
            rowSpacing: Theme.s3
            Repeater {
                model: app.navItems.filter(n => app.primaryIds.indexOf(n.id) < 0)
                delegate: Card {
                    id: moreItem
                    required property var modelData
                    Layout.fillWidth: true
                    interactive: true
                    active: app.currentScreen === moreItem.modelData.id
                    padding: Theme.s4
                    accessibleName: moreItem.modelData.label
                    onClicked: app.navigateTo(moreItem.modelData.id)
                    ColumnLayout {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        spacing: Theme.s2
                        Icon { name: moreItem.modelData.icon; color: Theme.accent }
                        AppText { text: moreItem.modelData.short; font.weight: Font.DemiBold; Layout.fillWidth: true }
                    }
                }
            }
        }
    }

    ToastHost {
        anchors.fill: parent
        bottomInset: app.compact ? 68 : 0
        z: 100
    }
}
