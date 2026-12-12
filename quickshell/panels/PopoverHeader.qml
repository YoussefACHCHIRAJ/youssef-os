import QtQuick
import qs.theme
import qs.components

// "Title ........ hint" row at the top of a popover.
Item {
    property string title
    property string hint
    implicitHeight: 28
    Txt { anchors { left: parent.left; leftMargin: 2; verticalCenter: parent.verticalCenter; verticalCenterOffset: -2 }
          text: parent.title; size: 13; weight: Font.DemiBold }
    Txt { anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter; verticalCenterOffset: -2 }
          text: parent.hint; mono: true; size: 11; color: Theme.textMuted }
}
