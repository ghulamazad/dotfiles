pragma Singleton
// Design tokens: the single source for colour, shape, spacing, type and motion.
// Nothing outside this file hard-codes a colour, a size or a duration.
// Deep forest: dark green-charcoal base, solid surfaces (no transparency), one green accent,
// crisp small radii. Flat: no borders anywhere, surfaces are told apart by tone.
import QtQuick
import Quickshell
import qs.config

Singleton {
    // ---- scale -----------------------------------------------------------
    function s(n) { return Math.round(n * Config.scale); }

    // ---- colour ----------------------------------------------------------
    // Tuned for long sessions: no pure white or black. Text is about 11:1 against
    // the surface (comfortable, below the glare of maximum contrast), secondary
    // text 7:1, captions 4.5:1 (the WCAG AA floor), accent 6.5:1.
    readonly property color base:      "#0c1210"   // behind everything
    readonly property color panel:     "#121a17"   // bar, popups, cards (solid)
    readonly property color surface:   "#0d1412"   // inset: inputs, key caps
    readonly property color raised:    "#19231f"   // header and footer bands, chips
    readonly property color hover:     Qt.rgba(1, 1, 1, 0.055)
    readonly property color pressed:   Qt.rgba(1, 1, 1, 0.09)
    readonly property color track:     "#25332d"   // idle controls: switch, slider and meter tracks, buttons, key caps

    readonly property color text:      "#c6d3cb"
    readonly property color textDim:   "#97a89e"
    readonly property color textMute:  "#7b8e83"

    readonly property color accent:    "#6fb394"   // muted sage
    readonly property color accentSoft: Qt.rgba(0.435, 0.702, 0.580, 0.16)
    readonly property color accentLine: Qt.rgba(0.435, 0.702, 0.580, 0.55)
    readonly property color accentInk:  "#08130e"
    readonly property color danger:    "#c48b84"
    readonly property color warn:      "#c4ac7a"

    // ---- shape -----------------------------------------------------------
    readonly property int rSm: s(4)
    readonly property int rMd: s(8)
    readonly property int rLg: s(12)
    readonly property int rXl: s(16)

    // ---- spacing (4 px grid) ---------------------------------------------
    readonly property int sp1: s(4)
    readonly property int sp2: s(8)
    readonly property int sp3: s(12)
    readonly property int sp4: s(16)
    readonly property int sp5: s(24)
    readonly property int gap: 0         // no gaps: popups touch the bar and the screen edge

    // ---- type ------------------------------------------------------------
    readonly property int fsCaption: s(12)
    readonly property int fsSmall:   s(13)
    readonly property int fsBody:    s(14)
    readonly property int fsTitle:   s(16)
    readonly property int fsHeading: s(20)
    readonly property int fsDisplay: s(38)
    readonly property int fsIcon:    s(16)

    // ---- control sizes ---------------------------------------------------
    // The bar is one flat strip on the top edge; popups hang directly below it.
    readonly property int barHeight: s(Config.barHeight)
    readonly property int barMargin: 0
    readonly property int barSpace: barHeight
    readonly property int rowHeight:  s(40)
    readonly property int ctrlHeight: s(30)

    // ---- motion ----------------------------------------------------------
    readonly property int tFast: 110
    readonly property int tBase: 170
    readonly property int tSlow: 240
    readonly property int ease: Easing.OutCubic
}
