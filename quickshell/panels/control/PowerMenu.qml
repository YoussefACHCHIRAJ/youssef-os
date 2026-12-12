import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Lock / suspend / log out / reboot / shut down. Reboot and shut down ask
// for a second click within 3 s.
Rectangle {
    id: menu
    signal done()
    property string armed: ""

    width: 180
    height: col.implicitHeight + 12
    radius: Theme.radiusCard
    color: Theme.panelBg
    border.color: Theme.panelBorder
    border.width: 1

    MouseArea { anchors.fill: parent }   // keep clicks inside

    readonly property var items: [
        { id: "lock",     label: "Lock",      icon: "lock",    confirm: false, cmd: ["sh", "-c", "pidof hyprlock >/dev/null || exec hyprlock"] },
        { id: "suspend",  label: "Suspend",   icon: "moon",    confirm: false, cmd: ["systemctl", "suspend"] },
        { id: "logout",   label: "Log out",   icon: "log-out", confirm: false,
          cmd: ["sh", "-c", "command -v hyprshutdown >/dev/null && exec hyprshutdown || exec hyprctl dispatch 'hl.dsp.exit()'"] },
        { id: "reboot",   label: "Reboot",    icon: "rotate",  confirm: true,  cmd: ["systemctl", "reboot"] },
        { id: "shutdown", label: "Shut down", icon: "power",   confirm: true,  cmd: ["systemctl", "poweroff"] }
    ]

    Column {
        id: col
        anchors { fill: parent; margins: 6 }
        spacing: 2
        Repeater {
            model: menu.items
            Clickable {
                id: item
                required property var modelData
                readonly property bool armed: menu.armed === modelData.id
                width: col.width; height: 30
                radius: Theme.radiusSmall
                base: armed ? Theme.tint(Theme.danger, 0.16) : Theme.transparent
                under: Theme.panelBg
                onClicked: {
                    if (modelData.confirm && !armed) { menu.armed = modelData.id; disarm.restart(); return }
                    menu.done()
                    Panels.close()
                    Quickshell.execDetached(modelData.cmd)
                }
                Row {
                    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    spacing: 8
                    Icon { anchors.verticalCenter: parent.verticalCenter; name: item.modelData.icon; size: 14
                           color: item.modelData.confirm ? Theme.danger : Theme.text }
                    Txt { size: 12.5; color: item.armed ? Theme.danger : Theme.text
                          text: item.armed ? `${item.modelData.label}? Click again` : item.modelData.label }
                }
            }
        }
    }
    Timer { id: disarm; interval: 3000; onTriggered: menu.armed = "" }
}
