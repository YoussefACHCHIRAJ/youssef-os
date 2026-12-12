pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Docker containers. Event-driven: `docker events` triggers a refresh;
// if the daemon is down we retry every 5 s. `detailed` (set while the
// popover is open) also fetches CPU/MEM stats, polled every 5 s.
Singleton {
    id: root
    readonly property string script: Quickshell.shellDir + "/scripts/docker-status"
    property bool available: false
    property int running: 0
    property int stopped: 0
    property var containers: []
    property bool detailed: false

    function refresh() { if (!fetch.running) fetch.running = true; else pending = true }
    property bool pending: false

    onDetailedChanged: if (detailed) Qt.callLater(refresh)   // after `command` re-binds

    Process {
        id: fetch
        command: root.detailed ? [root.script, "--stats"] : [root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const j = JSON.parse(text)
                    root.available = j.available
                    root.running = j.running ?? 0
                    root.stopped = j.stopped ?? 0
                    root.containers = j.containers ?? []
                } catch (e) { root.available = false }
            }
        }
        onExited: {
            if (root.pending) { root.pending = false; running = true }
            if (root.available && !events.running) events.running = true
        }
    }

    // Change feed: one long-running process, no polling while idle.
    Process {
        id: events
        command: ["docker", "events", "--filter", "type=container",
                  "--filter", "event=start", "--filter", "event=stop", "--filter", "event=die",
                  "--filter", "event=destroy", "--filter", "event=create", "--filter", "event=pause",
                  "--filter", "event=unpause", "--format", "{{.Action}}"]
        stdout: SplitParser { onRead: debounce.restart() }
        onExited: { root.available = false; root.refresh() }
    }
    Timer { id: debounce; interval: 400; onTriggered: root.refresh() }

    // Daemon down -> retry every 5 s. Popover open -> refresh stats every 5 s.
    Timer {
        interval: 5000; repeat: true
        running: !root.available || root.detailed
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
}
