pragma Singleton
// Screen brightness through brightnessctl (already installed for the keys).
// Reads once when asked (panel opens) and sets at most ~15 times a second.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property real level: 0.5            // 0 to 1

    function refresh() { if (!reader.running) reader.running = true; }

    function set(value) {
        level = Math.max(0.01, Math.min(1, value));
        sender.restart();
    }

    // `brightnessctl -m` prints: device,class,current,percent%,max
    function parse(text) {
        const f = text.trim().split("\n")[0].split(",");
        const pct = f.length >= 5 ? parseInt(f[3]) : NaN;
        available = !isNaN(pct);
        if (available) level = pct / 100;
    }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer {
        id: sender
        interval: 70
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(root.level * 100) + "%"])
    }

    Component.onCompleted: refresh()
}
