pragma Singleton
// Monitors and screen brightness for the Display panel. Runs only while the
// panel is open. Monitors come from `hyprctl monitors -j`; brightness from
// `brightnessctl` (package brightnessctl). Changes go through bin/display.sh.
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

Singleton {
    id: root

    readonly property bool active: UIState.panel === "display"

    property var monitors: []              // [{ name, description, width, height, x, y, scale, refresh, modes, focused }]
    property real brightness: 0            // 0 to 1
    property bool brightnessAvailable: false
    property string error: ""

    // "1920x1080@60.05Hz" -> { w, h, r, mode: "1920x1080@60.05" }
    function parseMode(s) {
        const m = /^(\d+)x(\d+)@([\d.]+)Hz$/.exec(s);
        return m ? { w: parseInt(m[1]), h: parseInt(m[2]), r: parseFloat(m[3]), mode: m[1] + "x" + m[2] + "@" + m[3] } : null;
    }

    function parseMonitors(text) {
        let data = [];
        try { data = JSON.parse(text); } catch (e) { error = "Could not read monitors."; return; }
        error = "";
        monitors = data.map(m => ({
            name: m.name,
            description: m.description || m.name,
            width: m.width, height: m.height, x: m.x, y: m.y,
            scale: m.scale,
            refresh: m.refreshRate,
            modes: (m.availableModes || []).map(parseMode).filter(x => x !== null),
            focused: m.focused === true
        }));
    }

    function parseBrightness(text) {
        // brightnessctl -m: "device,class,current,percent%,max"
        const f = text.trim().split("\n")[0].split(",");
        const cur = parseFloat(f[2]), max = parseFloat(f[4]);
        if (f.length >= 5 && max > 0) {
            brightnessAvailable = true;
            if (!setTimer.running) brightness = cur / max;
        } else {
            brightnessAvailable = false;
        }
    }

    function refresh() {
        if (!monProc.running) monProc.running = true;
        if (!briProc.running) briProc.running = true;
    }

    // Mode is "WxH@R" (without "Hz"). Position stays where it is now.
    function apply(mon, mode, scale) {
        Quickshell.execDetached([Config.scriptsDir + "/display.sh", "apply", mon.name, mode, String(scale), mon.x + "x" + mon.y]);
        refreshTimer.restart();
    }

    function setBrightness(v) {
        brightness = Math.max(0.05, Math.min(1, v));   // never fully dark
        setTimer.restart();
    }

    onActiveChanged: if (active) refresh()

    Process {
        id: monProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { onStreamFinished: root.parseMonitors(text) }
    }

    Process {
        id: briProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector { onStreamFinished: root.parseBrightness(text) }
        onExited: (code, status) => { if (code !== 0) root.brightnessAvailable = false; }
    }

    // Wait for a short pause in dragging before running brightnessctl.
    Timer {
        id: setTimer
        interval: 120
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(root.brightness * 100) + "%"])
    }

    // Re-read after Hyprland has applied a change.
    Timer {
        id: refreshTimer
        interval: 700
        onTriggered: root.refresh()
    }
}
