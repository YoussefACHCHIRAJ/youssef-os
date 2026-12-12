import QtQuick
import qs.theme
import qs.components
import qs.services

Clickable {
    id: clock
    property var barWindow
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 28
    onClicked: Panels.toggle("calendar", clock, barWindow.screen)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Txt { text: Time.day; color: Theme.textMuted; weight: Font.Medium }
        Txt { text: Time.time; mono: true; weight: Font.DemiBold }
    }
}
