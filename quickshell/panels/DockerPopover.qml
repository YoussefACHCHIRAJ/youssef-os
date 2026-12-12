import QtQuick
import qs.theme
import qs.components
import qs.services

// Containers: running rows on a surface with CPU · MEM, stopped rows plain
// and muted with their exit code. Stats are fetched only while open.
Card {
    id: root
    property real maxHeight: 600
    width: Theme.popoverWidth
    height: Math.min(maxHeight, header.implicitHeight + 6 + list.contentHeight + padding * 2)

    Component.onCompleted: Docker.detailed = true
    Component.onDestruction: Docker.detailed = false

    function memShort(m) {
        if (!m) return ""
        const r = /([\d.]+)\s*([KMGT]?)i?B/.exec(m)
        if (!r) return m
        const n = parseFloat(r[1])
        return (n >= 10 || r[2] === "M" || r[2] === "K" ? Math.round(n) : n.toFixed(1)) + (r[2] || "B")
    }
    function cpuShort(c) { return c ? parseFloat(c).toFixed(1) + "%" : "…" }
    function stoppedLabel(c) {
        if (c.state === "exited") return `exited (${c.exitCode ?? "?"})`
        return c.state
    }

    PopoverHeader {
        id: header
        width: parent.width
        title: "Docker"
        hint: `${Docker.running} running · ${Docker.stopped} stopped`
    }

    ListView {
        id: list
        anchors { top: header.bottom; topMargin: 6; left: parent.left; right: parent.right; bottom: parent.bottom }
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Docker.containers

        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property bool running: modelData.state === "running"
            width: ListView.view.width
            height: 32
            radius: Theme.radiusRow
            color: running ? Theme.surface : Theme.transparent

            Rectangle {
                id: dot
                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                width: 7; height: 7; radius: 4
                color: row.running ? Theme.success : Theme.transparent
                border.width: row.running ? 0 : 1.5
                border.color: Theme.dotHollow
            }
            Txt {
                id: stat
                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                mono: true; size: 12; color: Theme.textMuted
                text: row.running
                    ? `${root.cpuShort(row.modelData.cpu)} · ${root.memShort(row.modelData.mem) || "…"}`
                    : root.stoppedLabel(row.modelData)
            }
            Txt {
                anchors { left: dot.right; leftMargin: 10; right: stat.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                mono: true; size: 12
                color: row.running ? Theme.text : Theme.textMuted
                elide: Text.ElideRight
                text: row.modelData.name
            }
        }
    }
}
