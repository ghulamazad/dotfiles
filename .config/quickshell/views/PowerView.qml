// Power menu as a row of big icon tiles (lock, suspend, log out, reboot,
// power off), in the style of the GNOME power dialog.
//   Left / Right (or H / L, Tab) select      Enter act      Esc close
// Log out, reboot and power off ask for a second Enter before they run, so one
// slip of the keyboard cannot end the session. The tile then turns red.
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    readonly property var actions: [
        { key: "lock",     name: "Lock",      glyph: Icons.lock,    confirm: false },
        { key: "suspend",  name: "Suspend",   glyph: Icons.suspend, confirm: false },
        { key: "logout",   name: "Log out",   glyph: Icons.logout,  confirm: true },
        { key: "reboot",   name: "Reboot",    glyph: Icons.reboot,  confirm: true },
        { key: "poweroff", name: "Power off", glyph: Icons.power,   confirm: true }
    ]
    // Index waiting for its second Enter, or -1.
    property int armed: -1

    signal chosen(string key)

    count: actions.length
    implicitHeight: col.implicitHeight
    onCurrentIndexChanged: armed = -1
    onActiveFocusChanged: armed = -1

    function run(index) {
        const a = actions[index];
        if (a.confirm && armed !== index) { armed = index; return; }
        armed = -1;
        chosen(a.key);
    }
    onActivated: index => run(index)

    // Left / Right and the vim keys move across the row (Up / Down and Tab
    // are already handled by NavScope).
    onKeyPressed: event => {
        if (event.key === Qt.Key_Right || event.key === Qt.Key_L) { move(1); event.accepted = true; }
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_H) { move(-1); event.accepted = true; }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader { title: "Power" }

        Row {
            id: row
            width: parent.width

            Repeater {
                model: root.actions
                delegate: Item {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool current: root.activeFocus && root.currentIndex === index
                    readonly property bool isArmed: root.armed === index

                    width: row.width / root.actions.length
                    height: Theme.s(92)

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: Theme.sp1
                        radius: Theme.rMd
                        color: tile.isArmed ? Theme.danger
                             : tile.current ? Theme.raised
                             : area.pressed ? Theme.pressed
                             : area.containsMouse ? Theme.hover : "transparent"
                        Behavior on color { ColorAnimation { duration: Theme.tFast } }
                    }
                    Rectangle {      // selection edge, along the top
                        visible: tile.current && !tile.isArmed
                        width: parent.width - Theme.s(28)
                        height: 2
                        radius: 1
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Theme.sp1
                        color: Theme.accent
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: Theme.sp2
                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.glyph
                            size: Theme.s(28)
                            color: tile.isArmed ? Theme.accentInk
                                 : tile.current ? Theme.accent : Theme.textDim
                        }
                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            role: "small"
                            text: tile.isArmed ? "Confirm?" : tile.modelData.name
                            color: tile.isArmed ? Theme.accentInk
                                 : tile.current ? Theme.text : Theme.textDim
                        }
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: { root.currentIndex = tile.index; root.run(tile.index); }
                    }
                }
            }
        }

        KeyHints { hints: [["←→", "select"], ["Enter", "run"], ["esc", "close"]] }
    }
}
