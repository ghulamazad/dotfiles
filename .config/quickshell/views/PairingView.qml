// The Bluetooth pairing question.
//   confirm / authorize / service   Y accepts, N or Escape refuses (buttons work too)
//   pin / passkey                   type the code, Enter sends, Escape cancels
//   display                         shows a code to type on the other device
// Accepting a pairing is a security decision, so Enter alone never accepts it.
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property string kind: "confirm"
    property string name: ""
    property string code: ""              // shown code, "" when there is none

    readonly property bool needsInput: kind === "pin" || kind === "passkey"

    signal accepted(string text)
    signal refused()

    implicitHeight: col.implicitHeight
    onCloseRequested: refused()
    onKeyPressed: event => {
        if (needsInput) return;
        if (event.key === Qt.Key_Y) { accepted(""); event.accepted = true; }
        else if (event.key === Qt.Key_N) { refused(); event.accepted = true; }
    }

    function focusInput() { if (needsInput) input.focusInput(); else forceActiveFocus(); }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            role: "title"
            text: root.kind === "confirm" ? "Pair with " + root.name + "?"
                : root.kind === "authorize" ? "Allow " + root.name + " to pair?"
                : root.kind === "service" ? "Allow " + root.name + " to connect?"
                : root.kind === "pin" ? "PIN for " + root.name
                : root.kind === "passkey" ? "Passkey for " + root.name
                : "Type this on " + root.name
        }

        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            role: "dim"
            text: root.kind === "confirm" && root.code !== "" ? "Check that this code matches the one on the device."
                : root.kind === "confirm" ? "Confirm that you want to pair with this device."
                : root.kind === "pin" ? "Enter the PIN the device expects (often 0000)."
                : root.kind === "passkey" ? "Enter the 6 digit code shown on the device."
                : root.kind === "display" ? "Then press Enter on that device if it asks."
                : "This device wants to connect."
        }

        Surface {
            visible: root.code !== ""
            width: parent.width
            height: Theme.s(64)
            tone: "raised"
            radius: Theme.rMd
            Txt {
                anchors.centerIn: parent
                text: root.code
                role: "display"
                font.weight: Font.DemiBold
                font.letterSpacing: Theme.s(4)
                color: Theme.accent
            }
        }

        TextField {
            id: input
            visible: root.needsInput
            width: parent.width
            placeholder: root.kind === "pin" ? "PIN" : "Passkey"
            onAccepted: if (text !== "") root.accepted(text)
            onEscaped: root.refused()
        }

        Row {
            spacing: Theme.sp2
            layoutDirection: Qt.RightToLeft
            width: parent.width

            ActionButton {
                text: root.kind === "display" ? "Close" : root.needsInput ? "OK" : root.kind === "confirm" ? "Pair" : "Allow"
                primary: true
                onClicked: root.needsInput ? (input.text !== "" ? root.accepted(input.text) : undefined) : root.accepted("")
            }
            ActionButton {
                visible: root.kind !== "display"
                text: "Cancel"
                onClicked: root.refused()
            }
        }

        KeyHints {
            hints: root.needsInput ? [["Enter", "send"], ["esc", "cancel"]]
                 : root.kind === "display" ? [["esc", "close"]]
                 : [["Y", "yes"], ["N", "no"]]
        }
    }
}
