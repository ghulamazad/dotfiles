// Power menu, a popup in the centre of the screen. UNTESTED at runtime.
//   lock      Config.lockCommand (hyprlock, see nixos/lock.nix)
//   suspend   systemctl suspend
//   log out   ends your login session (loginctl terminate-user), which stops Hyprland
//   reboot / power off   systemctl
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
        name: "power"
        align: "middle"
        cardWidth: Theme.s(460)
        focusItem: view

        function run(key) {
            UIState.closeAll();
            switch (key) {
            case "lock": Quickshell.execDetached(Config.lockCommand); break;
            case "suspend": Quickshell.execDetached(["systemctl", "suspend"]); break;
            case "logout": Quickshell.execDetached(["sh", "-c", "loginctl terminate-user \"$USER\""]); break;
            case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); break;
            case "poweroff": Quickshell.execDetached(["systemctl", "poweroff"]); break;
            }
        }

        PowerView {
            id: view
            width: parent.width
            onChosen: key => win.run(key)
            onCloseRequested: win.closeRequested()
        }
    }
}
