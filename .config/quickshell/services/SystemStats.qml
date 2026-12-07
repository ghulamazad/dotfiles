pragma Singleton
// CPU, memory, temperature, load and the busiest processes. Reads /proc and
// /sys with one short shell command, once every 1.5 s, and ONLY while the
// system panel is open (`active`). Nothing runs in the background otherwise.
// UNTESTED at runtime.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: UIState.panel === "system"

    property real cpu: 0                // 0 to 1
    property real memUsed: 0            // GiB
    property real memTotal: 0           // GiB
    property real temp: -1              // degrees C, -1 when unknown
    property string load: ""
    property var busiest: []                // [{ name, cpu }]

    property var prev: null             // { total, idle } from the last sample

    readonly property string script:
        "head -n1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; cat /proc/loadavg; " +
        "for z in /sys/class/thermal/thermal_zone*; do echo \"T $(cat $z/type 2>/dev/null) $(cat $z/temp 2>/dev/null)\"; done; " +
        "ps -eo comm=,pcpu= --sort=-pcpu | head -n 7 | sed 's/^/P /'"

    function parse(text) {
        let temps = [], pkg = -1, memT = 0, memA = 0;
        const busy = [];
        for (const line of text.split("\n")) {
            if (line.startsWith("cpu ")) {
                const n = line.trim().split(/\s+/).slice(1, 9).map(Number);
                const total = n.reduce((a, b) => a + b, 0);
                const idle = n[3] + (n[4] || 0);
                if (prev !== null && total > prev.total)
                    cpu = Math.max(0, Math.min(1, 1 - (idle - prev.idle) / (total - prev.total)));
                prev = { total: total, idle: idle };
            } else if (line.startsWith("MemTotal:")) memT = parseInt(line.split(/\s+/)[1]);
            else if (line.startsWith("MemAvailable:")) memA = parseInt(line.split(/\s+/)[1]);
            else if (/^[0-9.]+ [0-9.]+ [0-9.]+ /.test(line)) load = line.split(" ").slice(0, 3).join("  ");
            else if (line.startsWith("T ")) {
                const parts = line.split(" ");
                const value = parseInt(parts[parts.length - 1]) / 1000;
                if (!isNaN(value) && value > 0) {
                    temps.push(value);
                    if (parts[1] === "x86_pkg_temp") pkg = value;
                }
            } else if (line.startsWith("P ")) {
                const parts = line.slice(2).trim().split(/\s+/);
                const usage = parseFloat(parts.pop());
                const name = parts.join(" ");
                if (!["ps", "sh", "head", "sed", "grep", "cat"].includes(name) && !isNaN(usage))
                    busy.push({ name: name, cpu: usage });
            }
        }
        memTotal = memT / 1048576;
        memUsed = (memT - memA) / 1048576;
        temp = pkg >= 0 ? pkg : (temps.length > 0 ? Math.max.apply(null, temps) : -1);
        root.busiest = busy.slice(0, 3);
    }

    onActiveChanged: { prev = null; if (active) sample.running = true; }

    Process {
        id: sample
        command: ["sh", "-c", root.script]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer {
        interval: 1500
        repeat: true
        running: root.active
        onTriggered: if (!sample.running) sample.running = true
    }
}
