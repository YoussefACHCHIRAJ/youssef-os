import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Dev services from dev-services.json (click the hint to edit the file).
Rectangle {
    id: card
    implicitHeight: col.implicitHeight + 24
    radius: Theme.radiusCard
    color: Theme.surface
    border.color: Theme.surfaceBorder
    border.width: 1

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 8

        Item {
            width: parent.width; height: 20
            Txt { anchors.verticalCenter: parent.verticalCenter; text: "Dev services"; size: 13; weight: Font.DemiBold }
            Clickable {
                anchors { right: parent.right; rightMargin: -4; verticalCenter: parent.verticalCenter }
                width: hint.implicitWidth + 8; height: 22; radius: 6; under: Theme.surface
                onClicked: { Panels.close(); Quickshell.execDetached(["xdg-open", Quickshell.shellDir + "/dev-services.json"]) }
                Txt { id: hint; anchors.centerIn: parent; size: 11; color: Theme.textMuted; text: "docker · systemd" }
            }
        }

        Txt {
            visible: DevServices.services.length === 0
            size: 12; color: Theme.textMuted
            text: "No services configured. Click the hint above to edit dev-services.json."
            width: parent.width; wrapMode: Text.Wrap
        }

        Repeater {
            model: DevServices.services
            Item {
                id: row
                required property var modelData
                readonly property bool running: modelData.state === "running"
                readonly property bool missing: modelData.state === "missing"
                readonly property bool isPort: modelData.type === "port"
                readonly property bool busy: DevServices.busy[modelData.name] === true
                width: col.width; height: 26

                Rectangle {
                    id: dot
                    anchors.verticalCenter: parent.verticalCenter
                    width: 7; height: 7; radius: 4
                    color: row.running ? Theme.success : Theme.transparent
                    border.width: row.running ? 0 : 1.5
                    border.color: Theme.dotHollow
                }
                Row {
                    anchors { left: dot.right; leftMargin: 10; right: status.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 6
                    clip: true
                    Txt { mono: true; size: 12; color: row.running ? Theme.text : Theme.textMuted; text: row.modelData.name }
                    Txt { mono: true; size: 12; color: Theme.textMuted; visible: !!row.modelData.label; text: `(${row.modelData.label ?? ""})` }
                }
                Txt {
                    id: status
                    anchors { right: action.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    mono: true; size: 12; color: Theme.textMuted
                    text: row.busy ? "…" : row.missing ? "missing" : !row.running ? "stopped"
                        : row.modelData.port ? ":" + row.modelData.port : (row.modelData.detail || "running")
                }
                Clickable {
                    id: action
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 26; height: 26; radius: Theme.radiusSmall
                    under: Theme.surface
                    border.width: 1; border.color: Theme.badgeBorder
                    readonly property string kind: row.isPort ? "open" : row.running ? "stop" : "start"
                    enabled: !row.busy && !row.missing && !(row.isPort && !row.running)
                    opacity: enabled ? 1 : 0.4
                    onClicked: {
                        if (kind === "open") {
                            Panels.close()
                            Quickshell.execDetached(["xdg-open", `http://localhost:${row.modelData.port}`])
                        } else DevServices.act(kind, row.modelData.name)
                    }
                    Icon {
                        anchors.centerIn: parent
                        name: action.kind === "open" ? "open" : action.kind === "stop" ? "square" : "play"
                        size: action.kind === "open" ? 12 : 11
                        strokeWidth: 2.2
                        color: action.kind === "start" ? Theme.success : Theme.text
                    }
                }
            }
        }
    }
}
