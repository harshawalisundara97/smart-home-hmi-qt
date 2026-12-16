import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Friendly placeholder for empty lists.
ColumnLayout {
    id: root
    property string iconName: "check"
    property string title: ""
    property string message: ""
    property string tone: "success"
    spacing: Theme.s2

    Rectangle {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 48; implicitHeight: 48; radius: 24
        color: Theme.toneSoft(root.tone)
        Icon { anchors.centerIn: parent; name: root.iconName; color: Theme.tone(root.tone) }
    }
    AppText { Layout.alignment: Qt.AlignHCenter; text: root.title; variant: "h3"; Layout.topMargin: Theme.s1 }
    AppText {
        Layout.alignment: Qt.AlignHCenter
        Layout.maximumWidth: 320
        text: root.message
        variant: "caption"
        muted: true
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
    }
}
