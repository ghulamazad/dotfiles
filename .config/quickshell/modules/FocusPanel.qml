// Focus timer dropdown. The timer itself lives in services/Focus.qml and keeps
// running when this panel is closed. UNTESTED at runtime.
import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "focus"
        cardWidth: Theme.s(360)
        focusItem: view

        FocusView {
            id: view
            width: parent.width
            phase: Focus.phase
            running: Focus.running
            clockText: Focus.clockText
            fraction: Focus.total > 0 ? 1 - Focus.remaining / Focus.total : 0
            completed: Focus.completed
            focusMinutes: Config.focusMinutes
            breakMinutes: Config.breakMinutes
            onToggled: Focus.toggle()
            onResetRequested: Focus.reset()
            onSkipRequested: Focus.skip()
            onCloseRequested: win.closeRequested()
        }
    }
}
