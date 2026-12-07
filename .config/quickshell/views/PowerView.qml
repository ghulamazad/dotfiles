// Power menu: lock, suspend, log out, reboot, power off.
//   Up / Down select      Enter act      Esc close
// Log out, reboot and power off ask for a second Enter before they run, so one
// slip of the keyboard cannot end the session.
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

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader { title: "Power" }

        Column {
            width: parent.width

            Repeater {
                model: root.actions
                delegate: ListItem {
                    required property var modelData
                    required property int index
                    width: parent.width
                    glyph: modelData.glyph
                    glyphColor: root.armed === index ? Theme.danger : Theme.textDim
                    title: root.armed === index ? "Press Enter to confirm" : modelData.name
                    subtitle: root.armed === index ? modelData.name : ""
                    current: root.activeFocus && root.currentIndex === index
                    onClicked: { root.currentIndex = index; root.run(index); }
                }
            }
        }

        KeyHints { hints: [["↑↓", "select"], ["Enter", "run"], ["esc", "close"]] }
    }
}
