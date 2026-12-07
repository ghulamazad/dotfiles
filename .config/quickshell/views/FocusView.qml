// Focus timer: work block, then break.
//   Space / Enter  start or pause     R  reset     S  skip to the other phase
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property string phase: "focus"
    property bool running: false
    property string clockText: "50:00"
    property real fraction: 0           // elapsed part of the block, 0 to 1
    property int completed: 0
    property int focusMinutes: 50
    property int breakMinutes: 10

    signal toggled()
    signal resetRequested()
    signal skipRequested()

    implicitHeight: col.implicitHeight
    count: 1
    onActivated: toggled()
    onKeyPressed: event => {
        if (event.key === Qt.Key_Space) { toggled(); event.accepted = true; }
        else if (event.key === Qt.Key_R) { resetRequested(); event.accepted = true; }
        else if (event.key === Qt.Key_S) { skipRequested(); event.accepted = true; }
    }

    readonly property color tone: phase === "focus" ? Theme.accent : Theme.warn

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader {
            title: root.phase === "focus" ? "Focus" : "Break"
            subtitle: root.focusMinutes + " min focus, " + root.breakMinutes + " min break"
        }

        Txt {
            text: root.clockText
            role: "display"
            font.pixelSize: Theme.s(52)
            color: root.running ? Theme.text : Theme.textDim
        }

        Rectangle {
            width: parent.width
            height: Theme.s(6)
            radius: height / 2
            color: Theme.track
            Rectangle {
                width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, root.fraction)))
                height: parent.height
                radius: height / 2
                color: root.tone
                Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.Linear } }
            }
        }

        Row {
            spacing: Theme.sp2
            ActionButton { text: root.running ? "Pause" : "Start"; primary: true; onClicked: root.toggled() }
            ActionButton { text: "Reset"; onClicked: root.resetRequested() }
            ActionButton { text: "Skip"; onClicked: root.skipRequested() }
        }

        Txt {
            text: root.completed === 0 ? "No focus blocks finished yet" : root.completed + " focus block" + (root.completed === 1 ? "" : "s") + " finished"
            role: "dim"
            font.pixelSize: Theme.fsSmall
        }

        KeyHints { hints: [["Space", "start/pause"], ["R", "reset"], ["S", "skip"], ["esc", "close"]] }
    }
}
