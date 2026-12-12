pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU / memory / disk / temperature. `active` is bound to the control
// center being open; when false the sampler process is not running.
Singleton {
    id: root
    property bool active: false
    property real cpu: 0
    property var cpuHistory: []          // last 60 s at 2 s = 30 samples
    property real memUsed: 0
    property real memTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    property var temp: null
    property real tempMax: 100

    Process {
        running: root.active
        command: [Quickshell.shellDir + "/scripts/sysstats", "--watch", "2"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const j = JSON.parse(line)
                    root.cpu = j.cpu
                    root.cpuHistory = [...root.cpuHistory, j.cpu].slice(-30)
                    root.memUsed = j.memUsed; root.memTotal = j.memTotal
                    root.diskUsed = j.diskUsed; root.diskTotal = j.diskTotal
                    root.temp = j.temp; root.tempMax = j.tempMax
                } catch (e) {}
            }
        }
    }
}
