pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Which panel is open (docker | ports | calendar | control | ""), on which
// screen, and the bar item it hangs from. One at a time.
Singleton {
    id: root
    property string current: ""
    property var screen: null
    property real anchorX: 0        // center x of the bar item, screen coords

    function toggle(name, item, scr) {
        if (current === name && screen === scr) { close(); return }
        if (item) anchorX = item.mapToItem(null, item.width / 2, 0).x
        screen = scr
        current = name
    }
    function close() { current = "" }

    // Screen of the focused Hyprland monitor (for keybinds / IPC).
    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0]
    }

    // `qs ipc call panels toggle control` (bind it to a key in Hyprland)
    IpcHandler {
        target: "panels"
        function toggle(name: string): void {
            const scr = root.focusedScreen()
            if (root.current === name && root.screen === scr) { root.close(); return }
            root.screen = scr
            root.current = name
        }
        function close(): void { root.close() }
    }
    function isOpen(name) { return current === name }
}
