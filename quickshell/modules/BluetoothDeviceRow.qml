// One Bluetooth device in the list. The panel decides what a click does.
import QtQuick
import qs.components
import qs.themes

ListRow {
    id: root

    required property var device
    property bool pairing: false
    signal activated()
    signal forgot()

    readonly property bool audio: /headset|headphone|speaker|audio/i.test(device.icon)

    glyph: device.connected ? Icons.bluetoothConnected : (audio ? Icons.headphones : Icons.bluetooth)
    glyphColor: device.connected ? Theme.accent : Theme.text
    title: device.name !== "" ? device.name : device.address
    subtitle: pairing ? "Pairing…"
        : device.connected ? "Connected"
        : device.paired ? "Paired" : "Available"
    highlighted: device.connected
    onClicked: if (!pairing) activated()
    onRightClicked: if (device.paired) forgot()
}
