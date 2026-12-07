// Full-screen transparent layer that hosts one popup card (glue, not a visual).
//  * Closes on a click outside the card or on Escape (closeRequested).
//  * Takes keyboard focus only while open, so it never steals typing otherwise.
//  * Appears on the monitor that currently has focus, not on every monitor.
//  * `progress` goes 0 to 1 while opening: PanelCard uses it for fade and slide.
//
// Every surface uses a namespace starting with "qs-" so one Hyprland layer
// rule (hyprland/rules.lua) blurs them all.
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.themes

PanelWindow {
    id: root

    property bool open: false
    property string layerNamespace: "qs-panel"
    default property alias content: holder.data
    property real progress: open ? 1 : 0
    signal closeRequested()
    // Emitted shortly after the surface is up, when the compositor has had time
    // to hand it keyboard focus. Owners use it to focus their input: calling
    // forceActiveFocus() in the same step as opening can run too early.
    signal shown()

    onOpenChanged: if (open) shownTimer.restart()
    Timer { id: shownTimer; interval: 60; onTriggered: if (root.open) root.shown() }

    Behavior on progress { NumberAnimation { duration: Theme.tBase; easing.type: Theme.ease } }

    readonly property bool onFocusedMonitor: {
        const mon = Hyprland.monitorFor(root.screen);
        return mon === null || Hyprland.focusedMonitor === null || mon === Hyprland.focusedMonitor;
    }

    visible: (open || progress > 0.01) && onFocusedMonitor
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    anchors { top: true; bottom: true; left: true; right: true }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: root.layerNamespace
    WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        onClicked: root.closeRequested()
    }

    Item {
        id: holder
        anchors.fill: parent
    }
}
