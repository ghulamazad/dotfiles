// Small upper-case label above a group of rows.
import QtQuick
import qs.themes

Txt {
    role: "caption"
    font.capitalization: Font.AllUppercase
    height: Theme.s(22)
    verticalAlignment: Text.AlignBottom
    bottomPadding: Theme.sp1
}
