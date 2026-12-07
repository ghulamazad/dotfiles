// Horizontal slider, 0 to 1. Click or drag; `moved(value)` is emitted while dragging.
import QtQuick
import qs.themes

Item {
    id: root

    property real value: 0
    property bool muted: false
    signal moved(real value)

    implicitHeight: Theme.s(22)
    implicitWidth: Theme.s(160)

    readonly property real shown: drag.pressed ? pending : value
    property real pending: value

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: Theme.s(6)
        radius: height / 2
        color: Theme.track

        Rectangle {
            width: Math.max(parent.height, parent.width * root.shown)
            height: parent.height
            radius: height / 2
            color: root.muted ? Theme.textMute : Theme.accent
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: Theme.tFast; easing.type: Theme.ease } }
            Behavior on color { ColorAnimation { duration: Theme.tBase } }
        }
    }

    Rectangle {
        width: Theme.s(14)
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(parent.width - width, parent.width * root.shown - width / 2))
        color: Theme.text
        scale: drag.pressed ? 1.15 : (drag.containsMouse ? 1 : 0.0)
        Behavior on scale { NumberAnimation { duration: Theme.tFast; easing.type: Theme.ease } }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        function set(mx) {
            root.pending = Math.max(0, Math.min(1, mx / width));
            root.moved(root.pending);
        }
        onPressed: mouse => set(mouse.x)
        onPositionChanged: mouse => { if (pressed) set(mouse.x); }
        onWheel: wheel => {
            root.pending = Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
            root.moved(root.pending);
        }
    }
}
