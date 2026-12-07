// CPU, memory, temperature, load and the busiest processes.
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property real cpu: 0                // 0 to 1
    property real memUsed: 0            // GiB
    property real memTotal: 0
    property real temp: -1              // degrees C, -1 unknown
    property string load: ""
    property var busiest: []                // [{ name, cpu }] cpu in percent of one core

    implicitHeight: col.implicitHeight

    component Meter: Item {
        property string label: ""
        property string value: ""
        property real fraction: 0
        property color tone: Theme.accent
        width: parent ? parent.width : 100
        height: Theme.s(40)

        Txt { text: parent.label; role: "dim"; anchors.left: parent.left }
        Txt { text: parent.value; anchors.right: parent.right; font.weight: Font.Medium }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: Theme.s(6)
            radius: height / 2
            color: Theme.track
            Rectangle {
                width: Math.max(parent.height, parent.width * Math.max(0, Math.min(1, parent.parent.fraction)))
                height: parent.height
                radius: height / 2
                color: parent.parent.tone
                Behavior on width { NumberAnimation { duration: Theme.tSlow; easing.type: Theme.ease } }
                Behavior on color { ColorAnimation { duration: Theme.tBase } }
            }
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader { title: "System"; subtitle: root.load !== "" ? "load  " + root.load : "" }

        Meter {
            label: "CPU"
            value: Math.round(root.cpu * 100) + "%"
            fraction: root.cpu
            tone: root.cpu > 0.9 ? Theme.danger : root.cpu > 0.7 ? Theme.warn : Theme.accent
        }
        Meter {
            label: "Memory"
            value: root.memUsed.toFixed(1) + " / " + root.memTotal.toFixed(1) + " GiB"
            fraction: root.memTotal > 0 ? root.memUsed / root.memTotal : 0
            tone: root.memTotal > 0 && root.memUsed / root.memTotal > 0.9 ? Theme.danger
                : root.memTotal > 0 && root.memUsed / root.memTotal > 0.75 ? Theme.warn : Theme.accent
        }
        Meter {
            visible: root.temp >= 0
            label: "Temperature"
            value: Math.round(root.temp) + " °C"
            fraction: root.temp / 100
            tone: root.temp > 90 ? Theme.danger : root.temp > 80 ? Theme.warn : Theme.accent
        }

        Column {
            width: parent.width
            visible: root.busiest.length > 0
            Section { text: "Busiest (average since start)"; width: parent.width }
            Repeater {
                model: root.busiest
                delegate: Item {
                    required property var modelData
                    width: parent.width
                    height: Theme.s(28)
                    Txt { anchors.left: parent.left; width: parent.width - Theme.s(64); text: modelData.name; elide: Text.ElideRight; height: parent.height }
                    Txt { anchors.right: parent.right; text: modelData.cpu.toFixed(0) + "%"; role: "dim"; height: parent.height }
                }
            }
        }

        KeyHints { hints: [["esc", "close"]] }
    }
}
