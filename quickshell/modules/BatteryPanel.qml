// Battery panel: percentage, state (charging, discharging, ...) and the time
// left or to full, when UPower knows it. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    PopPanel {
        id: win
        required property var modelData
        screen: modelData
        name: "battery"
        cardWidth: Config.px(260)

        PanelHeader { title: "Battery" }

        Txt {
            text: Battery.percent + "%"
            font.pixelSize: Config.px(34)
            font.bold: true
            color: Battery.low ? Theme.red : (Battery.charging ? Theme.green : Theme.text)
        }

        Rectangle {
            width: parent.width
            height: Config.px(6)
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, Battery.fraction))
                height: parent.height
                color: Battery.low ? Theme.red : (Battery.charging ? Theme.green : Theme.accent)
            }
        }

        Txt { text: Battery.stateText }

        Txt {
            visible: Battery.timeText !== ""
            text: (Battery.charging ? "Full in " : "Time left: ") + Battery.timeText
            color: Theme.subtext
        }
    }
}
