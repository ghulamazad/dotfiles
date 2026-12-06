pragma Singleton
// Bluetooth pairing questions. Runs `qs-bt-agent` (nixos/bt-agent.py), which
// registers with BlueZ as the pairing agent and talks to this file through
// stdin and stdout, one line per message. modules/PairingDialog.qml shows the
// question. Quickshell owns the process: when Quickshell exits, the agent exits.
//
// The agent only runs while the Bluetooth panel is open (and Bluetooth is on),
// or while a question is still on screen. At other times nothing runs, so a
// pairing started by another device while the panel is closed is not handled.
// UNTESTED against real devices.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

Singleton {
    id: root

    // The question on screen, or null. Fields: id, kind, address, name, passkey.
    //   kind: confirm, authorize, service, pin, passkey, display
    property var request: null
    property bool ready: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool wanted: (UIState.panel === "bluetooth" && adapter !== null && adapter.enabled)
        || request !== null || lingering
    // Keeps the agent alive for a few seconds after an answer, so BlueZ gets it
    // even if the panel was closed in the meantime.
    property bool lingering: false
    // Set after an unexpected exit; cleared by the retry timer. Keeps the
    // `running` binding below intact (assigning running would break it).
    property bool backoff: false

    function deviceName(address) {
        const d = Array.from(Bluetooth.devices.values).find(x => x.address === address);
        return d && d.name !== "" ? d.name : address;
    }

    function code(value) {
        return ("000000" + value).slice(-6);
    }

    function handle(line) {
        let msg;
        try { msg = JSON.parse(line); } catch (e) { return; }

        if (msg.kind === "ready") { ready = true; return; }
        if (msg.kind === "cancel") { request = null; return; }

        request = {
            id: msg.id === undefined ? -1 : msg.id,
            kind: msg.kind,
            address: msg.address,
            name: deviceName(msg.address),
            passkey: msg.passkey === undefined ? "" : String(msg.passkey)
        };
        if (msg.kind === "display") displayTimer.restart();
    }

    // accepted: yes or no. value: text for pin and passkey requests.
    function answer(accepted, value) {
        const r = request;
        if (r !== null && r.id >= 0) {          // "display" needs no answer
            if (!accepted) proc.write(r.id + " no\n");
            else if (value !== undefined && value !== "") proc.write(r.id + " value " + value + "\n");
            else proc.write(r.id + " yes\n");
            lingering = true;
            lingerTimer.restart();
        }
        request = null;
    }

    // A displayed code has no end signal; drop it after a minute.
    Timer {
        id: displayTimer
        interval: 60000
        onTriggered: if (root.request !== null && root.request.kind === "display") root.request = null
    }

    Process {
        id: proc
        command: ["qs-bt-agent"]
        running: root.wanted && !root.backoff
        stdinEnabled: true
        stdout: SplitParser {
            onRead: data => root.handle(data)
        }
        stderr: SplitParser {
            onRead: data => console.warn("bt-agent:", data)
        }
        // Normal stop (panel closed): nothing more to do. Unexpected exit while
        // it is still wanted (BlueZ not up yet, crash): wait 5 s, then retry.
        onExited: {
            root.ready = false;
            root.request = null;
            if (root.wanted) {
                root.backoff = true;
                retry.start();
            }
        }
    }

    Timer {
        id: lingerTimer
        interval: 4000
        onTriggered: root.lingering = false
    }

    Timer {
        id: retry
        interval: 5000
        onTriggered: root.backoff = false
    }
}
