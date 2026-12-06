// Bluetooth panel: power switch, scan, and a device list.
//   click a device        not paired: pair, trust and connect
//                         paired: connect, or disconnect when connected
//   right-click a device  forget it (remove the pairing)
//
// Scanning runs only while the panel is open (or while a pairing is running),
// so the radio is not scanning all day.
//
// Pairing questions (confirm a code, enter a PIN) appear as a popup from
// modules/PairingDialog.qml, fed by the agent in services/BluetoothAgent.qml.
// UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    PopPanel {
        id: win
        required property var modelData
        screen: modelData
        name: "bluetooth"

        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property bool powered: adapter !== null && adapter.enabled

        // Address of the device being paired right now ("" when none).
        property string pendingAddress: ""
        property int ticks: 0
        property string message: ""

        // Scan only while the panel is open or a pairing is in progress.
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
        // BlueZ often lists one nearby device several times (phones and TVs
        // change their address, earbuds show up as both classic and low energy),
        // so devices that are not paired are shown once per name, and not at all
        // if a paired device already has that name.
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

        function activate(d) {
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

        PanelHeader {
            title: "Bluetooth"

            BarButton {
                visible: win.powered
                onClicked: win.adapter.discovering = !win.adapter.discovering
                Txt {
                    text: win.adapter !== null && win.adapter.discovering ? "Scanning…" : "Scan"
                    color: Theme.subtext
                }
            }
            Toggle {
                visible: win.adapter !== null
                checked: win.powered
                onToggled: win.adapter.enabled = !win.adapter.enabled
            }
        }

        Txt {
            width: parent.width
            visible: win.adapter === null
            wrapMode: Text.WordWrap
            text: "No Bluetooth adapter found."
            color: Theme.subtext
        }

        Txt {
            width: parent.width
            visible: win.adapter !== null && !win.powered
            text: "Bluetooth is off."
            color: Theme.subtext
        }

        Txt {
            width: parent.width
            visible: win.message !== ""
            wrapMode: Text.WordWrap
            text: win.message
            color: Theme.yellow
        }

        Column {
            width: parent.width
            visible: win.powered
            spacing: Config.px(2)

            Repeater {
                model: win.devices

                delegate: BluetoothDeviceRow {
                    required property var modelData
                    device: modelData
                    pairing: win.pendingAddress === modelData.address
                    onActivated: win.activate(modelData)
                    onForgot: modelData.forget()
                }
            }

            Txt {
                width: parent.width
                visible: win.devices.length === 0
                wrapMode: Text.WordWrap
                text: "No devices yet. Put your device in pairing mode."
                color: Theme.subtext
            }
        }

        Txt {
            width: parent.width
            visible: win.powered
            text: "Click: pair / connect / disconnect.  Right-click: forget."
            color: Theme.muted
            font.pixelSize: Config.fontSmall
            wrapMode: Text.WordWrap
        }
    }
}
