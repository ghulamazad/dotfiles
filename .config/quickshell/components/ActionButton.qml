// Text button for dialogs. primary: filled accent; otherwise a flat grey fill.
import QtQuick
import qs.themes

Item {
    id: root

    property string text: ""
    property bool primary: false
    signal clicked()

    implicitWidth: Math.max(Theme.s(84), label.implicitWidth + Theme.sp5)
    implicitHeight: Theme.s(34)

    Rectangle {
        anchors.fill: parent
        radius: Theme.rMd
        color: root.primary ? (mouse.pressed ? Qt.darker(Theme.accent, 1.15) : mouse.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent)
                            : (mouse.pressed ? Qt.lighter(Theme.track, 1.25) : mouse.containsMouse ? Qt.lighter(Theme.track, 1.12) : Theme.track)
        Behavior on color { ColorAnimation { duration: Theme.tFast } }
    }

    Txt {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.weight: Font.Medium
        color: root.primary ? Theme.accentInk : Theme.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
