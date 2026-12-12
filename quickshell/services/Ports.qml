pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Listening dev ports. Sockets have no change feed, so scripts/ports
// rescans every 5 s inside one long-lived process and prints only when
// the list changes.
Singleton {
    id: root
    property var ports: []
    readonly property int count: ports.length
    readonly property var lowest: ports.length ? ports[0] : null

    // rescan now (e.g. right after killing a process)
    function refresh() { soon = true; watch.running = false }
    property bool soon: false

    Process {
        id: watch
        running: true
        command: [Quickshell.shellDir + "/scripts/ports", "--watch", "5"]
        stdout: SplitParser {
            onRead: line => { try { root.ports = JSON.parse(line).ports } catch (e) {} }
        }
        onExited: { restart.interval = root.soon ? 700 : 5000; root.soon = false; restart.start() }
    }
    Timer { id: restart; onTriggered: watch.running = true }
}
