// Workspace numbers. The focused one is sage with an underline on the bar's
// bottom edge; numbers with windows are light, empty ones dim.
// Pure view: the owner passes the list and reacts to the signal.
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

Item {
    id: root

    property var ids: [1, 2, 3, 4, 5]
    property var used: []          // ids that have windows
    property int focused: 1

    signal picked(int id)

    implicitHeight: Theme.barHeight
    implicitWidth: row.implicitWidth

    Row {
        id: row
        height: parent.height

        Repeater {
            model: root.ids

            delegate: Item {
                id: ws
                required property int modelData
                readonly property bool isFocused: modelData === root.focused
                readonly property bool inUse: root.used.indexOf(modelData) >= 0

                width: Theme.s(26)
                height: Theme.barHeight

                Txt {
                    anchors.centerIn: parent
                    text: ws.modelData
                    font.weight: ws.isFocused ? Font.Bold : Font.Normal
                    color: ws.isFocused ? Theme.accent
                         : hit.containsMouse ? Theme.text
                         : ws.inUse ? Theme.textDim : Theme.textMute
                    Behavior on color { ColorAnimation { duration: Theme.tFast } }
                }

                Rectangle {      // underline of the focused workspace
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 2
                    width: ws.isFocused ? parent.width - Theme.sp2 : 0
                    color: Theme.accent
                    Behavior on width { NumberAnimation { duration: Theme.tBase; easing.type: Theme.ease } }
                }

                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(ws.modelData)
                }
            }
        }
    }
}
