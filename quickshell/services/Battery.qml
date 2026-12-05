pragma Singleton
// Battery through UPower (Quickshell.Services.UPower). Hidden on machines
// without a laptop battery.
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    // Array.from: a QML list is array-like but may lack array methods.
    readonly property bool present: Array.from(UPower.devices.values).some(d => d.isLaptopBattery)

    readonly property var device: UPower.displayDevice
    // Quickshell's docs do not state the range of `percentage`. It is read as a
    // fraction (0 to 1); a value above 1 is treated as 0 to 100 to be safe.
    readonly property real raw: present && device !== null ? device.percentage : 0
    readonly property real fraction: raw > 1 ? raw / 100 : raw
    readonly property int percent: Math.round(fraction * 100)

    readonly property int state: device !== null ? device.state : UPowerDeviceState.Unknown
    readonly property bool charging: present && state === UPowerDeviceState.Charging
    // On mains power: charging, waiting at a charge limit, or full.
    readonly property bool pluggedIn: present && (state === UPowerDeviceState.Charging
        || state === UPowerDeviceState.PendingCharge
        || state === UPowerDeviceState.FullyCharged)
    readonly property bool low: present && !charging && fraction <= 0.15

    readonly property string stateText: {
        switch (state) {
        case UPowerDeviceState.Charging: return "Charging";
        case UPowerDeviceState.Discharging: return "Discharging";
        case UPowerDeviceState.FullyCharged: return "Fully charged";
        case UPowerDeviceState.PendingCharge: return "Not charging";     // e.g. at a charge limit
        case UPowerDeviceState.PendingDischarge: return "Not discharging";
        case UPowerDeviceState.Empty: return "Empty";
        default: return "Unknown";
        }
    }

    // UPower reports seconds; 0 means unknown.
    readonly property real seconds: !present || device === null ? 0
        : (charging ? device.timeToFull : (state === UPowerDeviceState.Discharging ? device.timeToEmpty : 0))
    readonly property string timeText: {
        if (seconds <= 0) return "";
        const h = Math.floor(seconds / 3600);
        const m = Math.round((seconds % 3600) / 60);
        return (h > 0 ? h + " h " : "") + m + " min";
    }
}
