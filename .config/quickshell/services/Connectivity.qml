pragma Singleton
// Bluetooth and network state for the bar icons.
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking

Singleton {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btAvailable: adapter !== null
    readonly property bool btOn: adapter !== null && adapter.enabled
    readonly property bool btConnected: Array.from(Bluetooth.devices.values).some(d => d.connected)

    // The first Wi-Fi device and the first wired device, if any.
    readonly property var devices: Array.from(Networking.devices.values)
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) || null
    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired) || null
    readonly property bool wifiConnected: wifiDevice !== null && wifiDevice.connected
    readonly property bool wiredConnected: wiredDevice !== null && wiredDevice.connected
    readonly property bool online: wifiConnected || wiredConnected
    readonly property bool radioOff: !Networking.wifiEnabled && !wiredConnected
}
