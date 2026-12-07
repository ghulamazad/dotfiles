// On/off switch. Reports `toggled()`; the owner flips the state it controls.
import QtQuick
import qs.themes

Item {
    id: root

    property bool checked: false
    signal toggled()

    implicitWidth: Theme.s(38)
    implicitHeight: Theme.s(22)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.track
        Behavior on color { ColorAnimation { duration: Theme.tBase } }
    }

    Rectangle {
        width: parent.height - Theme.s(8)
        height: width
        radius: width / 2
        y: Theme.s(4)
        x: root.checked ? parent.width - width - Theme.s(4) : Theme.s(4)
        color: root.checked ? Theme.accentInk : Theme.textDim
        Behavior on x { NumberAnimation { duration: Theme.tBase; easing.type: Theme.ease } }
        Behavior on color { ColorAnimation { duration: Theme.tBase } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
