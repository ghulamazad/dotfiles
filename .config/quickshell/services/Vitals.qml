pragma Singleton
// The numbers shown in the top bar: CPU use, RAM use and free disk space of
// the disk. Two tiny shell commands: /proc every 3 s, df every 30 s.
// (The system panel keeps its own, richer sampling while it is open.)
// UNTESTED at runtime.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real cpu: 0                // 0 to 1
    property real memUsed: 0            // GiB
    property real memTotal: 0           // GiB
    property real diskFree: -1          // GiB, -1 while unknown. /home and /nix share one pool.
    property var prev: null             // { total, idle } of the last sample

    readonly property string cpuText: Math.round(cpu * 100) + "%"
    readonly property string ramText: memTotal > 0 ? memUsed.toFixed(1) + "G" : ""
    readonly property string diskText: sizeText(diskFree)
    readonly property bool cpuHot: cpu > 0.85
    readonly property bool ramHot: memTotal > 0 && memUsed / memTotal > 0.85
    readonly property bool diskLow: diskFree >= 0 && diskFree < 10

    function sizeText(gib) {
        if (gib < 0) return "";
        if (gib >= 1024) return (gib / 1024).toFixed(1) + "T";
        return (gib >= 100 ? Math.round(gib) : gib.toFixed(1)) + "G";
    }

    // Text from `head -n1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo`.
    function parseStat(text) {
        let memT = 0, memA = 0;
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
        }
        if (memT > 0) {
            memTotal = memT / 1048576;
            memUsed = (memT - memA) / 1048576;
        }
    }

    // Text from `df -P -B1 /home | tail -n +2`. Column 4 is the available
    // space in bytes.
    function parseDf(text) {
        const lines = text.split("\n").filter(l => l.trim() !== "");
        const v = lines.length > 0 ? parseFloat(lines[0].trim().split(/\s+/)[3]) : NaN;
        diskFree = isNaN(v) ? -1 : v / 1073741824;
    }

    Process {
        id: statSample
        command: ["sh", "-c", "head -n1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo"]
        stdout: StdioCollector { onStreamFinished: root.parseStat(text) }
    }
    Process {
        id: dfSample
        command: ["sh", "-c", "df -P -B1 /home 2>/dev/null | tail -n +2"]
        stdout: StdioCollector { onStreamFinished: root.parseDf(text) }
    }

    Timer {
        interval: 3000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!statSample.running) statSample.running = true
    }
    Timer {
        interval: 30000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!dfSample.running) dfSample.running = true
    }
}
