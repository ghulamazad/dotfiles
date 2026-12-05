// The only panel: a flat top bar, one per monitor.
//   left:   logo (opens the launcher), workspaces
//   center: weekday, date and time (click for the calendar)
//   right:  Bluetooth, Wi-Fi, volume (each opens a small dropdown)
//
// Exclusion mode stays Auto: with three anchors Quickshell reserves exactly the
// bar's height, so Hyprland tiles below it.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services
import qs.themes
import qs.widgets

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: Config.barHeight
        color: Theme.bg
        WlrLayershell.namespace: "qs-bar"

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Config.px(4)

            BarButton {
                onClicked: UIState.toggleLauncher()
                Txt { text: Icons.nixos; font.pixelSize: Config.px(15); color: Theme.accent }
            }
            Workspaces {}
        }

        Clock { anchors.centerIn: parent }

        Indicators {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
