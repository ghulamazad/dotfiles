// The Bluetooth pairing question, centred on the focused monitor.
// Fed by services/BluetoothAgent.qml. UNTESTED against real devices.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    Overlay {
        id: win
        required property var modelData
        screen: modelData

        readonly property var req: BluetoothAgent.request

        open: req !== null
        layerNamespace: "qs-pairing"
        onCloseRequested: BluetoothAgent.answer(false)
        onShown: view.focusInput()

        PanelCard {
            progress: win.progress
            align: "center"
            cardWidth: Theme.s(400)
            topOffset: Theme.barSpace

            PairingView {
                id: view
                width: parent.width
                kind: win.req !== null ? win.req.kind : "confirm"
                name: win.req !== null ? win.req.name : ""
                code: win.req === null ? ""
                    : win.req.kind === "confirm" ? (win.req.passkey !== "" && win.req.passkey !== "0" ? BluetoothAgent.code(win.req.passkey) : "")
                    : win.req.kind === "display" ? win.req.passkey : ""
                onAccepted: text => BluetoothAgent.answer(true, text)
                onRefused: BluetoothAgent.answer(false)
            }
        }
    }
}
