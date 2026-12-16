pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Phone navigation bar. Primary destinations plus a "More" sheet.
Rectangle {
    id: root
    property var items: []                 // primary items (max 4)
    property string currentScreen: "dashboard"
    property bool moreActive: false
    signal navigate(string id)
    signal moreRequested()

    implicitHeight: 68
    color: Theme.surface
    Rectangle { width: parent.width; height: 1; color: Theme.border }

    readonly property var allItems: items.concat([{ id: "__more", label: "More", icon: "more" }])
    readonly property int currentIndex: {
        for (let i = 0; i < items.length; ++i) if (items[i].id === currentScreen) return i
        return moreActive ? items.length : -1
    }

    Rectangle {
        id: pill
        visible: root.currentIndex >= 0
        readonly property real slot: root.width / root.allItems.length
        implicitWidth: 56; implicitHeight: 30; radius: 15
        y: 8
        x: root.currentIndex * slot + (slot - width) / 2
        color: Theme.accentSoft
        Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeEmphasized } }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0
        Repeater {
            model: root.allItems
            delegate: Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool active: root.currentIndex === index
                Layout.fillWidth: true
                Layout.fillHeight: true
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.label
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 13
                    spacing: 6
                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: tab.modelData.icon
                        color: tab.active ? Theme.accent : Theme.textSecondary
                    }
                    AppText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tab.modelData.label
                        font.pixelSize: 11
                        font.weight: tab.active ? Font.DemiBold : Font.Medium
                        color: tab.active ? Theme.text : Theme.textTertiary
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: tab.modelData.id === "__more" ? root.moreRequested() : root.navigate(tab.modelData.id)
                }
            }
        }
    }
}
