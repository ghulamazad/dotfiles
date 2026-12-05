// Sound panel: output volume slider, mute switch, and the output devices
// (click one to make it the default). UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    PopPanel {
        id: win
        required property var modelData
        screen: modelData
        name: "sound"

        // Hardware outputs only (not the per-application streams).
        readonly property var sinks: Array.from(Pipewire.nodes.values)
            .filter(n => n.isSink && !n.isStream && n.audio !== null)

        function label(node) {
            return node.nickname !== "" ? node.nickname : (node.description !== "" ? node.description : node.name);
        }

        // Device nodes must be tracked for their audio properties to be valid.
        PwObjectTracker { objects: win.sinks }

        PanelHeader { title: "Sound" }

        Row {
            width: parent.width
            spacing: Config.px(10)
            visible: Audio.available

            Txt {
                id: volIcon
                width: Config.px(24)
                height: Config.px(22)
                horizontalAlignment: Text.AlignHCenter
                text: (Audio.muted || Audio.volume === 0) ? Icons.volumeMuted : Icons.volume(Audio.volume)
                color: Audio.muted ? Theme.red : Theme.text
                font.pixelSize: Config.px(16)
            }
            Slider {
                width: parent.width - volIcon.width - pct.width - Config.px(20)
                value: Audio.volume
                onMoved: v => Audio.setVolume(v)
            }
            Txt {
                id: pct
                width: Config.px(40)
                height: Config.px(22)
                horizontalAlignment: Text.AlignRight
                text: Math.round(Audio.volume * 100) + "%"
            }
        }

        ToggleRow {
            visible: Audio.available
            label: "Mute"
            checked: Audio.muted
            onToggled: Audio.toggleMute()
        }

        Txt {
            width: parent.width
            visible: !Audio.available
            text: "No audio output."
            color: Theme.subtext
        }

        Divider {}

        Column {
            width: parent.width
            spacing: Config.px(2)
            SectionLabel { text: "OUTPUT DEVICES"; height: Config.px(24) }

            Repeater {
                model: win.sinks

                delegate: ListRow {
                    required property var modelData
                    glyph: /headphone|headset/i.test(modelData.name + modelData.description) ? Icons.headphones : Icons.speaker
                    glyphColor: Audio.sink === modelData ? Theme.accent : Theme.text
                    title: win.label(modelData)
                    subtitle: Audio.sink === modelData ? "Default output" : ""
                    highlighted: Audio.sink === modelData
                    onClicked: Pipewire.preferredDefaultAudioSink = modelData
                }
            }

            Txt {
                width: parent.width
                visible: win.sinks.length === 0
                text: "No output devices found."
                color: Theme.subtext
            }
        }
    }
}
