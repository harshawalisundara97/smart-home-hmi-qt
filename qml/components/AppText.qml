import QtQuick
import SmartHomeHMI

// Text with the app's type scale. `variant`: display | h1 | h2 | h3 | body |
// caption | overline. `muted`/`subtle` pick secondary/tertiary colours.
Text {
    property string variant: "body"
    property bool muted: false
    property bool subtle: false

    font.family: Theme.font
    font.pixelSize: variant === "display"  ? Theme.fsDisplay
                  : variant === "h1"       ? Theme.fsH1
                  : variant === "h2"       ? Theme.fsH2
                  : variant === "h3"       ? Theme.fsH3
                  : variant === "caption"  ? Theme.fsCaption
                  : variant === "overline" ? Theme.fsOverline
                  : Theme.fsBody
    font.weight: variant === "display" ? Font.Light
               : (variant === "h1" || variant === "h2") ? Font.DemiBold
               : (variant === "h3" || variant === "overline") ? Font.Medium
               : Font.Normal
    font.letterSpacing: variant === "overline" ? 0.8 : (variant === "display" ? -1 : 0)
    font.capitalization: variant === "overline" ? Font.AllUppercase : Font.MixedCase
    color: subtle ? Theme.textTertiary : (muted ? Theme.textSecondary : Theme.text)
    elide: Text.ElideRight
    textFormat: Text.PlainText

    Behavior on color { ColorAnimation { duration: Theme.durBase } }
}
