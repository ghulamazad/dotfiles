// Display panel: brightness, and per monitor the resolution, refresh rate and
// scale. Same look as the other bar panels. Changes apply at once and are
// remembered (bin/display.sh writes ~/.config/hypr/monitor-local.lua).
// Shows the four largest resolutions and the four highest refresh rates.
// UNTESTED at runtime.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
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
        name: "display"

        readonly property var scales: [1, 1.25, 1.5, 2]

        // Unique resolutions of a monitor, largest first (at most four).
        function resolutions(mon) {
            const seen = {};
            const out = [];
            for (const m of mon.modes) {
                const key = m.w + "x" + m.h;
                if (!seen[key]) { seen[key] = true; out.push(m); }
            }
            return out.sort((a, b) => b.w * b.h - a.w * a.h).slice(0, 4);
        }

        // Refresh rates available at the monitor's current resolution, highest first.
        function rates(mon) {
            return mon.modes.filter(m => m.w === mon.width && m.h === mon.height)
                .sort((a, b) => b.r - a.r).slice(0, 4);
        }

        function sameRate(a, b) { return Math.abs(a - b) < 0.5; }
        function sameScale(a, b) { return Math.abs(a - b) < 0.01; }

        PanelHeader { title: "Display" }

        SectionLabel { text: "BRIGHTNESS" }
        Row {
            width: parent.width
            spacing: Config.px(10)
            visible: Display.brightnessAvailable

            Txt {
                id: briIcon
                width: Config.px(24)
                height: Config.px(22)
                horizontalAlignment: Text.AlignHCenter
                text: Icons.brightness
                font.pixelSize: Config.px(16)
            }
            Slider {
                width: parent.width - briIcon.width - briPct.width - Config.px(20)
                value: Display.brightness
                onMoved: v => Display.setBrightness(v)
            }
            Txt {
                id: briPct
                width: Config.px(40)
                height: Config.px(22)
                horizontalAlignment: Text.AlignRight
                text: Math.round(Display.brightness * 100) + "%"
            }
        }
        Txt {
            width: parent.width
            visible: !Display.brightnessAvailable
            wrapMode: Text.WordWrap
            text: "No backlight found. Install brightnessctl, or this screen has no software brightness."
            color: Theme.subtext
        }

        Repeater {
            model: Display.monitors

            delegate: Column {
                id: block
                required property var modelData
                width: parent.width
                spacing: Config.px(8)

                Divider {}
                SectionLabel { text: block.modelData.name.toUpperCase() + "  " + block.modelData.width + "x" + block.modelData.height + " @ " + Math.round(block.modelData.refresh) + " Hz" }

                Txt { text: "Resolution"; color: Theme.subtext; font.pixelSize: Config.fontSmall }
                Row {
                    width: parent.width
                    spacing: Config.px(6)
                    Repeater {
                        model: win.resolutions(block.modelData)
                        delegate: Choice {
                            required property var modelData
                            count: win.resolutions(block.modelData).length
                            label: modelData.h + "p"
                            active: modelData.w === block.modelData.width && modelData.h === block.modelData.height
                            onClicked: Display.apply(block.modelData, modelData.mode, block.modelData.scale)
                        }
                    }
                }

                Txt { text: "Refresh rate"; color: Theme.subtext; font.pixelSize: Config.fontSmall }
                Row {
                    width: parent.width
                    spacing: Config.px(6)
                    Repeater {
                        model: win.rates(block.modelData)
                        delegate: Choice {
                            required property var modelData
                            count: win.rates(block.modelData).length
                            label: Math.round(modelData.r) + " Hz"
                            active: win.sameRate(modelData.r, block.modelData.refresh)
                            onClicked: Display.apply(block.modelData, modelData.mode, block.modelData.scale)
                        }
                    }
                }

                Txt { text: "Scale"; color: Theme.subtext; font.pixelSize: Config.fontSmall }
                Row {
                    width: parent.width
                    spacing: Config.px(6)
                    Repeater {
                        model: win.scales
                        delegate: Choice {
                            required property var modelData
                            count: win.scales.length
                            label: modelData + "x"
                            active: win.sameScale(modelData, block.modelData.scale)
                            onClicked: Display.apply(block.modelData,
                                block.modelData.width + "x" + block.modelData.height + "@" + block.modelData.refresh.toFixed(2),
                                modelData)
                        }
                    }
                }
            }
        }

        Txt {
            width: parent.width
            visible: Display.error !== ""
            wrapMode: Text.WordWrap
            text: Display.error
            color: Theme.red
        }
        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            text: "Scale changes everything, including other apps. To make only the bar bigger, change fontSize in config/Config.qml."
            color: Theme.subtext
            font.pixelSize: Config.fontSmall
        }
    }
}
