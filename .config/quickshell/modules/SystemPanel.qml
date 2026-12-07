// System monitor dropdown. Data comes from services/SystemStats.qml, which only
// samples while this panel is open. UNTESTED at runtime.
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
        name: "system"
        cardWidth: Theme.s(360)
        focusItem: view

        SystemView {
            id: view
            width: parent.width
            cpu: SystemStats.cpu
            memUsed: SystemStats.memUsed
            memTotal: SystemStats.memTotal
            temp: SystemStats.temp
            load: SystemStats.load
            busiest: SystemStats.busiest
            onCloseRequested: win.closeRequested()
        }
    }
}
