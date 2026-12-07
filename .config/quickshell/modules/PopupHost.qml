// One dropdown of the bar: a full-screen click-to-close layer holding a
// PanelCard. Every bar panel is this with a view inside, so all of them open,
// close, animate and take keyboard focus the same way.
//   name:      which UIState.panel value opens it
//   align:     "right" (under the right-hand icons) | "center" (under the clock)
//   focusItem: the view that receives the keyboard when the panel opens
import QtQuick
import qs.components
import qs.services
import qs.themes

Overlay {
    id: win

    property string name: ""
    property string align: "right"
    property int cardWidth: Theme.s(360)
    property Item focusItem: null
    default property alias body: card.content

    open: UIState.panel === name
    layerNamespace: "qs-panel"
    onCloseRequested: UIState.closeAll()
    onShown: if (focusItem) focusItem.forceActiveFocus()

    PanelCard {
        id: card
        progress: win.progress
        align: win.align
        cardWidth: win.cardWidth
        topOffset: Theme.barSpace
    }
}
