// Notification popups, bottom right corner. Quickshell is the only
// notification daemon: do not run mako, dunst or swaync alongside it.
// At most Config.notifyMax cards show; the rest wait and appear as others go.
// Critical notifications stay until dismissed. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.components
import qs.config
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property var all: Array.from(Notifs.popups.values)
        readonly property var shown: all.slice(0, Config.notifyMax)

        readonly property bool onFocusedMonitor: {
            const mon = Hyprland.monitorFor(win.screen);
            return mon === null || Hyprland.focusedMonitor === null || mon === Hyprland.focusedMonitor;
        }

        // The window is only as big as the cards, so it never blocks clicks elsewhere.
        visible: all.length > 0 && onFocusedMonitor
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        implicitWidth: Math.min(Theme.s(380), win.screen.width - Theme.gap * 2)
        implicitHeight: stack.implicitHeight

        // Bottom right corner, flush with the screen edges, so it never covers
        // the dropdown panels that hang from the top bar.
        anchors { bottom: true; right: true }

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-notify"

        Column {
            id: stack
            width: parent.width
            spacing: 0

            Repeater {
                model: win.shown

                delegate: NotificationCard {
                    id: card
                    required property var modelData     // a Notification

                    width: stack.width
                    urgent: modelData.urgency === NotificationUrgency.Critical
                    // expireTimeout is in seconds; 0 or less means "server default".
                    lifetime: urgent ? 0 : (modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : Config.notifyTimeout)
                    appName: modelData.appName
                    summary: modelData.summary
                    body: modelData.body
                    iconSource: modelData.image !== "" ? modelData.image
                              : modelData.appIcon === "" ? ""
                              : modelData.appIcon.startsWith("/") ? "file://" + modelData.appIcon
                              : Quickshell.iconPath(modelData.appIcon, true)
                    actions: Array.from(modelData.actions).map((a, i) => ({ id: String(i), text: a.text }))

                    onDismissed: modelData.dismiss()
                    onExpired: modelData.expire()
                    onActionInvoked: id => {
                        Array.from(modelData.actions)[parseInt(id)].invoke();
                        modelData.dismiss();
                    }
                }
            }

            Txt {
                visible: win.all.length > win.shown.length
                width: parent.width
                horizontalAlignment: Text.AlignRight
                text: "+" + (win.all.length - win.shown.length) + " more"
                role: "caption"
                font.letterSpacing: 0
            }
        }
    }
}
