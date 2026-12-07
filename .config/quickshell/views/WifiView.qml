// Wi-Fi: on/off switch and the networks in range.
//   Up / Down   select       Enter    connect or disconnect (asks for a new password)
//   Delete      forget a saved network
// While a password is being asked for, Enter sends it and Escape cancels.
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property bool available: true
    property bool radioOn: true
    property string asking: ""          // name of the network waiting for a password
    // [{ key, name, secure, saved, connected, busy, signal (0..1), failure }]
    property var networks: []

    signal toggled()
    signal networkActivated(string key)
    signal networkForgotten(string key)
    signal passwordSubmitted(string password)
    signal passwordCancelled()

    count: networks.length
    implicitHeight: col.implicitHeight
    onActivated: index => networkActivated(networks[index].key)
    onSecondary: index => { if (networks[index].saved) networkForgotten(networks[index].key); }

    onAskingChanged: {
        pw.text = "";
        if (asking !== "") Qt.callLater(() => pw.focusInput());
        else root.forceActiveFocus();
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader {
            title: "Wi-Fi"
            Switch { visible: root.available; checked: root.radioOn; onToggled: root.toggled() }
        }

        Txt { visible: !root.available; width: parent.width; text: "No Wi-Fi adapter found."; role: "dim" }
        Txt { visible: root.available && !root.radioOn; width: parent.width; text: "Wi-Fi is off."; role: "dim" }

        Column {
            width: parent.width
            visible: root.available && root.radioOn && root.asking === ""

            Repeater {
                model: root.networks
                delegate: ListItem {
                    required property var modelData
                    required property int index
                    width: parent.width
                    glyph: modelData.secure ? Icons.lock : Icons.wifi
                    title: modelData.name
                    subtitle: modelData.failure !== "" ? modelData.failure
                        : modelData.busy ? "Working…"
                        : modelData.connected ? "Connected"
                        : modelData.saved ? "Saved" : ""
                    trailing: Math.round(modelData.signal * 100) + "%"
                    active: modelData.connected
                    current: root.activeFocus && root.currentIndex === index
                    onClicked: { root.currentIndex = index; root.networkActivated(modelData.key); }
                    onRightClicked: if (modelData.saved) root.networkForgotten(modelData.key)
                }
            }

            Txt {
                width: parent.width
                visible: root.networks.length === 0
                text: "Looking for networks…"
                role: "dim"
                topPadding: Theme.sp2
            }
        }

        Column {
            width: parent.width
            visible: root.asking !== ""
            spacing: Theme.sp2

            Txt { width: parent.width; text: "Password for " + root.asking; role: "dim"; elide: Text.ElideRight }
            TextField {
                id: pw
                width: parent.width
                glyph: Icons.lock
                echoMode: TextInput.Password
                placeholder: "Password"
                onAccepted: if (text !== "") root.passwordSubmitted(text)
                onEscaped: root.passwordCancelled()
            }
        }

        KeyHints {
            visible: root.available && root.radioOn
            hints: root.asking !== "" ? [["Enter", "connect"], ["esc", "cancel"]]
                 : [["↑↓", "select"], ["Enter", "connect"], ["Del", "forget"], ["esc", "close"]]
        }
    }
}
