// Wi-Fi panel: on/off switch and the networks in range.
//   click a network        connect (asks for the password if it is new and secured)
//   click the connected one disconnect
//   right-click a saved one forget it
// Scanning runs only while the panel is open. NetworkManager stores the
// passwords. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Networking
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
        name: "wifi"

        readonly property var devices: Array.from(Networking.devices.values)
        readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) || null

        // The network waiting for a password (null when none).
        property var asking: null
        // Rows are rebuilt on a timer, not on every signal-strength change, so
        // the list does not jump under the pointer.
        property var rows: []

        function rebuild() {
            if (wifiDevice === null) { rows = []; return; }
            const rank = n => n.connected ? 0 : (n.known ? 1 : 2);
            rows = Array.from(wifiDevice.networks.values)
                .filter(n => n.name !== "")
                .sort((a, b) => rank(a) - rank(b) || b.signalStrength - a.signalStrength)
                .slice(0, 12);
        }

        function activate(n) {
            if (n.connected) n.disconnect();
            else if (n.known || n.security === WifiSecurityType.Open) n.connect();
            else askFor(n);
        }

        function askFor(n) {
            asking = n;
            password.text = "";
            Qt.callLater(() => password.forceActiveFocus());
        }

        function submit() {
            if (asking !== null && password.text !== "") asking.connectWithPsk(password.text);
            asking = null;
            password.text = "";
        }

        onOpenChanged: {
            asking = null;
            password.text = "";
            if (wifiDevice !== null) wifiDevice.scannerEnabled = open && Networking.wifiEnabled;
            if (open) rebuild();
        }

        Timer {
            interval: 3000
            repeat: true
            running: win.open && win.asking === null
            onTriggered: win.rebuild()
        }

        PanelHeader {
            title: "Wi-Fi"
            Toggle {
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }

        Txt {
            width: parent.width
            visible: win.wifiDevice === null
            wrapMode: Text.WordWrap
            text: "No Wi-Fi adapter found."
            color: Theme.subtext
        }

        Txt {
            width: parent.width
            visible: win.wifiDevice !== null && !Networking.wifiEnabled
            text: "Wi-Fi is off."
            color: Theme.subtext
        }

        Column {
            width: parent.width
            visible: win.wifiDevice !== null && Networking.wifiEnabled
            spacing: Config.px(2)

            Repeater {
                model: win.rows

                delegate: ListRow {
                    id: row
                    required property var modelData
                    property string failure: ""

                    glyph: modelData.security === WifiSecurityType.Open ? Icons.wifi : Icons.lock
                    glyphColor: modelData.connected ? Theme.accent : Theme.text
                    title: modelData.name
                    subtitle: failure !== "" ? failure
                        : modelData.stateChanging ? "Working…"
                        : modelData.connected ? "Connected"
                        : modelData.known ? "Saved" : ""
                    trailing: Math.round(modelData.signalStrength * 100) + "%"
                    highlighted: modelData.connected
                    onClicked: { failure = ""; win.activate(modelData); }
                    onRightClicked: if (modelData.known) modelData.forget()

                    Connections {
                        target: row.modelData
                        function onConnectionFailed(reason) {
                            if (reason === ConnectionFailReason.NoSecrets) {
                                win.askFor(row.modelData);
                            } else {
                                row.failure = "Failed: " + ConnectionFailReason.toString(reason);
                            }
                        }
                    }
                }
            }

            Txt {
                width: parent.width
                visible: win.rows.length === 0
                text: "Looking for networks…"
                color: Theme.subtext
            }
        }

        // Password entry for a new secured network.
        Column {
            width: parent.width
            visible: win.asking !== null
            spacing: Config.px(6)

            Txt {
                width: parent.width
                text: win.asking !== null ? "Password for " + win.asking.name : ""
                color: Theme.subtext
                font.pixelSize: Config.fontSmall
            }

            Rectangle {
                width: parent.width
                height: Config.px(30)
                color: Theme.surface
                border.color: Theme.accent
                border.width: 1

                TextInput {
                    id: password
                    anchors.fill: parent
                    anchors.margins: Config.px(6)
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Theme.text
                    selectionColor: Theme.accent
                    font.family: Config.fontFamily
                    font.pixelSize: Config.fontSize
                    clip: true
                    onAccepted: win.submit()
                    Keys.onEscapePressed: event => { win.asking = null; text = ""; }
                }
            }

            Txt {
                width: parent.width
                text: "Enter to connect, Escape to cancel."
                color: Theme.muted
                font.pixelSize: Config.fontSmall
            }
        }

        Txt {
            width: parent.width
            visible: win.wifiDevice !== null && Networking.wifiEnabled && win.asking === null
            text: "Click: connect / disconnect.  Right-click: forget."
            color: Theme.muted
            font.pixelSize: Config.fontSmall
            wrapMode: Text.WordWrap
        }
    }
}
