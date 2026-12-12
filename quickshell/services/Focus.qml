pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Pomodoro state from scripts/focus-timer. The state file is watched;
// while running, a 1 s timer counts down locally (no process spawned).
Singleton {
    id: root
    readonly property string script: Quickshell.shellDir + "/scripts/focus-timer"
    property string state: "idle"      // idle | running | paused
    property int ends: 0
    property int remaining: 1500
    property int left: remaining
    readonly property bool active: state !== "idle"
    readonly property string label: {
        const m = Math.floor(left / 60), s = left % 60
        return `${String(m).padStart(2, "0")}:${String(s).padStart(2, "0")}`
    }

    function toggle() { Quickshell.execDetached([script, "toggle"]) }
    function reset()  { Quickshell.execDetached([script, "reset"]) }

    function tick() {
        if (state === "running") {
            left = Math.max(0, ends - Math.floor(Date.now() / 1000))
            if (left === 0) Quickshell.execDetached([script, "finish"])
        } else {
            left = remaining
        }
    }

    // make sure the state file exists before watching it
    Process { running: true; command: [root.script, "status"]; onExited: file.reload() }

    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/focus-timer.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const j = JSON.parse(text())
                root.state = j.state; root.ends = j.ends; root.remaining = j.remaining
                root.tick()
            } catch (e) {}
        }
    }

    Timer { interval: 1000; repeat: true; running: root.state === "running"; onTriggered: root.tick() }
}
