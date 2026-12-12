import QtQuick
import qs.theme
import qs.components

// Quick toggle tile: icon + title, subtitle. Left click toggles,
// right click runs `secondary` (e.g. open the full picker).
Clickable {
    id: tile
    property string icon
    property string title
    property string subtitle
    property bool active: false
    signal toggled()
    signal secondary()

    implicitHeight: 54
    radius: Theme.radiusCard
    base: active ? Theme.accent : Theme.surface
    border.width: active ? 0 : 1
    border.color: Theme.surfaceBorder
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: m => m.button === Qt.RightButton ? secondary() : toggled()

    Column {
        anchors { left: parent.left; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        spacing: 2
        Row {
            spacing: 6
            Icon { anchors.verticalCenter: parent.verticalCenter; name: tile.icon; size: 14; strokeWidth: 2.2
                   color: tile.active ? Theme.accentText : Theme.text }
            Txt { size: 12.5; weight: Font.DemiBold; color: tile.active ? Theme.accentText : Theme.text; text: tile.title }
        }
        Txt {
            width: parent.width; elide: Text.ElideRight
            size: 11
            color: tile.active ? Theme.accentText : Theme.textMuted
            opacity: tile.active ? 0.8 : 1
            text: tile.subtitle
        }
    }
}
