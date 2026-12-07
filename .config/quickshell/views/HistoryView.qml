// Missed notifications, newest first, and the do-not-disturb switch.
//   Up / Down  select    Delete  remove one    C  clear all    D  do not disturb
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property var items: []          // [{ id, appName, summary, body, urgent, time }]
    property bool quiet: false      // do not disturb is on
    property real now: Date.now()
    readonly property int visibleRows: 6

    signal quietToggled()
    signal removed(int id)
    signal cleared()

    count: items.length
    implicitHeight: col.implicitHeight
    onSecondary: index => removed(items[index].id)
    onKeyPressed: event => {
        if (event.key === Qt.Key_C) { cleared(); event.accepted = true; }
        else if (event.key === Qt.Key_D) { quietToggled(); event.accepted = true; }
    }

    function ago(time) {
        const s = Math.max(0, Math.round((now - time) / 1000));
        if (s < 60) return "now";
        if (s < 3600) return Math.floor(s / 60) + "m";
        if (s < 86400) return Math.floor(s / 3600) + "h";
        return Math.floor(s / 86400) + "d";
    }

    Timer { interval: 30000; repeat: true; running: root.visible; onTriggered: root.now = Date.now() }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader {
            title: "Notifications"
            subtitle: root.items.length === 0 ? "" : root.items.length + " kept"
            Switch { checked: root.quiet; onToggled: root.quietToggled() }
            Txt { text: "Quiet"; role: "dim"; anchors.verticalCenter: parent ? parent.verticalCenter : undefined }
        }

        ListView {
            id: list
            width: parent.width
            height: Math.min(root.items.length, root.visibleRows) * Theme.s(46)
            visible: root.items.length > 0
            clip: true
            model: root.items
            boundsBehavior: Flickable.StopAtBounds
            currentIndex: root.currentIndex
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

            delegate: ListItem {
                required property var modelData
                required property int index
                width: list.width
                glyph: modelData.urgent ? Icons.bell : Icons.bell
                glyphColor: modelData.urgent ? Theme.danger : Theme.textDim
                title: modelData.summary !== "" ? modelData.summary : modelData.appName
                subtitle: modelData.appName + (modelData.body !== "" ? "  ·  " + modelData.body.replace(/\n/g, " ") : "")
                trailing: root.ago(modelData.time)
                current: root.activeFocus && root.currentIndex === index
                onClicked: root.currentIndex = index
                onRightClicked: root.removed(modelData.id)
            }
        }

        Txt {
            visible: root.items.length === 0
            width: parent.width
            height: Theme.s(64)
            horizontalAlignment: Text.AlignHCenter
            text: "Nothing missed"
            role: "mute"
        }

        KeyHints { hints: [["↑↓", "select"], ["Del", "remove"], ["C", "clear"], ["D", "quiet"]] }
    }
}
