pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen recording state (scripts/record writes the state file).
Singleton {
    id: root
    property bool recording: false
    property int started: 0
    property int elapsed: 0
    readonly property string label: {
        const m = Math.floor(elapsed / 60), s = elapsed % 60
        return `${m}:${String(s).padStart(2, "0")}`
    }
    function toggle() { Quickshell.execDetached([Quickshell.shellDir + "/scripts/record"]) }
    function stop()   { Quickshell.execDetached([Quickshell.shellDir + "/scripts/record", "stop"]) }

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/recording.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const j = JSON.parse(text())
                root.recording = j.recording === true
                root.started = j.started ?? 0
                root.tick()
            } catch (e) { root.recording = false }
        }
        onLoadFailed: root.recording = false
    }
    function tick() { elapsed = recording ? Math.floor(Date.now() / 1000) - started : 0 }
    Timer { interval: 1000; repeat: true; running: root.recording; onTriggered: root.tick() }
}
