pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Night light with hyprsunset. On between `from` and `until` automatically
// (checked on the minute tick), and toggled by hand from the control center.
// A manual choice holds until the next schedule boundary.
Singleton {
    id: root
    property string from: "21:00"
    property string until: "07:00"
    property int temperature: 4000
    property bool on: false

    function minutes(hhmm) { const p = hhmm.split(":"); return +p[0] * 60 + +p[1] }
    function inWindow() {
        const n = Time.now.getHours() * 60 + Time.now.getMinutes()
        const a = minutes(from), b = minutes(until)
        return a <= b ? n >= a && n < b : n >= a || n < b
    }
    function apply(v) {
        if (v === on) return
        on = v
        if (v) Quickshell.execDetached(["sh", "-c", `pgrep -x hyprsunset >/dev/null || exec hyprsunset -t ${temperature}`])
        else Quickshell.execDetached(["pkill", "-x", "hyprsunset"])
    }
    function toggle() { apply(!on) }

    property bool lastWindow: false
    Connections {
        target: Time
        function onNowChanged() {
            const w = root.inWindow()
            if (w !== root.lastWindow) { root.lastWindow = w; root.apply(w) }   // only at boundaries
        }
    }

    // pick up a hyprsunset that is already running, then apply the schedule
    Process {
        running: true
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: code => {
            root.on = code === 0
            root.lastWindow = root.inWindow()
            if (root.lastWindow) root.apply(true)
        }
    }
}
