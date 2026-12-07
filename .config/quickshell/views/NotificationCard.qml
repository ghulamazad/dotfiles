// One notification. Slides in, shows how long it stays (a thin line that
// shrinks), pauses while the pointer is over it.
//   lifetime   milliseconds before expired() fires; 0 keeps it until dismissed
//   urgent     sage line becomes red and the card never expires on its own
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Widgets
import qs.components
import qs.themes

Surface {
    id: root

    property string appName: ""
    property string summary: ""
    property string body: ""
    property string iconSource: ""
    property var actions: []            // [{ id, text }]
    property bool urgent: false
    property int lifetime: 6000
    readonly property bool hovered: hover.containsMouse

    signal dismissed()
    signal expired()
    signal actionInvoked(string id)

    implicitHeight: content.implicitHeight + Theme.sp3 * 2
    radius: 0
    color: Theme.raised
    clip: true

    // enter
    opacity: 0
    transform: Translate { id: slide; x: Theme.s(24) }
    Component.onCompleted: enter.start()
    ParallelAnimation {
        id: enter
        NumberAnimation { target: root; property: "opacity"; to: 1; duration: Theme.tBase; easing.type: Theme.ease }
        NumberAnimation { target: slide; property: "x"; to: 0; duration: Theme.tSlow; easing.type: Theme.ease }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: root.dismissed()
    }

    Row {
        id: content
        x: Theme.sp3
        y: Theme.sp3
        width: parent.width - Theme.sp3 * 2
        spacing: Theme.sp3

        Item {
            visible: root.iconSource !== ""
            width: Theme.s(36)
            height: Theme.s(36)
            IconImage {
                anchors.fill: parent
                implicitSize: Theme.s(36)
                source: root.iconSource
            }
        }

        Column {
            width: parent.width - (root.iconSource !== "" ? Theme.s(36) + Theme.sp3 : 0)
            spacing: Theme.s(3)

            Item {
                width: parent.width
                height: Theme.s(16)
                Txt {
                    anchors.left: parent.left
                    anchors.right: close.left
                    anchors.rightMargin: Theme.sp2
                    height: parent.height
                    text: root.appName
                    role: "caption"
                    font.letterSpacing: 0
                    elide: Text.ElideRight
                }
                Icon {
                    id: close
                    anchors.right: parent.right
                    height: parent.height
                    width: Theme.s(16)
                    text: Icons.close
                    size: Theme.s(12)
                    color: closeArea.containsMouse ? Theme.text : Theme.textMute
                    opacity: root.hovered ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.tFast } }
                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        anchors.margins: -Theme.s(4)
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.dismissed()
                    }
                }
            }

            Txt {
                width: parent.width
                text: root.summary
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            Txt {
                visible: text !== ""
                width: parent.width
                text: root.body
                textFormat: Text.PlainText
                wrapMode: Text.WordWrap
                maximumLineCount: 4
                elide: Text.ElideRight
                role: "dim"
                font.pixelSize: Theme.fsSmall
            }

            Row {
                visible: root.actions.length > 0
                topPadding: Theme.sp1
                spacing: Theme.sp2
                Repeater {
                    model: root.actions
                    delegate: ActionButton {
                        required property var modelData
                        text: modelData.text
                        implicitHeight: Theme.s(28)
                        onClicked: root.actionInvoked(modelData.id)
                    }
                }
            }
        }
    }

    Rectangle {      // tonal separator between stacked cards
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.base
    }

    Rectangle {      // left stripe: sage, or red for critical
        width: 3
        height: parent.height
        color: root.urgent ? Theme.danger : Theme.accent
    }

    // time left
    Rectangle {
        visible: root.lifetime > 0 && !root.urgent
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: 0
        height: 2
        color: Theme.accentLine
        width: parent.width * life.fraction
    }
    QtObject {
        id: life
        property real fraction: 1
        property NumberAnimation drain: NumberAnimation {
            target: life
            property: "fraction"
            from: 1
            to: 0
            duration: Math.max(1, root.lifetime)
            running: root.lifetime > 0 && !root.urgent
            paused: root.hovered
            onFinished: root.expired()
        }
    }
}
