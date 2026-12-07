// Bluetooth dropdown. Scanning runs only while the panel is open (or while a
// pairing is running). Pairing questions appear in modules/PairingDialog.qml,
// fed by services/BluetoothAgent.qml. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "bluetooth"
        focusItem: view

        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property bool powered: adapter !== null && adapter.enabled

        // Address of the device being paired right now ("" when none).
        property string pendingAddress: ""
        property int ticks: 0
        property string message: ""

        Binding {
            target: win.adapter
            property: "discovering"
            value: win.powered && (win.open || win.pendingAddress !== "")
            when: win.adapter !== null
        }

        onOpenChanged: if (open) message = ""

        function findDevice(address) {
            if (adapter === null) return null;
            return Array.from(adapter.devices.values).find(d => d.address === address) || null;
        }

        // Connected first, then paired, then the rest; by name inside each group.
        // BlueZ often lists one nearby device several times, so devices that are
        // not paired are shown once per name, and not at all if a paired device
        // already has that name.
        readonly property var devices: {
            if (adapter === null) return [];
            const rank = d => d.connected ? 0 : (d.paired ? 1 : 2);
            const all = Array.from(adapter.devices.values)
                .filter(d => d.paired || (d.name !== "" && d.name !== d.address.replace(/:/g, "-")))
                .sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
            const seen = new Set(all.filter(d => d.paired).map(d => d.name));
            return all.filter(d => {
                if (d.paired) return true;
                if (seen.has(d.name)) return false;
                seen.add(d.name);
                return true;
            }).slice(0, 15);
        }

        function activate(address) {
            const d = findDevice(address);
            if (d === null) return;
            message = "";
            if (d.connected) d.disconnect();
            else if (d.paired) d.connect();
            else {
                pendingAddress = d.address;
                ticks = 0;
                d.pair();
            }
        }

        // Pairing finishes asynchronously: wait for `paired`, then trust and connect.
        Timer {
            interval: 700
            repeat: true
            running: win.pendingAddress !== ""
            onTriggered: {
                const d = win.findDevice(win.pendingAddress);
                win.ticks += 1;
                if (d === null) {
                    win.pendingAddress = "";
                } else if (d.paired) {
                    d.trusted = true;
                    d.connect();
                    win.pendingAddress = "";
                } else if (win.ticks > 90) {
                    d.cancelPair();
                    win.message = "Pairing timed out. Put the device in pairing mode and try again.";
                    win.pendingAddress = "";
                }
            }
        }

        BluetoothView {
            id: view
            width: parent.width
            available: win.adapter !== null
            powered: win.powered
            scanning: win.adapter !== null && win.adapter.discovering
            message: win.message
            devices: win.devices.map(d => ({
                key: d.address,
                name: d.name !== "" ? d.name : d.address,
                glyph: d.connected ? Icons.bluetoothConnected
                     : /headset|headphone|speaker|audio/i.test(d.icon) ? Icons.headphones : Icons.bluetooth,
                state: d.connected ? "connected" : (d.paired ? "paired" : "available"),
                pairing: win.pendingAddress === d.address
            }))
            onPowerToggled: win.adapter.enabled = !win.adapter.enabled
            onScanToggled: win.adapter.discovering = !win.adapter.discovering
            onDeviceActivated: key => win.activate(key)
            onDeviceForgotten: key => { const d = win.findDevice(key); if (d !== null) d.forget(); }
            onCloseRequested: win.closeRequested()
        }
    }
}
