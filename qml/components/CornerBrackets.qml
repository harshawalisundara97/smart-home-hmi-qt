import QtQuick
import SmartHomeHMI

Item {
    id: root
    property color color: Theme.accent
    property int armLength: 10
    property real strokeWidth: 1.5

    Rectangle { x: 0; y: 0; width: root.armLength; height: root.strokeWidth; color: root.color }
    Rectangle { x: 0; y: 0; width: root.strokeWidth; height: root.armLength; color: root.color }

    Rectangle { x: root.width - root.armLength; y: 0; width: root.armLength; height: root.strokeWidth; color: root.color }
    Rectangle { x: root.width - root.strokeWidth; y: 0; width: root.strokeWidth; height: root.armLength; color: root.color }

    Rectangle { x: 0; y: root.height - root.strokeWidth; width: root.armLength; height: root.strokeWidth; color: root.color }
    Rectangle { x: 0; y: root.height - root.armLength; width: root.strokeWidth; height: root.armLength; color: root.color }

    Rectangle { x: root.width - root.armLength; y: root.height - root.strokeWidth; width: root.armLength; height: root.strokeWidth; color: root.color }
    Rectangle { x: root.width - root.strokeWidth; y: root.height - root.armLength; width: root.strokeWidth; height: root.armLength; color: root.color }
}
