pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// 4-digit PIN entry with shake feedback on error. Emits `submitted(pin)`
// when four digits are entered; the owner calls `fail()` if it was rejected.
ColumnLayout {
    id: root
    property string entry: ""
    property bool error: false
    signal submitted(string pin)

    function reset() { entry = ""; error = false }
    function fail() { error = true; entry = ""; shake.restart() }
    function press(k) {
        if (k === "del") { entry = entry.slice(0, -1); error = false; return }
        if (entry.length >= 4) return
        error = false
        entry += k
        if (entry.length === 4) submitTimer.restart()
    }
    // Short pause so the fourth dot is seen filled before validating.
    Timer { id: submitTimer; interval: Theme.reduceMotion ? 0 : 160; onTriggered: root.submitted(root.entry) }

    spacing: Theme.s5
    focus: true
    Keys.onPressed: (e) => {
        if (e.key >= Qt.Key_0 && e.key <= Qt.Key_9) { press(String(e.key - Qt.Key_0)); e.accepted = true }
        else if (e.key === Qt.Key_Backspace) { press("del"); e.accepted = true }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: 52
        Row {
            id: dots
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            spacing: 18
            transform: Translate { id: shakeX }
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    readonly property bool filled: index < root.entry.length
                    implicitWidth: 14; implicitHeight: 14; radius: 7
                    color: root.error ? Theme.danger : (filled ? Theme.text : "transparent")
                    border.width: 2
                    border.color: root.error ? Theme.danger : (filled ? Theme.text : Theme.borderStrong)
                    scale: filled ? 1 : 0.85
                    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutBack } }
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
            }
        }
        AppText {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            text: root.error ? "Incorrect PIN. Try again." : "Enter your 4-digit PIN"
            variant: "caption"
            color: root.error ? Theme.danger : Theme.textTertiary
        }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: shakeX; property: "x"; to: -10; duration: Theme.reduceMotion ? 0 : 50 }
            NumberAnimation { target: shakeX; property: "x"; to: 10;  duration: Theme.reduceMotion ? 0 : 70 }
            NumberAnimation { target: shakeX; property: "x"; to: -6;  duration: Theme.reduceMotion ? 0 : 60 }
            NumberAnimation { target: shakeX; property: "x"; to: 0;   duration: Theme.reduceMotion ? 0 : 50 }
        }
    }

    GridLayout {
        Layout.alignment: Qt.AlignHCenter
        columns: 3
        columnSpacing: Theme.s4
        rowSpacing: Theme.s3
        Repeater {
            model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "del"]
            delegate: Item {
                id: key
                required property string modelData
                implicitWidth: 68
                implicitHeight: 56
                Rectangle {
                    anchors.fill: parent
                    visible: key.modelData !== ""
                    radius: Theme.radiusMd
                    color: keyArea.pressed ? Theme.surfaceHi : (key.modelData === "del" ? "transparent" : Theme.surfaceAlt)
                    border.width: key.modelData === "del" ? 0 : 1
                    border.color: Theme.border
                    scale: keyArea.pressed ? 0.94 : 1
                    Behavior on scale { NumberAnimation { duration: Theme.durFast } }
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                    AppText {
                        visible: key.modelData !== "del"
                        anchors.centerIn: parent
                        text: key.modelData
                        font.pixelSize: 22
                        font.weight: Font.Medium
                    }
                    Icon {
                        visible: key.modelData === "del"
                        anchors.centerIn: parent
                        name: "backspace"
                        color: Theme.textSecondary
                    }
                }
                MouseArea {
                    id: keyArea
                    anchors.fill: parent
                    enabled: key.modelData !== ""
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.press(key.modelData)
                }
                Accessible.role: Accessible.Button
                Accessible.name: key.modelData === "del" ? "Delete" : key.modelData
            }
        }
    }
}
