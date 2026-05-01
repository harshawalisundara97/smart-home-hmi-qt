import QtQuick
import SmartHomeHMI

Rectangle {
    id: root
    property string tone: "ok"  // ok | warn | danger | accent | mute
    property bool pulse: false
    property int dotSize: 8

    width: dotSize; height: dotSize; radius: dotSize / 2

    color: tone === "ok"     ? Theme.ok
        : tone === "warn"   ? Theme.warn
        : tone === "danger" ? Theme.danger
        : tone === "accent" ? Theme.accent
        : Theme.textDim

    SequentialAnimation on opacity {
        running: root.pulse
        loops: Animation.Infinite
        NumberAnimation { from: 1.0; to: 0.4; duration: 800; easing.type: Easing.InOutQuad }
        NumberAnimation { from: 0.4; to: 1.0; duration: 800; easing.type: Easing.InOutQuad }
    }
}
