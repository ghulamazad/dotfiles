// Charge level, state and the time left or until full (when UPower knows it).
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property int percent: 0
    property real fraction: 0
    property string stateText: ""
    property string timeText: ""
    property bool charging: false
    property bool low: false

    implicitHeight: col.implicitHeight

    readonly property color tone: low ? Theme.danger : (charging ? Theme.accent : Theme.text)

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader { title: "Battery" }

        Row {
            spacing: Theme.sp2
            Txt { text: root.percent; role: "display"; color: root.tone }
            Txt { text: "%"; role: "title"; color: Theme.textDim; y: Theme.s(14) }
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
                color: root.low ? Theme.danger : Theme.accent
                Behavior on width { NumberAnimation { duration: Theme.tSlow; easing.type: Theme.ease } }
            }
        }

        Column {
            spacing: 2
            Txt { text: root.stateText }
            Txt {
                visible: root.timeText !== ""
                text: (root.charging ? "Full in " : "About ") + root.timeText + (root.charging ? "" : " left")
                role: "dim"
            }
        }
    }
}
