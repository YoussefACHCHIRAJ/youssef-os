import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

// Incoming notifications, top-right of the focused monitor. Each one
// stays for its timeout (paused while hovered) and remains in the
// control center history afterwards. Hidden while the control center is open.
PanelWindow {
    id: win
    screen: Panels.focusedScreen()
    visible: Notifs.popups.length > 0 && Panels.current !== "control"
    anchors { top: true; right: true }
    margins { top: Theme.panelTop - Theme.barHeight; right: Theme.panelRight - pad }
    readonly property int pad: 24          // room for the drop shadow
    implicitWidth: 380 + pad * 2
    implicitHeight: col.implicitHeight + pad * 2
    exclusiveZone: 0
    color: Theme.transparent
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-toast"
    mask: Region { item: col }

    Column {
        id: col
        x: win.pad; y: 0
        width: 380
        spacing: 8
        Repeater {
            model: Notifs.popups
            NotificationCard {
                id: toast
                required property var modelData
                notif: modelData
                width: col.width
                floating: true
                Timer {
                    interval: {
                        const t = toast.notif?.expireTimeout ?? 0
                        if (t > 0) return t * 1000
                        const u = toast.notif?.urgency ?? 1
                        return 1000 * (u === 0 ? Notifs.timeouts.low : u === 2 ? Notifs.timeouts.critical : Notifs.timeouts.normal)
                    }
                    running: !toast.hovered
                    onTriggered: Notifs.removePopup(toast.notif)
                }
            }
        }
    }
}
