pragma Singleton
// Your settings. Everything visual that you may want to change is here;
// colours, radii, spacing and motion live in themes/Theme.qml.
import QtQuick
import Quickshell

Singleton {
    // Fonts: one family each (QML has no fallback list). Iosevka Nerd Font is
    // already on your system. Any installed family works, e.g. "Inter".
    readonly property string uiFont: "Iosevka Nerd Font"
    readonly property string monoFont: "Iosevka Nerd Font"
    readonly property string iconFont: "Iosevka Nerd Font"   // must be a Nerd Font

    // Interface scale. 1.0 is the design size; 1.25 makes everything 25 % bigger.
    readonly property real scale: 1.0

    readonly property int barHeight: 32
    readonly property bool clock24h: false
    // Power menu commands. Lock needs a locker: see nixos/lock.nix (hyprlock).
    readonly property var lockCommand: ["hyprlock"]
    readonly property string terminal: "ghostty"
    // Relative to $HOME. Used by modules/Wallpaper.qml.
    readonly property string wallpaper: "Pictures/wallpapers/miles-morales-watcher-im.jpg"
    // How long a notification stays (milliseconds), and how many show at once.
    readonly property int notifyTimeout: 6000
    readonly property int notifyMax: 4
    readonly property int historyMax: 50
    // Focus timer (SUPER+ALT+F): minutes of work, then minutes of break.
    readonly property int focusMinutes: 50
    readonly property int breakMinutes: 10
}
