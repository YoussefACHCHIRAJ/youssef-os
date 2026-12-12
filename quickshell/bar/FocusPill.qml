import QtQuick
import qs.theme
import qs.components
import qs.services

// Left-click: start/pause the 25-min Pomodoro. Right-click: reset.
// Idle shows just "focus" (dimmed) so it stays clickable.
Clickable {
    id: pill
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 22
    radius: Theme.radiusTimer
    base: Theme.tint(Theme.warning, Focus.active ? 0.12 : 0.07)
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: m => m.button === Qt.RightButton ? Focus.reset() : Focus.toggle()

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5
        opacity: Focus.active ? 1 : 0.75
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "timer"; size: 12; strokeWidth: 2.2; color: Theme.warning
        }
        Txt {
            mono: true; size: 11.5; color: Theme.warning
            text: Focus.active ? "focus " + Focus.label + (Focus.state === "paused" ? " ‖" : "") : "focus"
        }
    }
}
