// One row of a list: icon or app icon, title, subtitle, optional trailing text.
//   current: the keyboard selection (soft fill + accent edge)
//   active:  the thing this row represents is in use (connected, default output)
// Left click -> clicked(), right click -> rightClicked().
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.themes

Item {
    id: root

    property string glyph: ""
    property color glyphColor: active ? Theme.accent : Theme.textDim
    property string iconSource: ""      // image://icon/... (apps), overrides glyph
    property string title: ""
    property string subtitle: ""
    property string trailing: ""
    property bool current: false
    property bool active: false
    property bool busy: false
    readonly property bool hovered: mouse.containsMouse

    signal clicked()
    signal rightClicked()

    implicitHeight: subtitle !== "" ? Theme.s(46) : Theme.rowHeight
    implicitWidth: Theme.s(240)

    Rectangle {
        anchors.fill: parent
        radius: Theme.rMd
        color: root.current ? Theme.raised
             : mouse.pressed ? Theme.pressed
             : mouse.containsMouse ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.tFast } }
    }

    Rectangle {      // selection edge
        visible: root.current
        width: 2
        height: parent.height - Theme.s(16)
        radius: 1
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        color: Theme.accent
    }

    Item {
        id: lead
        x: Theme.sp3
        width: Theme.s(28)
        height: parent.height
        visible: root.glyph !== "" || root.iconSource !== ""

        // Rounded chip behind a glyph: accent tint when the row is in use.
        Rectangle {
            visible: root.iconSource === ""
            anchors.centerIn: parent
            width: Theme.s(28)
            height: width
            radius: Theme.rSm
            color: root.active ? Theme.accentSoft : Theme.raised
            Behavior on color { ColorAnimation { duration: Theme.tFast } }
        }
        Icon {
            anchors.centerIn: parent
            visible: root.iconSource === ""
            text: root.glyph
            color: root.glyphColor
            size: Theme.s(16)
        }
        IconImage {
            anchors.centerIn: parent
            visible: root.iconSource !== ""
            source: root.iconSource
            implicitSize: Theme.s(24)
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        x: lead.visible ? lead.x + lead.width + Theme.sp3 : Theme.sp3
        width: parent.width - x - (trail.visible ? trail.width + Theme.sp4 : Theme.sp4)
        spacing: 1

        Txt {
            width: parent.width
            text: root.title
            elide: Text.ElideRight
            color: root.active ? Theme.text : Theme.text
            font.weight: root.active ? Font.Medium : Font.Normal
        }
        Txt {
            width: parent.width
            visible: root.subtitle !== ""
            text: root.subtitle
            role: "caption"
            font.letterSpacing: 0
            elide: Text.ElideRight
        }
    }

    Txt {
        id: trail
        visible: root.trailing !== ""
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: Theme.sp3
        text: root.trailing
        role: "small"
        color: root.active ? Theme.accent : Theme.textMute
    }

    Rectangle {      // dot for the row in use, when there is no trailing text
        visible: root.active && root.trailing === ""
        width: Theme.s(6)
        height: width
        radius: width / 2
        color: Theme.accent
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: Theme.sp3
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
