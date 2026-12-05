pragma Singleton
// User-tunable settings. Edit and save: Quickshell reloads the shell itself.
//
// Scanner rule (checked in Quickshell's source): the line above must be
// exactly `pragma Singleton`, and imports must come before the first line
// that contains an opening brace. Keep braces out of header comments.
import QtQuick
import Quickshell

Singleton {
    // Font family and base text size in pixels. Every other size in the shell
    // is written as Config.px(n), which scales n by fontSize / 12, so the whole
    // interface grows or shrinks together. 16 suits a 15.6-inch 1920x1080 screen.
    readonly property string fontFamily: "Iosevka Nerd Font"
    readonly property int fontSize: 16

    readonly property int radius: 0       // square corners, as in hyprland/looknfeel.lua

    readonly property real uiScale: fontSize / 12
    function px(n) { return Math.max(1, Math.round(n * uiScale)); }

    readonly property int fontSmall: px(10)
    readonly property int fontLarge: px(14)
    readonly property int barHeight: px(26)

    // Used by the launcher for applications that need a terminal.
    readonly property string terminal: "ghostty"

    // Wallpaper: put your picture at this path (jpg or png). If the file is
    // missing you get the plain theme background instead.
    readonly property string home: Quickshell.env("HOME")
    readonly property string wallpaper: home + "/Pictures/wallpapers/miles-morales-watcher-im.jpg"
}
