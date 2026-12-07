// Today's time and date, and a month grid (weeks start on Monday).
//   Left / Right or PageUp / PageDown   previous / next month
//   T                                   back to the current month
import QtQuick
import qs.components
import qs.config
import qs.themes

NavScope {
    id: root

    property var today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()

    implicitHeight: col.implicitHeight

    function shift(delta) {
        const d = new Date(viewYear, viewMonth + delta, 1);
        viewYear = d.getFullYear();
        viewMonth = d.getMonth();
    }
    function reset() { viewYear = today.getFullYear(); viewMonth = today.getMonth(); }

    onKeyPressed: event => {
        if (event.key === Qt.Key_Right || event.key === Qt.Key_PageDown) { shift(1); event.accepted = true; }
        else if (event.key === Qt.Key_Left || event.key === Qt.Key_PageUp) { shift(-1); event.accepted = true; }
        else if (event.key === Qt.Key_T) { reset(); event.accepted = true; }
    }

    // 42 cells starting on the Monday on or before the 1st of the shown month.
    readonly property var cells: {
        const first = new Date(viewYear, viewMonth, 1);
        const offset = (first.getDay() + 6) % 7;
        const out = [];
        for (let i = 0; i < 42; i++) {
            const d = new Date(viewYear, viewMonth, 1 - offset + i);
            out.push({ day: d.getDate(), inMonth: d.getMonth() === viewMonth,
                       today: d.toDateString() === today.toDateString() });
        }
        return out;
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.sp2

        Column {
            spacing: 2
            Txt {
                text: Qt.formatDateTime(root.today, Config.clock24h ? "HH:mm" : "hh:mm AP")
                role: "display"
            }
            Txt {
                text: Qt.formatDateTime(root.today, "dddd, d MMMM yyyy")
                role: "dim"
            }
        }

        Divider { width: parent.width }

        Item {
            width: parent.width
            height: Theme.ctrlHeight

            GhostButton {
                anchors.left: parent.left
                onClicked: root.shift(-1)
                Icon { text: Icons.chevronLeft }
            }
            GhostButton {
                anchors.centerIn: parent
                onClicked: root.reset()
                Txt {
                    text: Qt.formatDate(new Date(root.viewYear, root.viewMonth, 1), "MMMM yyyy")
                    role: "title"
                }
            }
            GhostButton {
                anchors.right: parent.right
                onClicked: root.shift(1)
                Icon { text: Icons.chevronRight }
            }
        }

        Grid {
            width: parent.width
            columns: 7

            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                delegate: Txt {
                    required property string modelData
                    width: parent.width / 7
                    height: Theme.s(24)
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    role: "caption"
                    font.letterSpacing: 0
                }
            }

            Repeater {
                model: root.cells
                delegate: Item {
                    id: cell
                    required property var modelData
                    width: parent.width / 7
                    height: Theme.s(34)

                    Rectangle {
                        anchors.centerIn: parent
                        width: Theme.s(30)
                        height: width
                        radius: Theme.rMd
                        color: cell.modelData.today ? Theme.accent : "transparent"
                    }
                    Txt {
                        anchors.centerIn: parent
                        text: cell.modelData.day
                        role: "small"
                        font.weight: cell.modelData.today ? Font.DemiBold : Font.Normal
                        color: cell.modelData.today ? Theme.accentInk
                             : cell.modelData.inMonth ? Theme.text : Theme.textMute
                        opacity: cell.modelData.inMonth || cell.modelData.today ? 1 : 0.5
                    }
                }
            }
        }

        KeyHints { hints: [["←→", "month"], ["T", "today"], ["esc", "close"]] }
    }
}
