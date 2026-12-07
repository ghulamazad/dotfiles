// Wi-Fi dropdown. Scanning runs only while the panel is open. NetworkManager
// stores the passwords. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "wifi"
        focusItem: view

        readonly property var devices: Array.from(Networking.devices.values)
        readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) || null

        // The network waiting for a password (null when none).
        property var asking: null
        // Failure text per network name, shown under the row.
        property var failures: ({})
        // Rows are rebuilt on a timer, not on every signal-strength change, so
        // the list does not jump under the pointer.
        property var nets: []

        function rebuild() {
            if (wifiDevice === null) { nets = []; return; }
            const rank = n => n.connected ? 0 : (n.known ? 1 : 2);
            nets = Array.from(wifiDevice.networks.values)
                .filter(n => n.name !== "")
                .sort((a, b) => rank(a) - rank(b) || b.signalStrength - a.signalStrength)
                .slice(0, 12);
        }

        function find(key) { return nets.find(n => n.name === key) || null; }

        function activate(key) {
            const n = find(key);
            if (n === null) return;
            failures = ({});
            if (n.connected) n.disconnect();
            else if (n.known || n.security === WifiSecurityType.Open) n.connect();
            else asking = n;
        }

        onOpenChanged: {
            asking = null;
            failures = ({});
            if (wifiDevice !== null) wifiDevice.scannerEnabled = open && Networking.wifiEnabled;
            if (open) rebuild();
        }

        Timer {
            interval: 3000
            repeat: true
            running: win.open && win.asking === null
            onTriggered: win.rebuild()
        }

        // Connection failures from every listed network.
        Instantiator {
            model: win.nets
            delegate: Connections {
                required property var modelData
                target: modelData
                function onConnectionFailed(reason) {
                    if (reason === ConnectionFailReason.NoSecrets) {
                        win.asking = modelData;
                    } else {
                        const f = Object.assign({}, win.failures);
                        f[modelData.name] = "Failed: " + ConnectionFailReason.toString(reason);
                        win.failures = f;
                    }
                }
            }
        }

        WifiView {
            id: view
            width: parent.width
            available: win.wifiDevice !== null
            radioOn: Networking.wifiEnabled
            asking: win.asking !== null ? win.asking.name : ""
            networks: win.nets.map(n => ({
                key: n.name,
                name: n.name,
                secure: n.security !== WifiSecurityType.Open,
                saved: n.known,
                connected: n.connected,
                busy: n.stateChanging,
                signal: n.signalStrength,
                failure: win.failures[n.name] || ""
            }))
            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            onNetworkActivated: key => win.activate(key)
            onNetworkForgotten: key => { const n = win.find(key); if (n !== null) n.forget(); }
            onPasswordSubmitted: password => {
                if (win.asking !== null) win.asking.connectWithPsk(password);
                win.asking = null;
            }
            onPasswordCancelled: win.asking = null
            onCloseRequested: win.closeRequested()
        }
    }
}
