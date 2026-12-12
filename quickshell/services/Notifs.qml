pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Notification daemon (org.freedesktop.Notifications), replacing SwayNC.
// Keeps history until dismissed, shows toasts unless DND is on
// (critical notifications always show), survives config reloads.
Singleton {
    id: root
    readonly property var list: server.trackedNotifications.values.slice().reverse()   // newest first
    readonly property int count: list.length
    property alias dnd: persist.dnd
    property var popups: []                  // notifications currently shown as toasts
    property var received: ({})              // id -> ms timestamp

    // toast timeouts (seconds), same as the old SwayNC config
    readonly property var timeouts: ({ low: 2, normal: 4, critical: 6 })

    function toggleDnd() { dnd = !dnd }
    function clearAll() { for (const n of server.trackedNotifications.values.slice()) n.dismiss() }
    function dismiss(n) { n.dismiss() }
    function invoke(n, action) {
        action.invoke()
        if (!n.resident) n.dismiss()
    }
    function defaultAction(n) { return n.actions.find(a => a.identifier === "default") ?? null }
    function age(n) { return received[n.id] ?? Date.now() }
    function removePopup(n) { popups = popups.filter(p => p !== n) }

    PersistentProperties {
        id: persist
        reloadableId: "notifs"
        property bool dnd: false
    }

    NotificationServer {
        id: server
        keepOnReload: true
        persistenceSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true
            root.received = Object.assign({}, root.received, { [n.id]: Date.now() })
            const critical = n.urgency === NotificationUrgency.Critical
            if (root.dnd && !critical) return
            root.popups = [n, ...root.popups.filter(p => p.id !== n.id)].slice(0, 4)
            n.closed.connect(() => root.removePopup(n))
        }
    }
}
