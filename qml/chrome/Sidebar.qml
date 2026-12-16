pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Desktop sidebar (expanded, with labels) or tablet rail (icons only).
// The selection highlight slides between items.
Rectangle {
    id: root
    property var items: []
    property string currentScreen: "dashboard"
    property bool expanded: true
    signal navigate(string id)

    color: Theme.surface
    Behavior on color { ColorAnimation { duration: Theme.durBase } }
    Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Theme.border }

    readonly property int itemHeight: expanded ? 44 : 56
    readonly property int currentIndex: {
        for (let i = 0; i < items.length; ++i) if (items[i].id === currentScreen) return i
        return -1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: Theme.s5
        anchors.bottomMargin: Theme.s5
        spacing: Theme.s6

        // Brand
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root.expanded ? Theme.s5 : 0
            spacing: Theme.s3
            Item { visible: !root.expanded; Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 36; implicitHeight: 36; radius: 11
                color: Theme.accent
                Icon { anchors.centerIn: parent; name: "home"; size: 20; strokeWidth: 2.2; color: Theme.textOnAccent }
            }
            ColumnLayout {
                visible: root.expanded
                spacing: 0
                AppText { text: "SmartHome"; variant: "h3"; font.weight: Font.Bold }
                AppText { text: "Control center"; variant: "caption"; subtle: true }
            }
            Item { Layout.fillWidth: true }
        }

        // Nav list
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Rectangle {
                id: highlight
                visible: root.currentIndex >= 0
                x: Theme.s3
                width: parent.width - Theme.s3 * 2
                height: root.itemHeight
                y: root.currentIndex * (root.itemHeight + 4)
                radius: Theme.radiusMd
                color: Theme.accentSoft
                Behavior on y { NumberAnimation { duration: Theme.durBase; easing.type: Theme.easeEmphasized } }
                Rectangle {
                    visible: root.expanded
                    x: -Theme.s3 + 1
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 3; implicitHeight: 20; radius: 2
                    color: Theme.accent
                }
            }

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 4
                Repeater {
                    model: root.items
                    delegate: Item {
                        id: navItem
                        required property var modelData
                        required property int index
                        readonly property bool active: root.currentIndex === index
                        width: parent.width
                        height: root.itemHeight
                        activeFocusOnTab: true
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.label
                        Accessible.selected: active
                        Keys.onReturnPressed: root.navigate(modelData.id)
                        Keys.onSpacePressed: root.navigate(modelData.id)

                        Rectangle {
                            x: Theme.s3
                            width: parent.width - Theme.s3 * 2
                            height: parent.height
                            radius: Theme.radiusMd
                            color: mouse.containsMouse && !navItem.active ? Theme.surfaceAlt : "transparent"
                            border.width: navItem.activeFocus ? 2 : 0
                            border.color: Theme.accent
                        }

                        RowLayout {
                            visible: root.expanded
                            anchors.fill: parent
                            anchors.leftMargin: Theme.s3 + Theme.s4
                            anchors.rightMargin: Theme.s3 + Theme.s3
                            spacing: Theme.s3
                            Icon {
                                name: navItem.modelData.icon
                                color: navItem.active ? Theme.accent : Theme.textSecondary
                            }
                            AppText {
                                Layout.fillWidth: true
                                text: navItem.modelData.label
                                color: navItem.active ? Theme.text : Theme.textSecondary
                                font.weight: navItem.active ? Font.DemiBold : Font.Medium
                            }
                            Rectangle {
                                visible: (navItem.modelData.badge || 0) > 0
                                implicitWidth: 20; implicitHeight: 20; radius: 10
                                color: Theme.warningSoft
                                AppText { anchors.centerIn: parent; text: navItem.modelData.badge || 0; variant: "caption"; color: Theme.warning; font.weight: Font.Bold }
                            }
                        }
                        Column {
                            visible: !root.expanded
                            anchors.centerIn: parent
                            spacing: 4
                            Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                name: navItem.modelData.icon
                                color: navItem.active ? Theme.accent : Theme.textSecondary
                            }
                            AppText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: navItem.modelData.short || navItem.modelData.label
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                color: navItem.active ? Theme.text : Theme.textTertiary
                            }
                        }
                        MouseArea {
                            id: mouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.navigate(navItem.modelData.id)
                        }
                    }
                }
            }
        }

        // Footer: live security state (real controller value)
        Rectangle {
            visible: root.expanded
            Layout.fillWidth: true
            Layout.leftMargin: Theme.s3
            Layout.rightMargin: Theme.s3
            implicitHeight: footRow.implicitHeight + Theme.s3 * 2
            radius: Theme.radiusMd
            color: Theme.surfaceAlt
            border.width: 1
            border.color: Theme.border
            RowLayout {
                id: footRow
                anchors.fill: parent
                anchors.margins: Theme.s3
                spacing: Theme.s3
                Icon {
                    name: SecurityController.armed ? "shieldCheck" : "shieldOff"
                    color: SecurityController.armed ? Theme.success : Theme.warning
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0
                    AppText { text: SecurityController.armed ? "Armed · Stay" : "Disarmed"; variant: "caption"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                    AppText {
                        text: HomeStatus.openCount > 0 ? HomeStatus.openCount + " open " + (HomeStatus.openCount === 1 ? "sensor" : "sensors") : "All sensors closed"
                        variant: "caption"
                        color: HomeStatus.openCount > 0 ? Theme.warning : Theme.textTertiary
                        Layout.fillWidth: true
                    }
                }
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.navigate("security") }
        }
    }
}
