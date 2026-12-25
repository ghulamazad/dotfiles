//@ pragma IconTheme Papirus-Dark
// Entry point of the Quickshell shell: wallpaper, top bar, the dropdown panels
// (calendar, Bluetooth, Wi-Fi, sound, battery, power, notification history,
// system monitor, focus timer), the pairing dialog, the
// application launcher and notification popups.
// Hyprland does all window management. If this process crashes, Hyprland keeps
// running and the user service restarts the shell.
//
// Layers:   themes/ and config/   tokens and your settings
//           components/           small visual parts, no system access
//           views/                whole screens as pure views (data in, signals out)
//           services/             state: audio, battery, Bluetooth, notifications
//           modules/              the Quickshell windows that connect views to services
//
// The IconTheme line above has to stay above the first import.
import Quickshell
import Quickshell.Io
import qs.modules
import qs.services

ShellRoot {
    Wallpaper {}
    Bar {}
    Launcher {}
    CalendarPanel {}
    BluetoothPanel {}
    PairingDialog {}
    WifiPanel {}
    SoundPanel {}
    BatteryPanel {}
    PowerPanel {}
    HistoryPanel {}
    SystemPanel {}
    FocusPanel {}
    Notifications {}

    // `qs ipc call <target> <function>` is how Hyprland keybindings reach the
    // shell. The names must match hyprland/bindings.lua.
    IpcHandler {
        target: "launcher"
        function toggle(): void { UIState.toggleLauncher(); }
    }
    IpcHandler {
        target: "panel"
        function toggle(name: string): void { UIState.togglePanel(name); }
        function close(): void { UIState.closeAll(); }
    }
    IpcHandler {
        target: "focus"
        function toggle(): void { Focus.toggle(); }
        function reset(): void { Focus.reset(); }
    }
    IpcHandler {
        target: "notifications"
        function toggleDnd(): void { Notifs.dnd = !Notifs.dnd; }
    }
    IpcHandler {
        target: "tray"
        function toggle(): void { UIState.toggleTray(); }
    }
}
