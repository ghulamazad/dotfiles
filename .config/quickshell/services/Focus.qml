pragma Singleton
// Focus timer: work for Config.focusMinutes, then a break of Config.breakMinutes.
//   * The break starts by itself when focus ends; the next focus block waits for
//     you to press start (so you decide when the break is really over).
//   * While focus runs, normal notifications are held back (Notifs.quiet).
//   * The end of each block is announced with notify-send, which goes to our own
//     notification popups. The end of focus is critical, so it stays until closed.
// The clock uses timestamps, so it stays right even if the shell is busy.
// The timer ticks once a second and only while it runs. UNTESTED at runtime.
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root

    property string phase: "focus"          // "focus" or "break"
    property bool running: false
    property int remaining: Config.focusMinutes * 60     // seconds
    property double endsAt: 0
    property int completed: 0               // focus blocks finished since the shell started

    readonly property int total: (phase === "focus" ? Config.focusMinutes : Config.breakMinutes) * 60
    readonly property bool quiet: running && phase === "focus"
    readonly property string clockText: {
        const m = Math.floor(remaining / 60), s = remaining % 60;
        return (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
    }

    function start() { endsAt = Date.now() + remaining * 1000; running = true; }
    function pause() { remaining = Math.max(0, Math.round((endsAt - Date.now()) / 1000)); running = false; }
    function toggle() { if (running) pause(); else start(); }
    function reset() { running = false; phase = "focus"; remaining = total; }

    // Jump to the other phase without announcing it.
    function skip() {
        const wasRunning = running;
        running = false;
        phase = phase === "focus" ? "break" : "focus";
        remaining = total;
        if (wasRunning) start();
    }

    function notify(urgency, title, body) {
        Quickshell.execDetached(["notify-send", "-a", "Focus", "-u", urgency, "-t", "0", title, body]);
    }

    function finish() {
        running = false;
        if (phase === "focus") {
            completed += 1;
            phase = "break";
            remaining = total;
            start();                // quiet is false from here, so the notice shows
            notify("critical", "Break time", "Focus block done. Stand up, drink water, rest your eyes for " + Config.breakMinutes + " minutes.");
        } else {
            notify("normal", "Break over", "Press SUPER+ALT+SHIFT+F to start the next focus block.");
            phase = "focus";
            remaining = total;
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running
        onTriggered: {
            const left = Math.round((root.endsAt - Date.now()) / 1000);
            if (left <= 0) root.finish();
            else root.remaining = left;
        }
    }
}
