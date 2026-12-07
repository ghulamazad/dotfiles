// Application launcher (SUPER+Space, the logo in the bar, or `qs ipc call
// launcher toggle`). UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    Overlay {
        id: win
        required property var modelData
        screen: modelData

        open: UIState.launcher
        layerNamespace: "qs-launcher"
        onCloseRequested: UIState.closeAll()
        onShown: view.focusInput()
        onOpenChanged: if (open) { win.query = ""; view.reset(); }

        property string query: ""

        // Name prefix first, then name contains, then generic name or keywords.
        // Inside the same match, apps you launch more often come first.
        readonly property var entries: {
            const q = query.trim().toLowerCase();
            const scored = [];
            for (const entry of Array.from(DesktopEntries.applications.values)) {
                let score = 0;
                if (q !== "") {
                    const name = entry.name.toLowerCase();
                    if (name.startsWith(q)) score = 1;
                    else if (name.includes(q)) score = 2;
                    else if ((entry.genericName || "").toLowerCase().includes(q)
                             || (entry.keywords || []).some(k => k.toLowerCase().includes(q))) score = 3;
                    else continue;
                }
                scored.push({ entry: entry, score: score });
            }
            scored.sort((a, b) => a.score !== b.score ? a.score - b.score
                : LauncherStats.count(b.entry.id) - LauncherStats.count(a.entry.id)
                || a.entry.name.localeCompare(b.entry.name));
            return scored.slice(0, 60).map(s => s.entry);
        }

        function launch(entry) {
            LauncherStats.bump(entry.id);
            UIState.closeAll();
            if (entry.runInTerminal)
                Quickshell.execDetached([Config.terminal, "-e"].concat(Array.from(entry.command)));
            else
                entry.execute();
        }

        PanelCard {
            progress: win.progress
            align: "center"
            cardWidth: Theme.s(580)
            topOffset: Theme.barSpace

            LauncherView {
                id: view
                width: parent.width
                results: win.entries.map(e => ({
                    name: e.name,
                    comment: e.genericName || e.comment || "",
                    iconSource: Quickshell.iconPath(e.icon, "application-x-executable")
                }))
                onQueryEdited: text => win.query = text
                onActivated: index => { if (index >= 0 && index < win.entries.length) win.launch(win.entries[index]); }
                onCloseRequested: win.closeRequested()
            }
        }
    }
}
