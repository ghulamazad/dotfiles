// Notification history dropdown. UNTESTED at runtime.
import QtQuick
import Quickshell
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "history"
        cardWidth: Theme.s(400)
        focusItem: view

        onOpenChanged: if (open) Notifs.markRead()

        HistoryView {
            id: view
            width: parent.width
            items: Notifs.history
            quiet: Notifs.dnd
            onQuietToggled: Notifs.dnd = !Notifs.dnd
            onRemoved: id => Notifs.remove(id)
            onCleared: Notifs.clearHistory()
            onCloseRequested: win.closeRequested()
        }
    }
}
