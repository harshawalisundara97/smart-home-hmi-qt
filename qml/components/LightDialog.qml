pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Detail control for one lighting zone: power, brightness, colour temperature.
// All values are read back from LightingController.
AppDialog {
    id: root
    property string roomId: ""
    readonly property var room: roomId.length ? HomeStatus.room(roomId) : ({})
    readonly property bool isOn: room.on === true

    function openFor(id) { roomId = id; open() }

    title: HomeStatus.roomName(roomId)
    subtitle: HomeStatus.roomFloor(roomId)

    // Big brightness readout + power
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.s4
        Rectangle {
            implicitWidth: 64; implicitHeight: 64; radius: 20
            color: root.isOn ? Theme.light : Theme.surfaceHi
            Behavior on color { ColorAnimation { duration: Theme.durBase } }
            Icon { anchors.centerIn: parent; name: "bulb"; size: 30; color: root.isOn ? "#1a1204" : Theme.textSecondary }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            AppText {
                text: root.isOn ? (root.room.brightness || 0) + "%" : "Off"
                font.pixelSize: 34
                font.weight: Font.Light
            }
            AppText {
                text: root.isOn ? HomeStatus.warmth(root.room.colorTemp || 0) + " white · " + HomeStatus.kelvin(root.room.colorTemp || 0) + " K" : "Light is off"
                variant: "caption"
                muted: true
            }
        }
        Toggle {
            checked: root.isOn
            tone: "light"
            accessibleName: "Power"
            onToggled: (v) => LightingController.setOn(root.roomId, v)
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.s2
        RowLayout {
            Layout.fillWidth: true
            Icon { name: "sun"; size: Theme.iconSm; color: Theme.textSecondary }
            AppText { text: "Brightness"; variant: "caption"; muted: true; Layout.fillWidth: true }
            AppText { text: (root.room.brightness || 0) + "%"; variant: "caption"; font.weight: Font.DemiBold }
        }
        TouchSlider {
            Layout.fillWidth: true
            from: 0; to: 100
            tone: "light"
            value: root.room.brightness || 0
            accessibleName: "Brightness"
            onMoved: (v) => LightingController.setBrightness(root.roomId, Math.round(v))
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.s2
        opacity: root.isOn ? 1 : 0.45
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        RowLayout {
            Layout.fillWidth: true
            Icon { name: "palette"; size: Theme.iconSm; color: Theme.textSecondary }
            AppText { text: "Colour temperature"; variant: "caption"; muted: true; Layout.fillWidth: true }
            AppText { text: HomeStatus.kelvin(root.room.colorTemp || 0) + " K"; variant: "caption"; font.weight: Font.DemiBold }
        }
        TouchSlider {
            Layout.fillWidth: true
            enabled: root.isOn
            from: 0; to: 100
            temperatureGradient: true
            value: root.room.colorTemp || 0
            accessibleName: "Colour temperature"
            onMoved: (v) => LightingController.setColorTemp(root.roomId, Math.round(v))
        }
        RowLayout {
            Layout.fillWidth: true
            AppText { text: "Warm"; variant: "caption"; subtle: true }
            Item { Layout.fillWidth: true }
            AppText { text: "Cool"; variant: "caption"; subtle: true }
        }
    }

    // Brightness presets
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.s2
        Repeater {
            model: [25, 50, 75, 100]
            AppButton {
                required property int modelData
                Layout.fillWidth: true
                compact: true
                text: modelData + "%"
                variant: root.isOn && root.room.brightness === modelData ? "primary" : "secondary"
                onClicked: LightingController.setBrightness(root.roomId, modelData)
            }
        }
    }
}
