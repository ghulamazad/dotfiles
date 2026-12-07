// Output volume, mute and the output devices.
//   Left / Right   volume -/+ 5 %      M   mute
//   Up / Down      pick a device       Enter   make it the default output
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property bool available: true
    property real volume: 0.5
    property bool muted: false
    property string volGlyph: Icons.volumeMedium
    property var devices: []            // [{ key, name, glyph, isDefault }]
    property bool brightnessAvailable: false
    property real brightness: 0.5

    signal volumeSet(real value)
    signal muteToggled()
    signal brightnessSet(real value)
    signal deviceChosen(string key)

    count: devices.length
    implicitHeight: col.implicitHeight
    onActivated: index => deviceChosen(devices[index].key)
    onKeyPressed: event => {
        if (event.key === Qt.Key_Right) { volumeSet(Math.min(1, volume + 0.05)); event.accepted = true; }
        else if (event.key === Qt.Key_Left) { volumeSet(Math.max(0, volume - 0.05)); event.accepted = true; }
        else if (event.key === Qt.Key_M) { muteToggled(); event.accepted = true; }
        else if (event.key === Qt.Key_PageUp) { brightnessSet(Math.min(1, brightness + 0.05)); event.accepted = true; }
        else if (event.key === Qt.Key_PageDown) { brightnessSet(Math.max(0.01, brightness - 0.05)); event.accepted = true; }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        PanelHeader {
            title: "Sound & display"
            Switch { visible: root.available; checked: !root.muted; onToggled: root.muteToggled() }
        }

        Txt {
            visible: !root.available
            text: "No audio output."
            role: "dim"
        }

        Row {
            visible: root.available
            width: parent.width
            spacing: Theme.sp3

            Icon {
                id: vi
                width: Theme.s(24)
                height: Theme.s(22)
                text: root.volGlyph
                color: root.muted ? Theme.danger : Theme.text
            }
            Slider {
                width: parent.width - vi.width - pct.width - Theme.sp3 * 2
                value: root.volume
                muted: root.muted
                onMoved: v => root.volumeSet(v)
            }
            Txt {
                id: pct
                width: Theme.s(38)
                height: Theme.s(22)
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.volume * 100) + "%"
                role: "dim"
            }
        }

        Row {
            visible: root.brightnessAvailable
            width: parent.width
            spacing: Theme.sp3

            Icon {
                id: bi
                width: Theme.s(24)
                height: Theme.s(22)
                text: Icons.sun
            }
            Slider {
                width: parent.width - bi.width - bpct.width - Theme.sp3 * 2
                value: root.brightness
                onMoved: v => root.brightnessSet(v)
            }
            Txt {
                id: bpct
                width: Theme.s(38)
                height: Theme.s(22)
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.brightness * 100) + "%"
                role: "dim"
            }
        }

        Column {
            width: parent.width
            visible: root.available || root.devices.length > 0

            Section { text: "Output"; width: parent.width }

            Repeater {
                model: root.devices
                delegate: ListItem {
                    required property var modelData
                    required property int index
                    width: parent.width
                    glyph: modelData.glyph
                    title: modelData.name
                    subtitle: modelData.isDefault ? "Default output" : ""
                    active: modelData.isDefault
                    current: root.activeFocus && root.currentIndex === index
                    onClicked: { root.currentIndex = index; root.deviceChosen(modelData.key); }
                }
            }

            Txt {
                width: parent.width
                visible: root.devices.length === 0
                text: "No output devices found."
                role: "dim"
                topPadding: Theme.sp2
            }
        }

        KeyHints { hints: [["←→", "volume"], ["PgUp/Dn", "brightness"], ["M", "mute"], ["↑↓", "device"], ["Enter", "use"]] }
    }
}
