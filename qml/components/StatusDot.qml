import QtQuick
import SmartHomeHMI

// Small status indicator. `pulse` adds a soft expanding halo (used sparingly
// for live states); disabled under reduced motion.
Item {
    id: root
    property string tone: "success"
    property bool pulse: false
    property int dotSize: 8

    implicitWidth: dotSize
    implicitHeight: dotSize

    Rectangle {
        id: halo
        anchors.centerIn: parent
        width: root.dotSize
        height: width
        radius: width / 2
        color: Theme.tone(root.tone)
        opacity: 0
        visible: root.pulse && !Theme.reduceMotion
        SequentialAnimation on scale {
            running: halo.visible
            loops: Animation.Infinite
            NumberAnimation { from: 1; to: 2.6; duration: 1400; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 600 }
        }
        SequentialAnimation on opacity {
            running: halo.visible
            loops: Animation.Infinite
            NumberAnimation { from: 0.45; to: 0; duration: 1400; easing.type: Easing.OutCubic }
            PauseAnimation { duration: 600 }
        }
    }
    Rectangle {
        anchors.centerIn: parent
        width: root.dotSize
        height: width
        radius: width / 2
        color: Theme.tone(root.tone)
        Behavior on color { ColorAnimation { duration: Theme.durBase } }
    }
}
