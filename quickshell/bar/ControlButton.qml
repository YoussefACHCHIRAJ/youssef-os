import QtQuick
import qs.theme
import qs.components
import qs.services

// Opens the control center. Count shows only when > 0; bell-off when DND.
Clickable {
    id: btn
    property var barWindow
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 28
    radius: Theme.radiusButton
    base: Theme.accent
    onClicked: Panels.toggle("control", btn, barWindow.screen)
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Notifs.dnd ? "bell-off" : "sliders"
            strokeWidth: 2.2
            color: Theme.accentText
        }
        Txt {
            visible: Notifs.count > 0
            mono: true; size: 11.5; weight: Font.DemiBold
            color: Theme.accentText
            text: Notifs.count
        }
    }
}
