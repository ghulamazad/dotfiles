// Footer of keyboard hints on a raised band that runs edge to edge across the
// bottom of the card. Model is a list of [key, action] pairs.
//   KeyHints { hints: [["↑↓", "select"], ["Enter", "connect"], ["esc", "close"]] }
import QtQuick
import qs.themes

Item {
    id: root
    property var hints: []

    width: parent ? parent.width : 200
    implicitHeight: flow.implicitHeight

    Rectangle {      // band, drawn over the card padding (PanelCard clips it)
        z: -1
        x: -Theme.sp3
        y: -Theme.sp1
        width: parent.width + Theme.sp3 * 2
        height: parent.height + Theme.sp1 + Theme.sp3
        color: Theme.raised
    }

    Flow {
        id: flow
        width: parent.width
        spacing: Theme.sp3

        Repeater {
            model: root.hints
            delegate: Row {
                id: hint
                required property var modelData
                spacing: Theme.sp1

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: keyText.implicitWidth + Theme.s(10)
                    height: Theme.s(20)
                    radius: Theme.rSm
                    color: Theme.track
                    Txt {
                        id: keyText
                        anchors.centerIn: parent
                        text: hint.modelData[0]
                        role: "small"
                        color: Theme.textDim
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: hint.modelData[1]
                    role: "caption"
                    font.letterSpacing: 0
                }
            }
        }
    }
}
