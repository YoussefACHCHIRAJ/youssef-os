import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Listening dev ports. Row click opens http://localhost:<port>.
// The ✕ asks for a second click within 3 s, then sends SIGTERM
// (for Docker-published ports it stops the container instead).
Card {
    id: root
    property real maxHeight: 600
    width: Theme.popoverWidth
    height: Math.min(maxHeight, header.implicitHeight + 6 + list.contentHeight + 8 + footer.implicitHeight + padding * 2)

    PopoverHeader { id: header; width: parent.width; title: "Listening ports"; hint: "ss -tlnp" }

    ListView {
        id: list
        anchors { top: header.bottom; topMargin: 6; left: parent.left; right: parent.right; bottom: footer.top; bottomMargin: 8 }
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Ports.ports

        delegate: Clickable {
            id: row
            required property var modelData
            readonly property string what: modelData.docker
                ? "docker · " + modelData.cmd
                : modelData.proc + (modelData.cmd ? " · " + modelData.cmd : "")
            property bool armed: false

            width: ListView.view.width
            height: 38
            radius: Theme.radiusRow
            base: Theme.surface
            onClicked: {
                Quickshell.execDetached(["xdg-open", `http://localhost:${modelData.port}`])
                Panels.close()
            }

            // grid: 64px | 1fr | 54px | 28px, gap 8, padding 0 8
            Txt { x: 8; width: 64; anchors.verticalCenter: parent.verticalCenter
                  mono: true; size: 12; color: Theme.success; text: ":" + row.modelData.port }
            Txt { x: 8 + 64 + 8; width: row.width - 16 - 64 - 54 - 28 - 24
                  anchors.verticalCenter: parent.verticalCenter
                  mono: true; size: 12; elide: Text.ElideRight; text: row.what }
            Txt { x: row.width - 8 - 28 - 8 - 54; width: 54; anchors.verticalCenter: parent.verticalCenter
                  mono: true; size: 12; color: Theme.textMuted; text: row.modelData.pid ?? "—" }

            Clickable {
                id: kill
                anchors { right: parent.right; rightMargin: 8 + 1; verticalCenter: parent.verticalCenter }
                width: 26; height: 26
                radius: Theme.radiusSmall
                base: row.armed ? Theme.danger : Theme.transparent
                under: Theme.surface
                border.width: 1
                border.color: row.armed ? Theme.danger : Theme.badgeBorder
                onClicked: {
                    if (!row.armed) { row.armed = true; disarm.restart(); return }
                    row.armed = false
                    if (row.modelData.docker)
                        Quickshell.execDetached(["docker", "stop", row.modelData.cmd])
                    else
                        Quickshell.execDetached(["kill", "-TERM", String(row.modelData.pid)])
                    Ports.refresh()
                }
                Icon { anchors.centerIn: parent; name: "x"; size: 11; strokeWidth: 2.6
                       color: row.armed ? Theme.accentText : Theme.danger }
                Timer { id: disarm; interval: 3000; onTriggered: row.armed = false }
            }
        }
    }

    Txt {
        id: footer
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 2; rightMargin: 2 }
        size: 11.5; color: Theme.textMuted
        wrapMode: Text.WordWrap
        lineHeight: 1.45
        text: Ports.count
            ? "Click a port to open http://localhost in the browser. Click ✕ twice to stop it. System ports (<1024) are hidden."
            : "No dev servers listening. System ports (<1024) are hidden."
    }
}
