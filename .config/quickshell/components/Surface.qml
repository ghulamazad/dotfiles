// The solid card every popup is made of: opaque fill, no border.
//   tone: "panel" (default, popups) | "raised" (a card inside a popup) | "flat"
import QtQuick
import qs.themes

Rectangle {
    property string tone: "panel"

    radius: Theme.rXl
    color: tone === "raised" ? Theme.raised : tone === "flat" ? "transparent" : Theme.panel
}
