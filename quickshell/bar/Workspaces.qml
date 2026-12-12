import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.components

// Workspaces 1-5 always shown, plus any higher normal workspace in use.
// Active: accent fill + number + focused app class. Occupied: muted dot.
// Urgent: warning dot. Scroll to move between workspaces.
Rectangle {
    id: root
    property var monitor

    readonly property var ids: {
        const s = new Set([1, 2, 3, 4, 5])
        for (const ws of Hyprland.workspaces.values)
            if (ws.id > 0) s.add(ws.id)
        return [...s].sort((a, b) => a - b)
    }

    function wsById(id) { return Hyprland.workspaces.values.find(w => w.id === id) ?? null }
    function go(target) {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = ${typeof target === "string" ? `"${target}"` : target} })`
            : `workspace ${target}`)
    }
    function appName(tl) {
        if (!tl) return ""
        let n = (tl.wayland?.appId || tl.lastIpcObject?.class || "").toLowerCase()
        n = n.split(".").pop().replace(/-(browser|desktop|bin)$/, "")
        return n.length > 12 ? n.slice(0, 11) + "…" : n
    }

    implicitWidth: row.implicitWidth + 8
    implicitHeight: 22 + 8
    radius: Theme.radiusPill
    color: Theme.surface
    border.color: Theme.surfaceBorder
    border.width: 1

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => root.go(e.angleDelta.y > 0 ? "e-1" : "e+1")
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: root.ids
            delegate: Clickable {
                id: btn
                required property int modelData
                readonly property var ws: root.wsById(modelData)
                readonly property bool active: root.monitor?.activeWorkspace?.id === modelData
                readonly property bool occupied: (ws?.toplevels?.values?.length ?? 0) > 0
                readonly property var focusedTl: {
                    if (!ws) return null
                    const a = Hyprland.activeToplevel
                    return a && a.workspace === ws ? a : ws.toplevels.values[0] ?? null
                }
                readonly property string app: active ? root.appName(focusedTl) : ""

                implicitHeight: 22
                implicitWidth: active ? content.implicitWidth + 16 : Math.max(22, content.implicitWidth + 8)
                radius: Theme.radiusWorkspace
                base: active ? Theme.accent : Theme.transparent
                under: Theme.surface
                onClicked: root.go(modelData)

                Behavior on implicitWidth { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                Row {
                    id: content
                    anchors.centerIn: parent
                    spacing: 6
                    Txt {
                        text: btn.modelData
                        mono: true; size: 11.5
                        weight: btn.active ? Font.DemiBold : Font.Normal
                        color: btn.active ? Theme.accentText : Theme.textMuted
                    }
                    Txt {
                        visible: btn.app !== ""
                        text: btn.app
                        size: 11.5; weight: Font.Medium
                        color: Theme.accentText
                    }
                }

                Rectangle {
                    visible: !btn.active && (btn.occupied || btn.ws?.urgent === true)
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 2 }
                    width: 4; height: 4; radius: 2
                    color: btn.ws?.urgent ? Theme.warning : Theme.textMuted
                }
            }
        }
    }
}
