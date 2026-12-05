// Status icons at the right of the bar: Bluetooth, Wi-Fi, volume, battery.
// Each one opens its dropdown panel (modules/*Panel.qml).
// Volume: click opens the panel, right-click mutes, scroll changes the volume.
import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.components
import qs.services
import qs.themes

Row {
    id: root
    spacing: 0

    // Bluetooth
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: adapter !== null && adapter.enabled
    readonly property bool btConnected: Array.from(Bluetooth.devices.values).some(d => d.connected)

    // Network: the first Wi-Fi device and the first wired device, if any.
    readonly property var devices: Array.from(Networking.devices.values)
    readonly property var wifiDevice: devices.find(d => d.type === DeviceType.Wifi) || null
    readonly property var wiredDevice: devices.find(d => d.type === DeviceType.Wired) || null
    readonly property bool wifiConnected: wifiDevice !== null && wifiDevice.connected
    readonly property bool wiredConnected: wiredDevice !== null && wiredDevice.connected

    BarButton {
        visible: root.adapter !== null
        active: UIState.panel === "bluetooth"
        onClicked: UIState.togglePanel("bluetooth")
        Txt {
            text: root.btConnected ? Icons.bluetoothConnected : (root.btOn ? Icons.bluetooth : Icons.bluetoothOff)
            color: root.btConnected ? Theme.accent : (root.btOn ? Theme.text : Theme.muted)
        }
    }

    BarButton {
        active: UIState.panel === "wifi"
        onClicked: UIState.togglePanel("wifi")
        Txt {
            text: root.wifiConnected ? Icons.wifi
                : root.wiredConnected ? Icons.wired
                : Icons.wifiOff
            color: !Networking.wifiEnabled && !root.wiredConnected ? Theme.muted
                : (root.wifiConnected || root.wiredConnected) ? Theme.text : Theme.red
        }
    }

    BarButton {
        active: UIState.panel === "sound"
        onClicked: UIState.togglePanel("sound")
        onRightClicked: Audio.toggleMute()
        onScrolled: delta => Audio.setVolume(Audio.volume + (delta > 0 ? 0.05 : -0.05))
        Txt {
            text: (Audio.muted || Audio.volume === 0) ? Icons.volumeMuted : Icons.volume(Audio.volume)
            color: Audio.muted ? Theme.red : Theme.text
        }
    }

    BarButton {
        visible: Battery.present
        active: UIState.panel === "battery"
        onClicked: UIState.togglePanel("battery")
        Txt {
            text: Battery.pluggedIn ? Icons.batteryCharging
                : Battery.low ? Icons.batteryAlert
                : Icons.battery(Battery.fraction)
            color: Battery.low ? Theme.red : (Battery.pluggedIn ? Theme.green : Theme.text)
        }
        Txt {
            text: Battery.percent + "%"
            color: Battery.low ? Theme.red : Theme.subtext
        }
    }
}
