pragma Singleton
// Which surface is open. Only one at a time. Keybindings reach it through the
// IpcHandlers in shell.qml.
import QtQuick
import Quickshell

Singleton {
    property bool launcher: false
    property string panel: ""       // calendar, bluetooth, wifi, sound or battery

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
