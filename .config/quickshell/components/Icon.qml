// One Nerd Font glyph, centred by its drawn shape (not its font box), so every
// icon sits on the same centre line whatever font supplies it.
// Use the strings from themes/Icons.qml.
import QtQuick
import qs.config
import qs.themes

Item {
    id: root

    property string text: ""
    property int size: Theme.fsIcon
    property color color: Theme.text

    implicitWidth: Math.round(size * 1.25)
    implicitHeight: Math.round(size * 1.25)

    TextMetrics {
        id: metrics
        text: root.text
        font.family: Config.iconFont
        font.pixelSize: root.size
    }

    Text {
        id: glyph
        text: root.text
        color: root.color
        font.family: Config.iconFont
        font.pixelSize: root.size
        renderType: Text.NativeRendering
        // tightBoundingRect is measured from the baseline, which sits `baselineOffset` below
        // the top of the Text. Move the glyph so its ink is centred in this item.
        x: Math.round((root.width - metrics.tightBoundingRect.width) / 2 - metrics.tightBoundingRect.x)
        y: Math.round((root.height - metrics.tightBoundingRect.height) / 2 - metrics.tightBoundingRect.y - glyph.baselineOffset)
        Behavior on color { ColorAnimation { duration: Theme.tFast } }
    }
}
