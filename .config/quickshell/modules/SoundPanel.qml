// Sound dropdown: volume, mute, output devices. UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.services
import qs.themes
import qs.views

Variants {
    model: Quickshell.screens

    PopupHost {
        id: win
        required property var modelData
        screen: modelData
        name: "sound"
        focusItem: view

        onOpenChanged: if (open) Brightness.refresh()

        // Hardware outputs only (not the per-application streams).
        readonly property var sinks: Array.from(Pipewire.nodes.values)
            .filter(n => n.isSink && !n.isStream && n.audio !== null)

        function label(node) {
            return node.nickname !== "" ? node.nickname : (node.description !== "" ? node.description : node.name);
        }

        // Device nodes must be tracked for their audio properties to be valid.
        PwObjectTracker { objects: win.sinks }

        SoundView {
            id: view
            width: parent.width
            available: Audio.available
            volume: Audio.volume
            muted: Audio.muted
            volGlyph: (Audio.muted || Audio.volume === 0) ? Icons.volumeMuted : Icons.volume(Audio.volume)
            devices: win.sinks.map(n => ({
                key: n.name,
                name: win.label(n),
                glyph: /headphone|headset/i.test(n.name + n.description) ? Icons.headphones : Icons.speaker,
                isDefault: Audio.sink === n
            }))
            onVolumeSet: v => Audio.setVolume(v)
            onMuteToggled: Audio.toggleMute()
            brightnessAvailable: Brightness.available
            brightness: Brightness.level
            onBrightnessSet: v => Brightness.set(v)
            onDeviceChosen: key => {
                const node = win.sinks.find(n => n.name === key);
                if (node) Pipewire.preferredDefaultAudioSink = node;
            }
            onCloseRequested: win.closeRequested()
        }
    }
}
