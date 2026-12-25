// A popup card: solid surface, padding, and a short slide + fade on entry.
// Place it inside an Overlay. It sizes itself to its content and never gets
// wider than the screen (so it still fits on a small display).
//   align: "right" | "center" | "left"  (which bar edge it hangs from)
//          "middle"  a floating popup in the centre of the screen (square flat card, like the rest)
import QtQuick
import qs.themes

Surface {
    id: root

    property real progress: 1
    property string align: "right"
    property int cardWidth: Theme.s(380)
    // Positioned by the Overlay: y of the top edge. Used by the launcher
    // (centred, higher up) as well as by bar panels (right under the bar).
    property real topOffset: 0
    default property alias content: col.data

    readonly property int maxWidth: parent ? parent.width - Theme.gap * 2 : cardWidth
    width: Math.min(cardWidth, maxWidth)
    height: Math.min(col.implicitHeight + Theme.sp3 * 2, parent ? parent.height - topOffset - Theme.gap : 9999)
    readonly property bool floating: align === "middle"
    x: align === "center" || floating ? (parent.width - width) / 2
     : align === "left" ? Theme.gap
     : parent.width - width - Theme.gap
    y: (floating ? (parent.height - height) / 2 : topOffset) + (1 - progress) * -Theme.s(8)
    opacity: progress
    clip: true
    transformOrigin: Item.Top

    // Hangs from the bar: square on top, and square on the side that touches
    // the screen edge.
    radius: Theme.rLg
    topLeftRadius: 0
    topRightRadius: 0
    bottomLeftRadius: align === "left" ? 0 : Theme.rLg
    bottomRightRadius: align === "right" ? 0 : Theme.rLg

    // Clicks on the card must not reach the Overlay's click-to-close area.
    MouseArea { anchors.fill: parent }

    Column {
        id: col
        x: Theme.sp3
        y: Theme.sp3
        width: parent.width - Theme.sp3 * 2
        spacing: Theme.sp2
    }
}
