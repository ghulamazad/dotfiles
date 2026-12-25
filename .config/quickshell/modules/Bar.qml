// The top bar, one per monitor. Feeds views/BarView.qml with live data.
// Exclusion mode stays Auto: with three anchors Quickshell reserves exactly the
// bar's height, so Hyprland tiles below it.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services
import qs.themes
import qs.views
import Quickshell.Services.SystemTray

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        anchors { top: true; left: true; right: true }
        implicitHeight: Theme.barSpace
        color: "transparent"
        WlrLayershell.namespace: "qs-bar"

        SystemClock { id: clock; precision: SystemClock.Minutes }

        // Hyprland 0.55 and newer, with a Lua config, dispatches Lua expressions.
        function focusWorkspace(id) {
            Hyprland.dispatch(Hyprland.usingLua
                ? "hl.dsp.focus({ workspace = " + id + " })"
                : "workspace " + id);
        }

        readonly property int focused: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1

        readonly property var used: Array.from(Hyprland.workspaces.values).map(w => w.id)
        readonly property var ids: {
            const set = new Set([1, 2, 3, 4, 5]);
            for (const id of used) if (id > 0) set.add(id);
            return Array.from(set).sort((a, b) => a - b);
        }

        readonly property var trayList: Array.from(SystemTray.items.values)
        readonly property var trayItems: trayList.map(i => ({
            title: i.tooltipTitle || i.title || i.id,
            iconSource: i.icon || ""
        }))

        BarView {
            anchors.fill: parent

            workspaceIds: bar.ids
            workspaceUsed: bar.used
            workspaceFocused: bar.focused
            time: Qt.formatDateTime(clock.date, Config.clock24h ? "HH:mm" : "hh:mm AP")
            date: Qt.formatDateTime(clock.date, "ddd d MMM")
            openPanel: UIState.panel
            dnd: Notifs.quiet
            unread: Notifs.unread
            focusRunning: Focus.running
            focusText: Focus.clockText
            focusPhase: Focus.phase
            trayItems: bar.trayItems
            trayOpen: UIState.trayOpen
            cpuText: Vitals.cpuText
            ramText: Vitals.ramText
            diskText: Vitals.diskText
            diskLow: Vitals.diskLow
            cpuHot: Vitals.cpuHot
            ramHot: Vitals.ramHot

            btAvailable: Connectivity.btAvailable
            btGlyph: Connectivity.btConnected ? Icons.bluetoothConnected
                   : Connectivity.btOn ? Icons.bluetooth : Icons.bluetoothOff
            btActive: Connectivity.btConnected
            btDim: !Connectivity.btOn

            netGlyph: Connectivity.wifiConnected ? Icons.wifi
                    : Connectivity.wiredConnected ? Icons.wired : Icons.wifiOff
            netDim: Connectivity.radioOff
            netBad: !Connectivity.online && !Connectivity.radioOff

            volGlyph: (Audio.muted || Audio.volume === 0) ? Icons.volumeMuted : Icons.volume(Audio.volume)
            volMuted: Audio.muted

            batPresent: Battery.present
            batGlyph: Battery.pluggedIn ? Icons.batteryCharging
                    : Battery.low ? Icons.batteryAlert : Icons.battery(Battery.fraction)
            batText: Battery.percent + "%"
            batLow: Battery.low
            batPlugged: Battery.pluggedIn

            onLauncherClicked: UIState.toggleLauncher()
            onWorkspacePicked: id => bar.focusWorkspace(id)
            onClockClicked: UIState.togglePanel("calendar")
            onStatusClicked: name => UIState.togglePanel(name)
            onStatusRightClicked: name => { if (name === "sound") Audio.toggleMute(); }
            onStatusWheel: (name, delta) => { if (name === "sound") Audio.setVolume(Audio.volume + (delta > 0 ? 0.05 : -0.05)); }
                        onTrayToggled: UIState.toggleTray()
            onTrayClicked: (index, x, y) => {
                const item = bar.trayList[index];
                if (!item) return;
                if (item.onlyMenu) item.display(bar, x, y);
                else item.activate();
            }
            onTrayMiddleClicked: index => { if (bar.trayList[index]) bar.trayList[index].secondaryActivate(); }
            onTrayRightClicked: (index, x, y) => {
                const item = bar.trayList[index];
                if (item && item.hasMenu) item.display(bar, x, y);
            }
        }
    }
}
