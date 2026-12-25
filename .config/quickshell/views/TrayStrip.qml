// Background apps (the system tray), one icon each. Collapses to nothing and
// expands with a short slide; the owner decides when with `shown`.
//   items: [{ title, iconSource }]
//   left click: clicked(i, x, y)   middle click: middleClicked(i)
//   right click: rightClicked(i, x, y)
//   x/y is the bottom-left of the icon, in this item's coordinates (where a
//   menu should open).
// Pure view: the owner passes the list and reacts to the signals.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import qs.components
import qs.themes

Item {
    id: root

    property var items: []
    property bool expanded: false
    property int iconSize: Theme.s(14)

    signal clicked(int index, real x, real y)
    signal middleClicked(int index)
    signal rightClicked(int index, real x, real y)

    // 0 = collapsed, 1 = fully open.
    property real shown: expanded ? 1 : 0
    Behavior on shown { NumberAnimation { duration: Theme.tBase; easing.type: Theme.ease } }

    implicitHeight: Theme.barHeight
    implicitWidth: Math.round(row.implicitWidth * shown)
    opacity: shown
    visible: shown > 0.01 && items.length > 0
    clip: true

    Row {
        id: row
        height: parent.height
        spacing: Theme.s(2)

        Repeater {
            model: root.items

            delegate: Item {
                id: entry
                required property var modelData
                required property int index

                width: Theme.s(30)
                height: Theme.barHeight

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: Theme.ctrlHeight
                    radius: Theme.rSm
                    color: hit.pressed ? Theme.pressed : hit.containsMouse ? Theme.hover : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.tFast } }
                }

                IconImage {
                    anchors.centerIn: parent
                    visible: entry.modelData.iconSource !== ""
                    source: entry.modelData.iconSource
                    implicitSize: root.iconSize
                }
                Txt {    // no icon given: first letter of the title
                    anchors.centerIn: parent
                    visible: entry.modelData.iconSource === ""
                    text: (entry.modelData.title || "?").charAt(0).toUpperCase()
                    role: "dim"
                }

                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mouse => {
                        const p = entry.mapToItem(root, 0, entry.height);
                        if (mouse.button === Qt.MiddleButton) root.middleClicked(entry.index);
                        else if (mouse.button === Qt.RightButton) root.rightClicked(entry.index, p.x, p.y);
                        else root.clicked(entry.index, p.x, p.y);
                    }
                }
            }
        }
    }
}
