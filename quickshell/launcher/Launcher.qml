// Application launcher (SUPER+Space, or the logo in the bar).
// Type to filter installed applications, Up/Down (or Ctrl+N / Ctrl+P) to move,
// Enter to run, Escape to close. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    Overlay {
        id: win
        required property var modelData
        screen: modelData

        open: UIState.launcher
        layerNamespace: "qs-launcher"
        onCloseRequested: UIState.closeAll()

        property string query: ""
        property int selected: 0

        // Focus the input once the window exists (see Overlay.shown).
        onShown: input.forceActiveFocus()
        onOpenChanged: if (open) { query = ""; selected = 0; input.text = ""; }

        // Name prefix first, then name contains, then generic name or keywords.
        readonly property var results: {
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
                                                      : a.entry.name.localeCompare(b.entry.name));
            return scored.slice(0, 60).map(s => s.entry);
        }

        function launch(entry) {
            UIState.closeAll();
            if (entry.runInTerminal)
                Quickshell.execDetached([Config.terminal, "-e"].concat(Array.from(entry.command)));
            else
                entry.execute();
        }

        function activate() {
            if (selected >= 0 && selected < results.length) launch(results[selected]);
        }

        Card {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.16
            width: Config.px(560)
            height: Config.px(52) + Math.min(win.results.length, 8) * Config.px(40) + Config.px(20)
            opacity: win.progress

            MouseArea { anchors.fill: parent }

            Row {
                id: header
                x: Config.px(16)
                y: Config.px(12)
                height: Config.px(28)
                spacing: Config.px(12)

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.search
                    font.pixelSize: Config.px(16)
                    color: Theme.accent
                }

                Item {
                    width: card.width - Config.px(76)
                    height: parent.height

                    TextInput {
                        id: input
                        anchors.fill: parent
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.family: Config.fontFamily
                        font.pixelSize: Config.fontLarge
                        clip: true

                        onTextChanged: { win.query = text; win.selected = 0; }
                        Keys.onDownPressed: win.selected = Math.min(win.selected + 1, win.results.length - 1)
                        Keys.onUpPressed: win.selected = Math.max(win.selected - 1, 0)
                        Keys.onReturnPressed: win.activate()
                        Keys.onEnterPressed: win.activate()
                        Keys.onPressed: event => {
                            if (!(event.modifiers & Qt.ControlModifier)) return;
                            if (event.key === Qt.Key_N || event.key === Qt.Key_J) {
                                win.selected = Math.min(win.selected + 1, win.results.length - 1);
                                event.accepted = true;
                            } else if (event.key === Qt.Key_P || event.key === Qt.Key_K) {
                                win.selected = Math.max(win.selected - 1, 0);
                                event.accepted = true;
                            }
                        }
                    }

                    Txt {
                        anchors.fill: parent
                        visible: input.text === ""
                        text: "Search applications"
                        font.pixelSize: Config.fontLarge
                        color: Theme.muted
                    }
                }
            }

            ListView {
                id: list
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: header.bottom
                anchors.bottom: parent.bottom
                anchors.margins: 10
                anchors.topMargin: 12
                clip: true
                model: win.results
                currentIndex: win.selected
                boundsBehavior: Flickable.StopAtBounds
                onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index

                    width: list.width
                    height: Config.px(40)
                    color: index === win.selected ? Theme.select : "transparent"

                    IconImage {
                        id: appIcon
                        anchors.verticalCenter: parent.verticalCenter
                        x: 10
                        implicitSize: Config.px(24)
                        source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                    }

                    Txt {
                        id: appName
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: appIcon.right
                        anchors.leftMargin: Config.px(12)
                        width: Config.px(200)
                        text: row.modelData.name
                    }

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: appName.right
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        text: row.modelData.genericName || row.modelData.comment || ""
                        font.pixelSize: Config.fontSmall
                        color: Theme.subtext
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: win.selected = row.index
                        onClicked: win.launch(row.modelData)
                    }
                }
            }
        }
    }
}
