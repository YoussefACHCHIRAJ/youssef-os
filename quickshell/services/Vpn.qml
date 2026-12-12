pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// NetworkManager VPN / WireGuard connections. Event-driven while the
// control center is open (`nmcli monitor`), queried once on open.
Singleton {
    id: root
    property bool active: false
    property var connections: []                  // [{name, type, on}]
    readonly property var primary: connections.find(c => c.on) ?? connections[0] ?? null
    readonly property bool on: connections.some(c => c.on)
    readonly property bool configured: connections.length > 0

    function toggle() {
        if (!primary) { Quickshell.execDetached(["nm-connection-editor"]); return }
        Quickshell.execDetached(["nmcli", "connection", primary.on ? "down" : "up", primary.name])
    }
    function refresh() { if (!query.running) query.running = true }

    onActiveChanged: if (active) refresh()

    Process {
        id: query
        command: ["nmcli", "-t", "-f", "NAME,TYPE,ACTIVE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.connections = text.trim().split("\n")
                    .map(l => l.split(/(?<!\\):/))
                    .filter(f => f[1] === "vpn" || f[1] === "wireguard")
                    .map(f => ({ name: f[0].replace(/\\:/g, ":"), type: f[1], on: f[2] === "yes" }))
            }
        }
    }
    Process {
        running: root.active
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: debounce.restart() }
    }
    Timer { id: debounce; interval: 300; onTriggered: root.refresh() }
}
