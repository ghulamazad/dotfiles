pragma Singleton
// Which shell surface is open. Only one at a time. The Hyprland keybinding
// reaches the launcher through the IpcHandler in shell.qml.
import QtQuick
import Quickshell

Singleton {
    property bool launcher: false
    property string panel: ""       // clock, bluetooth, wifi, sound or battery

    function closeAll() { launcher = false; panel = ""; }

    function togglePanel(name) {
        const next = panel !== name;
        closeAll();
        if (next) panel = name;
    }

    function toggleLauncher() {
        const next = !launcher;
        closeAll();
        launcher = next;
    }
}
