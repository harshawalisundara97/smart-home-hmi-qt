pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import SmartHomeHMI

// Stack of transient confirmations ("Scene activated", "Incorrect PIN").
// Listens to UiBus.toastRequested; each toast slides in and auto-dismisses.
Item {
    id: root
    property real bottomInset: 0

    ListModel { id: toasts }
    property int nextId: 0

    Connections {
        target: UiBus
        function onToastRequested(message, tone, iconName) {
            // Collapse duplicates fired in quick succession (e.g. slider drags).
            for (let i = 0; i < toasts.count; ++i)
                if (toasts.get(i).message === message) toasts.remove(i)
            toasts.append({ tid: root.nextId++, message: message, tone: tone, iconName: iconName })
            if (toasts.count > 3) toasts.remove(0)
        }
    }

    ListView {
        id: list
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.bottomInset + Theme.s5
        width: Math.min(420, parent.width - 32)
        height: contentHeight
        interactive: false
        spacing: Theme.s2
        model: toasts
        verticalLayoutDirection: ListView.BottomToTop

        add: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durBase }
                NumberAnimation { property: "scale"; from: 0.92; to: 1; duration: Theme.durSlow; easing.type: Theme.easeEmphasized }
            }
        }
        remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: Theme.durBase } }
        displaced: Transition { NumberAnimation { properties: "y"; duration: Theme.durBase; easing.type: Theme.easeStandard } }

        delegate: Item {
            id: toast
            required property int tid
            required property string message
            required property string tone
            required property string iconName
            width: ListView.view.width
            height: 52

            Timer {
                running: true
                interval: 2800
                onTriggered: {
                    for (let i = 0; i < toasts.count; ++i)
                        if (toasts.get(i).tid === toast.tid) { toasts.remove(i); break }
                }
            }
            Rectangle {
                id: pill
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width, row.implicitWidth + 36)
                height: parent.height
                radius: height / 2
                color: Theme.dark ? "#262b34" : "#1f2430"
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.08)
                Row {
                    id: row
                    anchors.centerIn: parent
                    spacing: 10
                    Rectangle {
                        implicitWidth: 26; implicitHeight: 26; radius: 13
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.withAlpha(Theme.tone(toast.tone), 0.2)
                        Icon { anchors.centerIn: parent; name: toast.iconName; size: 15; color: Theme.tone(toast.tone) }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: toast.message
                        color: "#f2f4f7"
                        font.family: Theme.font
                        font.pixelSize: Theme.fsBody
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                        width: Math.min(implicitWidth, list.width - 90)
                    }
                }
            }
            MultiEffect {
                source: pill; anchors.fill: pill; z: -1
                shadowEnabled: true; shadowColor: Theme.shadow; shadowBlur: 0.8; shadowVerticalOffset: 6
            }
            Accessible.role: Accessible.AlertMessage
            Accessible.name: toast.message
        }
    }
}
