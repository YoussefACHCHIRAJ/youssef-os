pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Keep the machine awake: a systemd-inhibit holder (idle + sleep) that
// lives as long as the toggle is on. hypridle honours it too.
Singleton {
    id: root
    property bool on: false
    function toggle() { on = !on }

    Process {
        running: root.on
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=Caffeine",
                  "--why=Caffeine toggle in the control center", "--mode=block",
                  "sleep", "infinity"]
    }
}
