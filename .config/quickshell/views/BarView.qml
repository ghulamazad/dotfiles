// The top bar, as a pure view. modules/Bar.qml feeds it real data.
//   left    launcher button, workspaces
//   centre  time and date (opens the calendar)
//   right   Bluetooth, Wi-Fi, volume, battery (each opens a panel)
// One flat solid strip on the top edge: left, centre and right groups.
import QtQuick
import QtQuick.Layouts
import qs.components
import qs.themes

Item {
    id: root

    // -- data
    property var workspaceIds: [1, 2, 3, 4, 5]
    property var workspaceUsed: []
    property int workspaceFocused: 1
    property string time: ""
    property string date: ""
    property string openPanel: ""
    property bool btAvailable: true
    property string btGlyph: Icons.bluetooth
    property bool btActive: false          // a device is connected
    property bool btDim: false             // radio off
    property string netGlyph: Icons.wifi
    property bool netDim: false
    property bool netBad: false
    property string volGlyph: Icons.volumeHigh
    property bool volMuted: false
    property bool batPresent: false
    property string batGlyph: Icons.batteryFull
    property string batText: ""
    property bool batLow: false
    property bool batPlugged: false
    property bool dnd: false               // quiet mode (do not disturb or focus)
    property int unread: 0                 // missed notifications
    property bool focusRunning: false
    property string focusText: ""
    property string focusPhase: "focus"

    // -- events
    signal launcherClicked()
    signal workspacePicked(int id)
    signal clockClicked()
    signal statusClicked(string name)
    signal statusRightClicked(string name)
    signal statusWheel(string name, int delta)

    // Narrow screens: drop the date and the battery percentage.
    readonly property bool compact: width < Theme.s(760)

    implicitHeight: Theme.barSpace

    Rectangle {
        anchors.fill: parent
        color: Theme.panel
    }

    component Group: RowLayout {
        y: Math.round((Theme.barHeight - height) / 2)
        spacing: Theme.s(2)
    }

    Group {
        x: Theme.sp2

        GhostButton {
            onClicked: root.launcherClicked()
            Icon { text: Icons.nixos; color: Theme.accent; size: Theme.s(18) }
        }
        WorkspaceStrip {
            ids: root.workspaceIds
            used: root.workspaceUsed
            focused: root.workspaceFocused
            onPicked: id => root.workspacePicked(id)
        }
    }

    Group {
        anchors.horizontalCenter: parent.horizontalCenter

        GhostButton {
            active: root.openPanel === "calendar"
            onClicked: root.clockClicked()
            Txt { text: root.time; font.weight: Font.DemiBold; font.pixelSize: Theme.fsBody + 1 }
            Txt { visible: !root.compact; text: root.date; role: "dim"; font.pixelSize: Theme.fsSmall }
        }
        GhostButton {
            active: root.openPanel === "focus"
            onClicked: root.statusClicked("focus")
            Icon {
                text: Icons.timer
                color: root.focusRunning ? (root.focusPhase === "focus" ? Theme.accent : Theme.warn) : Theme.textDim
            }
            Txt {
                visible: root.focusRunning
                text: root.focusText
                role: "small"
                color: root.focusPhase === "focus" ? Theme.accent : Theme.warn
            }
        }
    }

    Group {
        anchors.right: parent.right
        anchors.rightMargin: Theme.sp2

        GhostButton {
            active: root.openPanel === "history"
            onClicked: root.statusClicked("history")
            Item {
                implicitWidth: bell.implicitWidth
                implicitHeight: bell.implicitHeight
                Icon {
                    id: bell
                    text: root.dnd ? Icons.bellOff : Icons.bell
                    color: root.dnd ? Theme.warn : Theme.text
                }
                Rectangle {     // unread dot
                    visible: root.unread > 0
                    width: Theme.s(7)
                    height: width
                    radius: width / 2
                    color: Theme.accent
                    x: parent.width - width - Theme.s(1)
                    y: Theme.s(2)
                }
            }
        }
        GhostButton {
            active: root.openPanel === "system"
            onClicked: root.statusClicked("system")
            Icon { text: Icons.chip }
        }
        GhostButton {
            visible: root.btAvailable
            active: root.openPanel === "bluetooth"
            onClicked: root.statusClicked("bluetooth")
            Icon {
                text: root.btGlyph
                color: root.btActive ? Theme.accent : (root.btDim ? Theme.textMute : Theme.text)
            }
        }
        GhostButton {
            active: root.openPanel === "wifi"
            onClicked: root.statusClicked("wifi")
            Icon {
                text: root.netGlyph
                color: root.netBad ? Theme.danger : (root.netDim ? Theme.textMute : Theme.text)
            }
        }
        GhostButton {
            active: root.openPanel === "sound"
            onClicked: root.statusClicked("sound")
            onRightClicked: root.statusRightClicked("sound")
            onWheel: delta => root.statusWheel("sound", delta)
            Icon { text: root.volGlyph; color: root.volMuted ? Theme.danger : Theme.text }
        }
        GhostButton {
            visible: root.batPresent
            active: root.openPanel === "battery"
            onClicked: root.statusClicked("battery")
            Icon {
                text: root.batGlyph
                color: root.batLow ? Theme.danger : (root.batPlugged ? Theme.accent : Theme.text)
            }
            Txt {
                visible: !root.compact
                text: root.batText
                role: "small"
                color: root.batLow ? Theme.danger : Theme.textDim
            }
        }
        GhostButton {
            active: root.openPanel === "power"
            onClicked: root.statusClicked("power")
            Icon { text: Icons.power; color: Theme.textDim }
        }
    }
}
