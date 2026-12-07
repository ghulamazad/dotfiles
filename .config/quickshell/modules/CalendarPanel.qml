// Calendar dropdown under the clock. UNTESTED at runtime.
import QtQuick
import Quickshell
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "calendar"
        align: "center"
        cardWidth: Theme.s(330)
        focusItem: view

        SystemClock { id: clock; precision: SystemClock.Minutes }

        onOpenChanged: if (open) view.reset()

        CalendarView {
            id: view
            width: parent.width
            today: clock.date
            onCloseRequested: win.closeRequested()
        }
    }
}
