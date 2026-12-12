pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Dev services from dev-services.json. Refreshed when the control center
// opens, after every action, on Docker container events, and every 5 s
// while open (systemd units have no cheap change feed here).
Singleton {
    id: root
    readonly property string script: Quickshell.shellDir + "/scripts/dev-services"
    property bool active: false
    property var services: []
    property var busy: ({})          // name -> true while start/stop runs

    function refresh() { if (!query.running) query.running = true }
    function act(verb, name) {
        busy = Object.assign({}, busy, { [name]: true })
        const p = actionC.createObject(root, { command: [script, verb, name], svc: name })
        p.running = true
    }

    onActiveChanged: if (active) refresh()
    Connections { target: Docker; function onContainersChanged() { if (root.active) root.refresh() } }
    Timer { interval: 5000; repeat: true; running: root.active; onTriggered: root.refresh() }

    Process {
        id: query
        command: [root.script, "status"]
        stdout: StdioCollector {
            onStreamFinished: { try { root.services = JSON.parse(text).services } catch (e) {} }
        }
    }

    Component {
        id: actionC
        Process {
            property string svc
            onExited: {
                const b = Object.assign({}, root.busy); delete b[svc]; root.busy = b
                root.refresh()
                destroy()
            }
        }
    }
}
