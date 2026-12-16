pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import SmartHomeHMI

// Scenes (one-tap presets) and automation rules.
ScreenPage {
    id: page
    title: "Scenes & Automations"
    subtitle: "Active scene: " + SceneManager.currentScene

    readonly property int enabledCount: SceneManager.automations.filter(a => a.enabled).length

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Scenes"; detail: SceneManager.scenes.length + " presets" }
        GridLayout {
            Layout.fillWidth: true
            columns: page.columns === 1 ? 2 : page.columns
            columnSpacing: Theme.s4
            rowSpacing: Theme.s4
            Repeater {
                model: SceneManager.scenes
                delegate: Card {
                    id: sc
                    required property var modelData
                    required property int index
                    readonly property bool isActive: SceneManager.currentScene === modelData.name
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    revealIndex: index
                    interactive: true
                    active: isActive
                    padding: Theme.s4
                    accessibleName: "Scene " + modelData.name
                    onClicked: HomeStatus.activateScene(modelData)
                    ColumnLayout {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        spacing: Theme.s3
                        RowLayout {
                            Layout.fillWidth: true
                            Rectangle {
                                implicitWidth: 44; implicitHeight: 44; radius: 14
                                color: sc.isActive ? Theme.accent : Theme.surfaceHi
                                Behavior on color { ColorAnimation { duration: Theme.durBase } }
                                Icon { anchors.centerIn: parent; name: sc.modelData.icon; color: sc.isActive ? Theme.textOnAccent : Theme.textSecondary }
                            }
                            Item { Layout.fillWidth: true }
                            Chip { visible: sc.isActive; text: "Active"; tone: "accent"; dot: true }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            AppText { text: sc.modelData.name; variant: "h3"; font.weight: Font.DemiBold; Layout.fillWidth: true }
                            AppText {
                                text: sc.modelData.description || ""
                                variant: "caption"; muted: true
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: Theme.s3
        SectionHeader { Layout.fillWidth: true; title: "Automations"; detail: page.enabledCount + " of " + SceneManager.automations.length + " active" }
        Card {
            Layout.fillWidth: true
            padding: 0
            revealIndex: 6
            ColumnLayout {
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                spacing: 0
                Repeater {
                    model: SceneManager.automations
                    delegate: Item {
                        id: rule
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        implicitHeight: 72
                        Rectangle {
                            visible: rule.index > 0
                            anchors.left: parent.left; anchors.right: parent.right
                            anchors.leftMargin: Theme.s5
                            height: 1
                            color: Theme.border
                        }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.s5
                            anchors.rightMargin: Theme.s5
                            spacing: Theme.s4
                            opacity: rule.modelData.enabled ? 1 : 0.55
                            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
                            Rectangle {
                                implicitWidth: 36; implicitHeight: 36; radius: 18
                                color: rule.modelData.enabled ? Theme.accentSoft : Theme.surfaceHi
                                Icon {
                                    anchors.centerIn: parent
                                    size: 18
                                    color: rule.modelData.enabled ? Theme.accent : Theme.textTertiary
                                    name: /\d\d:\d\d|sunset/i.test(rule.modelData.trig) ? "clock"
                                        : /motion/i.test(rule.modelData.trig) ? "activity"
                                        : /door/i.test(rule.modelData.trig) ? "door"
                                        : /temp/i.test(rule.modelData.trig) ? "thermo"
                                        : /storm/i.test(rule.modelData.trig) ? "wind" : "sparkles"
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                AppText { text: "When " + rule.modelData.trig; font.weight: Font.Medium; Layout.fillWidth: true }
                                AppText { text: rule.modelData.then; variant: "caption"; muted: true; Layout.fillWidth: true }
                            }
                            Toggle {
                                checked: rule.modelData.enabled
                                accessibleName: "Automation " + rule.modelData.trig
                                onToggled: (v) => {
                                    SceneManager.setAutomationEnabled(rule.index, v)
                                    UiBus.toast((SceneManager.automations[rule.index].enabled ? "Enabled: " : "Paused: ") + rule.modelData.trig, "accent", v ? "check" : "power")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
