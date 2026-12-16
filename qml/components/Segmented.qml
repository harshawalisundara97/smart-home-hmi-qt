pragma ComponentBehavior: Bound
import QtQuick
import SmartHomeHMI

// Segmented control with a sliding selection indicator.
// options: [{ value, label, icon? }]
Rectangle {
    id: root
    property var options: []
    property string currentValue: ""
    property bool fill: false             // stretch segments to the control width
    property string tone: "accent"
    signal selected(string value)

    readonly property int currentIndex: {
        for (let i = 0; i < options.length; ++i)
            if (options[i].value === currentValue) return i
        return -1
    }

    implicitHeight: 40
    implicitWidth: row.implicitWidth + 8
    radius: Theme.radiusMd
    color: Theme.surfaceSunk
    border.width: 1
    border.color: Theme.border

    Rectangle {
        id: indicator
        readonly property Item target: root.currentIndex >= 0 ? rep.itemAt(root.currentIndex) : null
        visible: target !== null
        x: target ? row.x + target.x : 0
        y: 4
        width: target ? target.width : 0
        height: parent.height - 8
        radius: Theme.radiusSm
        color: Theme.surfaceHi
        border.width: 1
        border.color: Theme.borderStrong
        Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeEmphasized } }
        Behavior on width { NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeEmphasized } }
    }

    Row {
        id: row
        x: 4
        y: 4
        height: parent.height - 8
        Repeater {
            id: rep
            model: root.options
            delegate: Item {
                id: seg
                required property var modelData
                required property int index
                readonly property bool active: root.currentIndex === index
                height: row.height
                width: root.fill ? (root.width - 8) / Math.max(1, root.options.length)
                                 : segRow.implicitWidth + 28
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.label
                Accessible.checked: active
                Keys.onSpacePressed: root.selected(modelData.value)

                Row {
                    id: segRow
                    anchors.centerIn: parent
                    spacing: 6
                    Icon {
                        visible: !!seg.modelData.icon
                        anchors.verticalCenter: parent.verticalCenter
                        name: seg.modelData.icon || ""
                        size: Theme.iconSm
                        color: seg.active ? Theme.tone(root.tone) : Theme.textSecondary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: seg.modelData.label
                        color: seg.active ? Theme.text : Theme.textSecondary
                        font.family: Theme.font
                        font.pixelSize: Theme.fsCaption + 1
                        font.weight: seg.active ? Font.DemiBold : Font.Medium
                        Behavior on color { ColorAnimation { duration: Theme.durBase } }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: Theme.radiusSm
                    color: "transparent"
                    border.width: seg.activeFocus ? 2 : 0
                    border.color: Theme.accent
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selected(seg.modelData.value)
                }
            }
        }
    }
}
