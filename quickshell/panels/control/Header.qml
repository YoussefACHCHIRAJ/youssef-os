import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Avatar, user@host, uptime · kernel, Lock and Power buttons.
Item {
    id: root
    signal powerClicked(Item button)
    implicitHeight: 36

    Rectangle {
        id: avatar
        width: 36; height: 36; radius: 10
        color: Theme.avatarBg
        Txt { anchors.centerIn: parent; text: System.initials; size: 13; weight: Font.DemiBold; color: Theme.accent }
    }

    Column {
        anchors { left: avatar.right; leftMargin: 10; right: buttons.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 1
        Txt { width: parent.width; elide: Text.ElideRight; size: 13; weight: Font.DemiBold
              text: `${System.user}@${System.host}` }
        Txt { width: parent.width; elide: Text.ElideRight; mono: true; size: 11; color: Theme.textMuted
              text: `up ${System.uptime} · ${System.kernel}` }
    }

    Row {
        id: buttons
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        spacing: 10

        Clickable {
            width: 32; height: 32; radius: Theme.radiusPill
            base: Theme.surface
            border.width: 1; border.color: Theme.surfaceBorder
            onClicked: { Panels.close(); Quickshell.execDetached(["sh", "-c", "pidof hyprlock >/dev/null || exec hyprlock"]) }
            Icon { anchors.centerIn: parent; name: "lock" }
        }
        Clickable {
            id: power
            width: 32; height: 32; radius: Theme.radiusPill
            base: Theme.powerBg
            border.width: 1; border.color: Theme.powerBorder
            onClicked: root.powerClicked(power)
            Icon { anchors.centerIn: parent; name: "power"; strokeWidth: 2.2; color: Theme.danger }
        }
    }
}
