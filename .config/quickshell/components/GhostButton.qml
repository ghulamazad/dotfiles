// Borderless button used in the bar and in headers. Soft hover and press fill.
//   active: the thing it opens is showing (accent tint)
//   Left click, right click and the mouse wheel are reported.
import QtQuick
import QtQuick.Layouts
import qs.themes

Item {
    id: root

    property bool active: false
    property bool focusRing: false
    property int padding: Theme.sp2
    default property alias content: row.data
    readonly property bool hovered: mouse.containsMouse

    signal clicked()
    signal rightClicked()
    signal wheel(int delta)

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.ctrlHeight
    opacity: enabled ? 1 : 0.45

    Rectangle {
        anchors.fill: parent
        radius: Theme.rMd
        color: root.active ? Theme.accentSoft
             : mouse.pressed ? Theme.pressed
             : mouse.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.tFast } }
    }

    // RowLayout centres every child vertically, so icon and text share one line.
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: Theme.sp2
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: wheel => { root.wheel(wheel.angleDelta.y); wheel.accepted = true; }
    }
}
