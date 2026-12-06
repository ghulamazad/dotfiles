// The Bluetooth pairing question, centred on the focused monitor.
//   Pair / Allow button   yes (a click is needed on purpose: no Enter shortcut)
//   Escape, click outside or Cancel   no
//   PIN and passkey requests: type, then Enter or OK
// Fed by services/BluetoothAgent.qml. UNTESTED against real devices.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    Overlay {
        id: win
        required property var modelData
        screen: modelData

        readonly property var req: BluetoothAgent.request
        readonly property string kind: req !== null ? req.kind : ""
        readonly property bool needsInput: kind === "pin" || kind === "passkey"
        readonly property bool hasCode: req !== null && req.passkey !== "" && req.passkey !== "0"

        open: req !== null
        layerNamespace: "qs-pairing"
        onCloseRequested: BluetoothAgent.answer(false)
        onShown: if (needsInput) input.forceActiveFocus()
        onOpenChanged: if (open) input.text = ""

        function accept() {
            if (kind === "display") BluetoothAgent.answer(true);
            else if (needsInput) { if (input.text !== "") BluetoothAgent.answer(true, input.text); }
            else BluetoothAgent.answer(true);
        }

        Card {
            id: card
            anchors.centerIn: parent
            width: Config.px(380)
            height: col.implicitHeight + Config.px(32)
            opacity: win.progress

            MouseArea { anchors.fill: parent }

            Column {
                id: col
                x: Config.px(16)
                y: Config.px(16)
                width: card.width - Config.px(32)
                spacing: Config.px(12)

                Txt {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.bold: true
                    font.pixelSize: Config.fontLarge
                    text: {
                        if (win.req === null) return "";
                        switch (win.kind) {
                        case "confirm": return "Pair with " + win.req.name + "?";
                        case "authorize": return "Allow " + win.req.name + " to pair?";
                        case "service": return "Allow " + win.req.name + " to connect?";
                        case "pin": return "PIN for " + win.req.name;
                        case "passkey": return "Passkey for " + win.req.name;
                        case "display": return "Type this on " + win.req.name;
                        }
                        return "";
                    }
                }

                Txt {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    color: Theme.subtext
                    visible: text !== ""
                    text: win.kind === "confirm" && win.hasCode ? "Check that this code matches the one shown on the device."
                        : win.kind === "confirm" ? "Confirm that you want to pair with this device."
                        : win.kind === "pin" ? "Enter the PIN the device expects (often 0000)."
                        : win.kind === "passkey" ? "Enter the 6 digit code shown on the device."
                        : win.kind === "display" ? "Then press Enter on that device if it asks."
                        : ""
                }

                Txt {
                    visible: (win.kind === "confirm" && win.hasCode) || win.kind === "display"
                    text: win.req === null ? "" : (win.kind === "confirm" ? BluetoothAgent.code(win.req.passkey) : win.req.passkey)
                    font.pixelSize: Config.px(30)
                    font.bold: true
                    color: Theme.accent
                }

                Rectangle {
                    visible: win.needsInput
                    width: parent.width
                    height: Config.px(30)
                    color: Theme.surface
                    border.color: Theme.accent
                    border.width: 1

                    TextInput {
                        id: input
                        anchors.fill: parent
                        anchors.margins: Config.px(6)
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.text
                        selectionColor: Theme.accent
                        font.family: Config.fontFamily
                        font.pixelSize: Config.fontSize
                        maximumLength: 16
                        clip: true
                        onAccepted: win.accept()
                        Keys.onEscapePressed: BluetoothAgent.answer(false)
                    }
                }

                Row {
                    spacing: Config.px(10)

                    Rectangle {
                        width: Config.px(110)
                        height: Config.px(30)
                        color: Theme.surface
                        border.color: Theme.accent
                        border.width: 1
                        Txt {
                            anchors.centerIn: parent
                            color: Theme.accent
                            text: win.kind === "display" ? "Close"
                                : win.needsInput ? "OK"
                                : win.kind === "confirm" ? "Pair" : "Allow"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.accept()
                        }
                    }

                    Rectangle {
                        visible: win.kind !== "display"
                        width: Config.px(110)
                        height: Config.px(30)
                        color: Theme.surface
                        border.color: Theme.border
                        border.width: 1
                        Txt {
                            anchors.centerIn: parent
                            text: "Cancel"
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: BluetoothAgent.answer(false)
                        }
                    }
                }
            }
        }
    }
}
