import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects
import QtQuick.Layouts
import SmartHomeHMI

// Modal dialog. Centred card on wide windows, bottom sheet on compact ones.
Popup {
    id: root
    property string title: ""
    property string subtitle: ""
    property int preferredWidth: 420
    default property alias body: bodyCol.data

    readonly property bool sheet: parent ? parent.width < Theme.bpCompact : false
    parent: Overlay.overlay
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    padding: 0
    width: sheet ? parent.width : Math.min(preferredWidth, parent.width - 32)
    height: Math.min(implicitHeight, parent.height - (sheet ? 24 : 48))
    x: sheet ? 0 : (parent.width - width) / 2
    y: sheet ? parent.height - height : (parent.height - height) / 2

    Overlay.modal: Rectangle {
        color: Theme.scrim
        Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durBase; easing.type: Theme.easeStandard }
            NumberAnimation { property: "scale"; from: root.sheet ? 1 : 0.96; to: 1; duration: Theme.durSlow; easing.type: Theme.easeEmphasized }
            NumberAnimation { property: "y"; from: root.sheet ? root.parent.height : (root.parent.height - root.height) / 2 + 8
                              to: root.sheet ? root.parent.height - root.height : (root.parent.height - root.height) / 2
                              duration: Theme.durSlow; easing.type: Theme.easeEmphasized }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.durFast }
            NumberAnimation { property: "scale"; to: root.sheet ? 1 : 0.98; duration: Theme.durFast }
        }
    }

    background: Item {
        Rectangle {
            id: bg
            anchors.fill: parent
            radius: Theme.radiusXl
            color: Theme.surface
            border.width: 1
            border.color: Theme.borderStrong
            // Square off the bottom corners of a sheet
            Rectangle {
                visible: root.sheet
                anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                height: Theme.radiusXl
                color: Theme.surface
            }
        }
        MultiEffect {
            source: bg
            anchors.fill: bg
            shadowEnabled: true
            shadowColor: Theme.shadow
            shadowBlur: 1.0
            shadowVerticalOffset: 12
            z: -1
        }
    }

    contentItem: Flickable {
        implicitHeight: layout.implicitHeight + Theme.s6 * 2
        contentHeight: layout.implicitHeight + Theme.s6 * 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: layout
            x: Theme.s6
            y: Theme.s6
            width: parent.width - Theme.s6 * 2
            spacing: Theme.s5

            Rectangle {
                visible: root.sheet
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: -Theme.s3
                implicitWidth: 36; implicitHeight: 4; radius: 2
                color: Theme.borderStrong
            }
            RowLayout {
                Layout.fillWidth: true
                visible: root.title.length > 0
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    AppText { text: root.title; variant: "h2"; Layout.fillWidth: true }
                    AppText { visible: root.subtitle.length > 0; text: root.subtitle; variant: "caption"; muted: true; Layout.fillWidth: true }
                }
                IconButton { iconName: "x"; tooltip: "Close"; diameter: 36; onClicked: root.close() }
            }
            ColumnLayout {
                id: bodyCol
                Layout.fillWidth: true
                spacing: Theme.s4
            }
        }
    }
}
