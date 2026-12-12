pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// user@host, kernel, uptime and avatar initials. Nothing hard-coded:
// initials come from the passwd full name, then git user.name, then $USER.
Singleton {
    id: root
    readonly property string user: Quickshell.env("USER") ?? ""
    readonly property string host: hostFile.text().trim()
    readonly property string kernel: kernelFile.text().trim()
    property string fullName: ""
    readonly property string initials: {
        const words = (fullName || user).split(/[\s._-]+/).filter(w => w.length)
        if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase()
        return (words[0] ?? "?").slice(0, 2).toUpperCase()
    }
    property real uptimeSec: 0
    readonly property string uptime: {
        const m = Math.floor(uptimeSec / 60), d = Math.floor(m / 1440), h = Math.floor(m % 1440 / 60)
        return d > 0 ? `${d}d ${h}h` : `${h}h ${m % 60}m`
    }

    // re-read uptime once a minute (Time ticks per minute; no process)
    function refreshUptime() { upFile.reload() }
    Connections { target: Time; function onNowChanged() { root.refreshUptime() } }

    FileView { id: hostFile; path: "/proc/sys/kernel/hostname"; blockLoading: true }
    FileView { id: kernelFile; path: "/proc/sys/kernel/osrelease"; blockLoading: true }
    FileView {
        id: upFile
        path: "/proc/uptime"
        onLoaded: root.uptimeSec = parseFloat(text().split(" ")[0])
    }

    Process {
        running: true
        command: ["sh", "-c", 'getent passwd "$USER" | cut -d: -f5 | cut -d, -f1; git config --global user.name 2>/dev/null']
        stdout: StdioCollector {
            onStreamFinished: root.fullName = text.split("\n").map(s => s.trim()).find(s => s.length) ?? ""
        }
    }
}
