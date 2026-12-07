// Bluetooth: power switch, scan button and the device list.
//   Up / Down   select          Enter    pair, connect or disconnect
//   Delete      forget          S        scan on or off
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property bool available: true
    property bool powered: true
    property bool scanning: false
    property string message: ""
    // [{ key, name, glyph, state: "connected" | "paired" | "available", pairing }]
    property var devices: []

    signal powerToggled()
    signal scanToggled()
    signal deviceActivated(string key)
    signal deviceForgotten(string key)

    count: devices.length
    implicitHeight: col.implicitHeight
    onActivated: index => deviceActivated(devices[index].key)
    onSecondary: index => { if (devices[index].state !== "available") deviceForgotten(devices[index].key); }
    onKeyPressed: event => {
        if (event.key === Qt.Key_S && powered) { scanToggled(); event.accepted = true; }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader {
            title: "Bluetooth"
            Switch { visible: root.available; checked: root.powered; onToggled: root.powerToggled() }
            GhostButton {
                visible: root.powered
                onClicked: root.scanToggled()
                Icon { text: Icons.refresh; size: Theme.s(14); color: root.scanning ? Theme.accent : Theme.textDim }
                Txt { text: root.scanning ? "Scanning" : "Scan"; role: "small"; color: root.scanning ? Theme.accent : Theme.textDim }
            }
        }

        Txt { visible: !root.available; width: parent.width; wrapMode: Text.WordWrap; text: "No Bluetooth adapter found."; role: "dim" }
        Txt { visible: root.available && !root.powered; width: parent.width; text: "Bluetooth is off."; role: "dim" }
        Txt { visible: root.message !== ""; width: parent.width; wrapMode: Text.WordWrap; text: root.message; color: Theme.warn; role: "small" }

        Column {
            width: parent.width
            visible: root.powered

            Repeater {
                model: root.devices
                delegate: ListItem {
                    required property var modelData
                    required property int index
                    width: parent.width
                    glyph: modelData.glyph
                    title: modelData.name
                    subtitle: modelData.pairing ? "Pairing…"
                        : modelData.state === "connected" ? "Connected"
                        : modelData.state === "paired" ? "Paired" : "Available"
                    active: modelData.state === "connected"
                    current: root.activeFocus && root.currentIndex === index
                    onClicked: { root.currentIndex = index; root.deviceActivated(modelData.key); }
                    onRightClicked: if (modelData.state !== "available") root.deviceForgotten(modelData.key)
                }
            }

            Txt {
                width: parent.width
                visible: root.devices.length === 0
                wrapMode: Text.WordWrap
                text: "No devices yet. Put your device in pairing mode."
                role: "dim"
                topPadding: Theme.sp2
            }
        }

        KeyHints {
            visible: root.powered
            hints: [["↑↓", "select"], ["Enter", "connect"], ["Del", "forget"], ["S", "scan"]]
        }
    }
}
