//@ pragma IconTheme Papirus-Dark
// Entry point of the Quickshell shell. It shows only what you asked for:
//   the wallpaper, a top bar (workspaces, clock and calendar, Bluetooth,
//   Wi-Fi, volume, battery),
//   the application launcher, and notification popups.
// Hyprland does all window management. If this process crashes, Hyprland keeps
// running and the user service restarts the shell (see modules/desktop/quickshell.nix).
//
// The IconTheme line above has to stay above the first import. Without it,
// Quickshell takes its icon theme from the Qt platform theme, which a plain
// NixOS + Hyprland session does not set, so application icons would be missing.
import Quickshell
import Quickshell.Io
import qs.launcher
import qs.modules
import qs.notifications
import qs.services

ShellRoot {
    Wallpaper {}
    Bar {}
    Launcher {}
    ClockPanel {}
    BluetoothPanel {}
    PairingDialog {}
    WifiPanel {}
    SoundPanel {}
    BatteryPanel {}
    NotificationPopups {}

    // `qs ipc call launcher toggle` is how the SUPER+Space binding in
    // hyprland/bindings.lua reaches the shell. The names must match that file.
    IpcHandler {
        target: "launcher"
        function toggle(): void { UIState.toggleLauncher(); }
    }
}
