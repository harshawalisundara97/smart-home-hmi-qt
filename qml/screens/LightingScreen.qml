pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Lighting by room, grouped by floor. Inline brightness; tap for full control.
ScreenPage {
    id: page
    title: "Lighting"
    subtitle: LightingController.activeCount === 0
              ? "All " + HomeStatus.roomCount + " zones are off"
              : LightingController.activeCount + " of " + HomeStatus.roomCount + " zones on"

    function openOverlay(name) {
        if (name.indexOf("light:") === 0) lightDialog.openFor(name.slice(6))
    }

    actions: [
        AppButton {
            text: "All on"
            iconName: "sun"
            enabled: LightingController.activeCount < HomeStatus.roomCount
            onClicked: { LightingController.allOn(); UiBus.toast(LightingController.activeCount + " zones on", "light", "bulb") }
        },
        AppButton {
            text: "All off"
            iconName: "power"
            enabled: LightingController.activeCount > 0
            onClicked: { LightingController.allOff(); UiBus.toast("All lights off", "light", "moon") }
        }
    ]

    readonly property var floors: {
        const out = []
        HomeStatus.roomIds.forEach(id => {
            const f = HomeStatus.roomFloor(id)
            let g = out.find(x => x.floor === f)
            if (!g) { g = { floor: f, rooms: [] }; out.push(g) }
            g.rooms.push(id)
        })
        return out
    }

    Repeater {
        model: page.floors
        delegate: ColumnLayout {
            id: floorGroup
            required property var modelData
            required property int index
            Layout.fillWidth: true
            spacing: Theme.s3

            SectionHeader {
                Layout.fillWidth: true
                title: floorGroup.modelData.floor
                detail: floorGroup.modelData.rooms.filter(id => HomeStatus.room(id).on).length + " on"
            }
            GridLayout {
                Layout.fillWidth: true
                columns: page.columns === 1 ? 1 : page.columns
                columnSpacing: Theme.s4
                rowSpacing: Theme.s4
                Repeater {
                    model: floorGroup.modelData.rooms
                    delegate: Card {
                        id: rc
                        required property string modelData
                        required property int index
                        readonly property var room: HomeStatus.room(modelData)
                        readonly property bool isOn: room.on === true
                        Layout.fillWidth: true
                        revealIndex: floorGroup.index * 3 + index
                        interactive: true
                        active: isOn
                        tone: "light"
                        padding: Theme.s4
                        accessibleName: HomeStatus.roomName(modelData) + (isOn ? ", on" : ", off")
                        onClicked: lightDialog.openFor(modelData)

                        ColumnLayout {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                            spacing: Theme.s3
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.s3
                                Rectangle {
                                    implicitWidth: 40; implicitHeight: 40; radius: 12
                                    color: rc.isOn ? Theme.light : Theme.surfaceHi
                                    Behavior on color { ColorAnimation { duration: Theme.durBase } }
                                    Icon { anchors.centerIn: parent; name: "bulb"; color: rc.isOn ? "#1a1204" : Theme.textSecondary }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    AppText { text: HomeStatus.roomName(rc.modelData); variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                                    AppText {
                                        text: rc.isOn ? rc.room.brightness + "% · " + HomeStatus.warmth(rc.room.colorTemp) + " " + HomeStatus.kelvin(rc.room.colorTemp) + " K" : "Off"
                                        variant: "caption"
                                        color: rc.isOn ? Theme.light : Theme.textTertiary
                                        Layout.fillWidth: true
                                    }
                                }
                                Toggle {
                                    checked: rc.isOn
                                    tone: "light"
                                    accessibleName: HomeStatus.roomName(rc.modelData)
                                    onToggled: (v) => LightingController.setOn(rc.modelData, v)
                                }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.s3
                                Icon { name: "sun"; size: Theme.iconSm; color: Theme.textTertiary }
                                TouchSlider {
                                    Layout.fillWidth: true
                                    from: 0; to: 100
                                    tone: "light"
                                    value: rc.room.brightness || 0
                                    accessibleName: HomeStatus.roomName(rc.modelData) + " brightness"
                                    onMoved: (v) => LightingController.setBrightness(rc.modelData, Math.round(v))
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    LightDialog { id: lightDialog }
}
