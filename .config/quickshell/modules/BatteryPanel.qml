// Battery dropdown. UNTESTED at runtime.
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
        name: "battery"
        cardWidth: Theme.s(280)
        focusItem: view

        BatteryView {
            id: view
            width: parent.width
            percent: Battery.percent
            fraction: Battery.fraction
            stateText: Battery.stateText
            timeText: Battery.timeText
            charging: Battery.charging
            low: Battery.low
            onCloseRequested: win.closeRequested()
        }
    }
}
