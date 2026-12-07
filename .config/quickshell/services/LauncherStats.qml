pragma Singleton
// How often each application was launched, kept in
// $XDG_STATE_HOME/quickshell/launcher.json (default ~/.local/state/quickshell).
// The launcher uses it to put your usual apps first. UNTESTED at runtime.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var counts: ({})

    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/quickshell"

    function count(id) { return counts[id] || 0; }

    function bump(id) {
        const next = Object.assign({}, counts);
        next[id] = (next[id] || 0) + 1;
        counts = next;
        // The folder is made at start-up; writing replaces the file atomically.
        file.setText(JSON.stringify(next));
    }

    FileView {
        id: file
        path: root.dir + "/launcher.json"
        printErrors: false
        onLoaded: {
            try { root.counts = JSON.parse(text()); } catch (e) { root.counts = ({}); }
        }
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", dir])
}
