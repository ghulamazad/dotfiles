// Application launcher: a search field and a scrolling result list.
//   type          filter          Up / Down, Ctrl+N / Ctrl+P / Ctrl+J / Ctrl+K   move
//   Enter         launch          Escape                                          close
pragma ComponentBehavior: Bound
import QtQuick
import qs.components
import qs.themes

NavScope {
    id: root

    property var results: []             // [{ name, comment, iconSource }]
    property alias query: field.text
    readonly property int visibleRows: 8

    signal queryEdited(string text)

    count: results.length
    implicitHeight: col.implicitHeight
    onResultsChanged: currentIndex = 0

    function focusInput() { field.focusInput(); }
    function reset() { field.text = ""; currentIndex = 0; list.positionViewAtBeginning(); }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        TextField {
            id: field
            width: parent.width
            glyph: Icons.search
            placeholder: "Search applications"
            onTextChanged: root.queryEdited(text)
            onAccepted: root.activated(root.currentIndex)
            onEscaped: root.closeRequested()
            onNavigate: dir => root.move(dir)
        }

        ListView {
            id: list
            width: parent.width
            height: Math.min(root.results.length, root.visibleRows) * Theme.rowHeight
            visible: root.results.length > 0
            clip: true
            model: root.results
            currentIndex: root.currentIndex
            boundsBehavior: Flickable.StopAtBounds
            highlightFollowsCurrentItem: false
            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

            delegate: ListItem {
                required property var modelData
                required property int index
                width: list.width
                height: Theme.rowHeight
                iconSource: modelData.iconSource
                title: modelData.name
                trailing: modelData.comment
                current: index === root.currentIndex
                onClicked: root.activated(index)
            }
        }

        Txt {
            visible: root.results.length === 0
            width: parent.width
            height: Theme.rowHeight
            horizontalAlignment: Text.AlignHCenter
            text: "No matching applications"
            role: "mute"
        }
    }
}
