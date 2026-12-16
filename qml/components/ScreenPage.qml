import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import SmartHomeHMI

// Scrollable screen scaffold: title/subtitle header with trailing actions and
// a responsive body column. `columns` (1–3) tells content how wide it can go.
Flickable {
    id: page
    property string title: ""
    property string subtitle: ""
    property string eyebrow: ""
    default property alias body: bodyCol.data
    property alias actions: actionsRow.data

    // Screens override this to open a named overlay (used by the capture tool).
    function openOverlay(name) {}

    readonly property real pagePadding: width < Theme.bpCompact ? Theme.s4 : Theme.s8
    readonly property real contentW: Math.min(width - pagePadding * 2, 1360)
    readonly property bool compact: contentW < 640
    readonly property int columns: contentW >= 1000 ? 3 : contentW >= 640 ? 2 : 1

    contentWidth: width
    contentHeight: col.implicitHeight + pagePadding * 2 + Theme.s8
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

    ColumnLayout {
        id: col
        x: (page.width - width) / 2
        y: page.pagePadding
        width: page.contentW
        spacing: Theme.s6

        GridLayout {
            Layout.fillWidth: true
            columns: page.compact ? 1 : 2
            columnSpacing: Theme.s4
            rowSpacing: Theme.s3
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4
                AppText { visible: page.eyebrow.length > 0; text: page.eyebrow; variant: "overline"; subtle: true }
                AppText { text: page.title; variant: "h1"; Layout.fillWidth: true; font.pixelSize: page.compact ? 24 : 28 }
                AppText {
                    visible: page.subtitle.length > 0
                    text: page.subtitle
                    muted: true
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                }
            }
            RowLayout {
                id: actionsRow
                spacing: Theme.s2
                Layout.alignment: page.compact ? Qt.AlignLeft : (Qt.AlignRight | Qt.AlignVCenter)
            }
        }

        ColumnLayout {
            id: bodyCol
            Layout.fillWidth: true
            spacing: Theme.s6
        }
    }
}
