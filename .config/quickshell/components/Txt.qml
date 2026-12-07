// Text with the shell's font and a role (size and colour together).
//   role: body (default) | dim | mute | caption | small | title | heading | display
import QtQuick
import qs.config
import qs.themes

Text {
    property string role: "body"

    color: role === "dim" ? Theme.textDim
         : (role === "mute" || role === "caption") ? Theme.textMute
         : Theme.text
    font.pixelSize: role === "caption" ? Theme.fsCaption
        : role === "small" ? Theme.fsSmall
        : role === "title" ? Theme.fsTitle
        : role === "heading" ? Theme.fsHeading
        : role === "display" ? Theme.fsDisplay
        : Theme.fsBody
    font.family: Config.uiFont
    font.weight: (role === "title" || role === "heading") ? Font.DemiBold
        : role === "display" ? Font.Light : Font.Normal
    font.letterSpacing: role === "caption" ? 0.6 : 0
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
