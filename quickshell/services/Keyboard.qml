pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Active keyboard layout, from Hyprland's configured list (input:kb_layout).
// Updated on Hyprland's `activelayout` event and on config reload.
Singleton {
    id: root
    property var layouts: []
    property int index: 0
    readonly property string code: {
        const l = layouts[index] ?? ""
        return (l === "ara" ? "ar" : l).slice(0, 2).toUpperCase()
    }

    function next() { Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"]) }
    function refresh() { query.running = true }

    Process {
        id: query
        running: true
        command: ["sh", "-c", "hyprctl getoption input:kb_layout -j; echo; hyprctl devices -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split(/\n(?=\{)/)
                try {
                    root.layouts = JSON.parse(parts[0]).str.split(",").map(s => s.trim())
                    const kb = JSON.parse(parts[1]).keyboards
                    const main = kb.find(k => k.main) ?? kb[0]
                    root.index = main ? main.active_layout_index : 0
                } catch (e) { console.warn("keyboard:", e) }
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(ev) {
            if (ev.name === "activelayout" || ev.name === "configreloaded") root.refresh()
        }
    }
}
