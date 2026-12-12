import QtQuick
import qs.theme
import qs.components
import qs.services
import ".."

Column {
    id: sec
    spacing: 8

    Item {
        width: parent.width; height: 24
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Txt { text: "Notifications"; size: 13; weight: Font.DemiBold }
            Txt { anchors.baseline: parent.children[0].baseline; visible: Notifs.count > 0
                  mono: true; size: 11; color: Theme.textMuted; text: Notifs.count }
        }
        Clickable {
            visible: Notifs.count > 0
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: clear.implicitWidth + 12; height: 24; radius: 6
            under: Theme.panelBg
            onClicked: Notifs.clearAll()
            Txt { id: clear; anchors.centerIn: parent; size: 12; color: Theme.textMuted; text: "Clear all" }
        }
    }

    Txt {
        visible: Notifs.count === 0
        width: parent.width; height: 36
        horizontalAlignment: Text.AlignHCenter
        size: 12; color: Theme.textMuted
        text: Notifs.dnd ? "No notifications · Do not disturb is on" : "No notifications"
    }

    Repeater {
        model: Notifs.list
        NotificationCard {
            required property var modelData
            notif: modelData
            width: sec.width
        }
    }
}
