// Title on the left, controls (switch, button) on the right, on a raised band
// that runs edge to edge across the top of the card.
import QtQuick
import qs.themes

Item {
    id: root
    property string title: ""
    property string subtitle: ""
    default property alias trailing: right.data

    width: parent ? parent.width : implicitWidth
    implicitHeight: Theme.s(34)

    Rectangle {      // band, drawn over the card padding (PanelCard clips it)
        z: -1
        x: -Theme.sp3
        y: -Theme.sp3
        width: parent.width + Theme.sp3 * 2
        height: parent.height + Theme.sp3 + Theme.sp1
        color: Theme.raised
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        Txt { text: root.title; role: "title" }
        Txt { visible: root.subtitle !== ""; text: root.subtitle; role: "caption"; font.letterSpacing: 0 }
    }

    Row {
        id: right
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        spacing: Theme.sp3
        layoutDirection: Qt.RightToLeft
    }
}
