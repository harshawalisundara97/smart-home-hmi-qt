import QtQuick
import SmartHomeHMI

// Base surface. Flat with a hairline border; optional tint for "on" states,
// hover/press feedback when interactive, and a one-shot entrance animation.
// Put a single layout child in it (anchored left/right/top); the card sizes to it.
Rectangle {
    id: root
    property bool interactive: false
    property bool active: false            // "on" / selected state
    property string tone: "accent"         // tint used when active
    property int padding: Theme.s5
    property int revealIndex: 0            // stagger order for the entrance
    property string accessibleName: ""
    default property alias content: inner.data
    signal clicked()

    readonly property bool hovered: hover.hovered
    readonly property bool pressed: tap.pressed

    implicitHeight: (inner.children.length > 0 ? inner.children[0].implicitHeight : 0) + padding * 2
    radius: Theme.radiusLg
    color: active ? Theme.toneSoft(tone)
         : (interactive && hovered ? Theme.surfaceAlt : Theme.surface)
    border.width: 1
    border.color: activeFocus ? Theme.accent
                : active ? Theme.withAlpha(Theme.tone(tone), 0.35)
                : Theme.border

    Behavior on color { ColorAnimation { duration: Theme.durBase; easing.type: Theme.easeStandard } }
    Behavior on border.color { ColorAnimation { duration: Theme.durBase } }

    scale: interactive && pressed ? 0.985 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Theme.easeStandard } }

    activeFocusOnTab: interactive
    Accessible.role: interactive ? Accessible.Button : Accessible.Grouping
    Accessible.name: accessibleName
    Accessible.onPressAction: if (interactive) root.clicked()
    Keys.onPressed: (e) => {
        if (interactive && (e.key === Qt.Key_Space || e.key === Qt.Key_Return || e.key === Qt.Key_Enter)) {
            root.clicked(); e.accepted = true
        }
    }

    HoverHandler { id: hover; enabled: root.interactive; cursorShape: Qt.PointingHandCursor }
    // Under the content so nested controls get input first.
    MouseArea {
        id: tap
        anchors.fill: parent
        enabled: root.interactive
        onClicked: root.clicked()
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }

    // Entrance: fade + rise, staggered by revealIndex.
    opacity: 0
    transform: Translate { id: shift; y: Theme.reduceMotion ? 0 : 10 }
    Component.onCompleted: reveal.start()
    ParallelAnimation {
        id: reveal
        SequentialAnimation {
            PauseAnimation { duration: Theme.reduceMotion ? 0 : Math.min(root.revealIndex, 10) * 35 }
            ParallelAnimation {
                NumberAnimation { target: root; property: "opacity"; to: 1; duration: Theme.durSlow; easing.type: Theme.easeStandard }
                NumberAnimation { target: shift; property: "y"; to: 0; duration: Theme.durSlow; easing.type: Theme.easeEmphasized }
            }
        }
    }
}
