import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Section title with optional detail text and a trailing text action.
RowLayout {
    id: root
    property string title: ""
    property string detail: ""
    property string actionText: ""
    signal actionClicked()
    spacing: Theme.s3

    AppText { text: root.title; variant: "h2"; Layout.alignment: Qt.AlignVCenter }
    AppText {
        visible: root.detail.length > 0
        text: root.detail
        variant: "caption"
        subtle: true
        Layout.alignment: Qt.AlignVCenter
        Layout.topMargin: 2
    }
    Item { Layout.fillWidth: true }
    AppButton {
        visible: root.actionText.length > 0
        text: root.actionText
        variant: "ghost"
        compact: true
        onClicked: root.actionClicked()
    }
}
