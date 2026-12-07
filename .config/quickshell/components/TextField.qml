// Single-line input in the shell's style (launcher search, Wi-Fi password).
import QtQuick
import qs.config
import qs.themes

Rectangle {
    id: root

    property alias text: input.text
    property alias echoMode: input.echoMode
    property string placeholder: ""
    property string glyph: ""
    readonly property bool focused: input.activeFocus

    signal accepted()
    signal escaped()
    signal navigate(int dir)     // up/down arrows: -1 or +1

    function focusInput() { input.forceActiveFocus(); }

    implicitHeight: Theme.s(38)
    radius: Theme.rMd
    color: Theme.surface

    Rectangle {      // focus line
        anchors.bottom: parent.bottom
        width: parent.width
        height: 2
        color: input.activeFocus ? Theme.accent : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.tFast } }
    }

    Icon {
        id: lead
        visible: root.glyph !== ""
        x: Theme.sp3
        width: Theme.s(18)
        height: parent.height
        text: root.glyph
        color: Theme.textMute
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: lead.visible ? lead.x + lead.width + Theme.sp2 : Theme.sp3
        anchors.rightMargin: Theme.sp3
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.text
        selectionColor: Theme.accentLine
        selectedTextColor: Theme.text
        font.pixelSize: Theme.fsBody
        font.family: Config.uiFont
        clip: true
        // Handled here (and marked accepted) so Enter does not also reach a parent NavScope.
        Keys.onReturnPressed: event => { root.accepted(); event.accepted = true; }
        Keys.onEnterPressed: event => { root.accepted(); event.accepted = true; }
        Keys.onEscapePressed: event => root.escaped()
        Keys.onUpPressed: event => root.navigate(-1)
        Keys.onDownPressed: event => root.navigate(1)
        Keys.onPressed: event => {
            if (!(event.modifiers & Qt.ControlModifier)) return;
            if (event.key === Qt.Key_N || event.key === Qt.Key_J) { root.navigate(1); event.accepted = true; }
            else if (event.key === Qt.Key_P || event.key === Qt.Key_K) { root.navigate(-1); event.accepted = true; }
        }

        Txt {
            anchors.fill: parent
            visible: input.text === "" && !input.preeditText
            text: root.placeholder
            role: "mute"
        }
    }
}
