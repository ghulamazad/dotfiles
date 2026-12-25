pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string nixos: "" // NixOS
    readonly property string chevronLeft:        "󰅁"   // chevron-left
    readonly property string chevronRight:       "󰅂"   // chevron-right
    readonly property string speaker:            "󰓃"   // speaker
    readonly property string headphones:         "󰋋"   // headphones
    readonly property string wifi:               "󰤨"   // wifi-strength-4
    readonly property string wifiOff:            "󰤭"   // wifi-strength-off
    readonly property string wired:              "󰈀"   // ethernet
    readonly property string bluetooth:          "󰂯"   // bluetooth
    readonly property string bluetoothConnected: "󰂱"   // bluetooth-connect
    readonly property string bluetoothOff:       "󰂲"   // bluetooth-off
    readonly property string volumeMedium:       "󰖀"   // volume-medium
    readonly property string volumeLow:          "󰕿"   // volume-low
    readonly property string volumeHigh:         "󰕾"   // volume-high
    readonly property string volumeMuted:        "󰝟"   // volume-mute
    readonly property string search:             "󰍉"   // magnify
    readonly property string close:              "󰅖"   // close
    readonly property string batteryFull:        "󰁹"   // battery
    readonly property string battery90:          "󰂂"   // battery-90
    readonly property string battery70:          "󰂀"   // battery-70
    readonly property string battery50:          "󰁾"   // battery-50
    readonly property string battery30:          "󰁼"   // battery-30
    readonly property string battery10:          "󰁺"   // battery-10
    readonly property string batteryCharging:    "󰂄"   // battery-charging
    readonly property string batteryAlert:       "󰂃"   // battery-alert
    readonly property string lock:               "󰌾"   // lock

    readonly property string check: "󰄬"
    readonly property string bell: "󰂚"
    readonly property string bellOff: "󰂛"
    readonly property string calendar: "󰃭"
    readonly property string chevronDown: "󰅀"
    readonly property string chevronUp: "󰅃"
    readonly property string apps: "󰀻"
    readonly property string trash: "󰆴"
    readonly property string refresh: "󰑐"
    readonly property string plug: "󰚥"

    readonly property string power: "󰐥"
    readonly property string lockOpen: "󰌿"
    readonly property string suspend: "󰤄"
    readonly property string logout: "󰍃"
    readonly property string reboot: "󰜉"

    readonly property string timer: "󱎫"
    readonly property string chip: "󰘚"
    readonly property string sun: "󰃠"
    readonly property string memory: "󰍛"
    readonly property string home: "󰋜"
    readonly property string disk: "󰋊"     // disk

    function battery(fraction) {
        if (fraction > 0.95) return batteryFull;
        if (fraction > 0.80) return battery90;
        if (fraction > 0.60) return battery70;
        if (fraction > 0.40) return battery50;
        if (fraction > 0.20) return battery30;
        return battery10;
    }

    function volume(level) {
        if (level < 0.34) return volumeLow;
        if (level < 0.67) return volumeMedium;
        return volumeHigh;
    }
}
