pragma Singleton
// Desktop notifications. Quickshell itself is the notification daemon
// (org.freedesktop.Notifications), so do NOT run mako, dunst or swaync at the
// same time: only one program can own that D-Bus name.
//
// Quiet mode (do not disturb, or a focus block running): normal notifications
// are not shown as popups but are still kept in the history. Critical ones
// still show. The history lives in memory only (lost when the shell restarts).
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root

    property bool dnd: false
    readonly property bool quiet: dnd || Focus.quiet
    readonly property var popups: server.trackedNotifications

    // Newest first: [{ id, appName, summary, body, urgent, time }]
    property var history: []
    property int unread: 0
    property int counter: 0

    function markRead() { unread = 0; }
    function clearHistory() { history = []; unread = 0; }
    function remove(id) { history = history.filter(h => h.id !== id); }

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: notification => {
            const urgent = notification.urgency === NotificationUrgency.Critical;
            root.counter += 1;
            root.history = [{
                id: root.counter,
                appName: notification.appName,
                summary: notification.summary,
                body: notification.body,
                urgent: urgent,
                time: Date.now()
            }].concat(root.history).slice(0, Config.historyMax);
            root.unread += 1;

            // Tracking keeps the notification alive as a popup; untracked ones are dropped.
            if (root.quiet && !urgent) return;
            notification.tracked = true;
        }
    }
}
