// Keyboard model shared by every list view.
//   Up / Down (or Ctrl+K / Ctrl+J, Shift+Tab / Tab)   move the selection
//   Home / End                                        first / last
//   Enter                                             activated(currentIndex)
//   Delete                                            secondary(currentIndex)
//   Escape                                            closeRequested()
// The owner sets `count`; `currentIndex` stays inside 0 .. count-1.
import QtQuick

FocusScope {
    id: root

    property int count: 0
    property int currentIndex: 0

    signal activated(int index)
    signal secondary(int index)
    signal closeRequested()
    // Keys this scope does not use (so a view can add its own, e.g. Left/Right).
    signal keyPressed(var event)

    function move(delta) {
        if (count <= 0) { currentIndex = 0; return; }
        currentIndex = (currentIndex + delta + count) % count;
    }
    function clamp() { currentIndex = count <= 0 ? 0 : Math.max(0, Math.min(count - 1, currentIndex)); }
    onCountChanged: clamp()

    Keys.onPressed: event => {
        const ctrl = event.modifiers & Qt.ControlModifier;
        if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || (ctrl && event.key === Qt.Key_J)) { move(1); event.accepted = true; }
        else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (ctrl && event.key === Qt.Key_K)) { move(-1); event.accepted = true; }
        else if (event.key === Qt.Key_Home) { currentIndex = 0; event.accepted = true; }
        else if (event.key === Qt.Key_End) { currentIndex = Math.max(0, count - 1); event.accepted = true; }
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { if (count > 0) activated(currentIndex); event.accepted = true; }
        else if (event.key === Qt.Key_Delete) { if (count > 0) secondary(currentIndex); event.accepted = true; }
        else if (event.key === Qt.Key_Escape) { closeRequested(); event.accepted = true; }
        else keyPressed(event);
    }
}
