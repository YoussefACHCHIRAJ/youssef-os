pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen backlight via brightnessctl (first backlight device it finds).
// Read when the control center opens and every 2 s while it is open
// (sysfs has no change events); writes are debounced while dragging.
Singleton {
    id: root
    property bool active: false
    property bool available: false
    property real value: 0               // 0..1
    property real pending: -1

    function set(v) {
        value = Math.max(0.01, Math.min(1, v))
        pending = value
        writeTimer.restart()
    }

    onActiveChanged: if (active) read.running = true

    Process {
        id: read
        command: ["brightnessctl", "-m", "-c", "backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",")
                if (f.length >= 5 && root.pending < 0) {
                    root.available = true
                    root.value = parseInt(f[2]) / parseInt(f[4])
                } else if (f.length < 5) root.available = false
            }
        }
    }
    Timer { interval: 2000; repeat: true; running: root.active; onTriggered: if (!read.running) read.running = true }

    Timer {
        id: writeTimer
        interval: 60
        onTriggered: {
            Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(root.pending * 100) + "%"])
            root.pending = -1
        }
    }
}
