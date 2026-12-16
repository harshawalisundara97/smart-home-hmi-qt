pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Bar chart with animated bars, a highlighted peak and sparse x labels.
// labels: array of strings (same length as points) — only some are drawn.
Item {
    id: root
    property var points: []
    property var labels: []
    property string unit: ""
    property color barColor: Theme.accent
    property int highlightIndex: -1
    implicitHeight: 200

    readonly property real maxValue: points.length ? Math.max.apply(null, points) : 1
    readonly property int labelEvery: Math.max(1, Math.ceil(points.length / Math.max(1, Math.floor(width / 48))))
    property int hovered: -1

    // Grid lines
    Repeater {
        model: 3
        Rectangle {
            required property int index
            x: 0
            width: root.width
            height: 1
            y: (bars.height) * (index / 3)
            color: Theme.border
        }
    }

    Row {
        id: bars
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: axis.top
        anchors.bottomMargin: 6
        spacing: root.points.length > 24 ? 3 : 6
        Repeater {
            id: barRep
            model: root.points.length
            delegate: Item {
                id: barItem
                required property int index
                readonly property real v: root.points[index] || 0
                readonly property bool emphasized: index === root.highlightIndex || index === root.hovered
                width: (bars.width - bars.spacing * (root.points.length - 1)) / Math.max(1, root.points.length)
                height: bars.height
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    radius: Math.min(4, width / 2)
                    height: Math.max(2, (barItem.v / (root.maxValue || 1)) * parent.height * 0.92)
                    color: root.barColor
                    opacity: barItem.emphasized ? 1 : 0.45
                    Behavior on height { NumberAnimation { duration: Theme.durSlow; easing.type: Theme.easeEmphasized } }
                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: root.hovered = barItem.index
                    onExited: if (root.hovered === barItem.index) root.hovered = -1
                    onClicked: root.hovered = barItem.index
                }
            }
        }
    }

    // Tooltip for hovered bar
    Rectangle {
        visible: root.hovered >= 0
        readonly property Item bar: root.hovered >= 0 ? barRep.itemAt(root.hovered) : null
        x: bar ? Math.max(0, Math.min(root.width - width, bar.x + bar.width / 2 - width / 2)) : 0
        y: -4
        width: tipText.implicitWidth + 16
        height: 26
        radius: 8
        color: Theme.surfaceHi
        border.width: 1
        border.color: Theme.borderStrong
        Text {
            id: tipText
            anchors.centerIn: parent
            text: root.hovered >= 0 ? ((root.labels[root.hovered] || "") + "  " + (root.points[root.hovered] || 0).toFixed(1) + " " + root.unit) : ""
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fsCaption
            font.weight: Font.DemiBold
        }
    }

    Item {
        id: axis
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 16
        Repeater {
            model: root.points.length
            Text {
                required property int index
                visible: index % root.labelEvery === 0
                readonly property Item bar: barRep.count > index ? barRep.itemAt(index) : null
                x: bar ? bar.x + bar.width / 2 - implicitWidth / 2 : 0
                text: root.labels[index] || ""
                color: Theme.textTertiary
                font.family: Theme.font
                font.pixelSize: 10
            }
        }
    }
}
