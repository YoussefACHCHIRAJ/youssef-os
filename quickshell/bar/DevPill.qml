import QtQuick
import qs.theme
import qs.components
import qs.services

// Docker (running containers) + lowest listening dev port.
// Docker part hides when the daemon is down; ports part hides when none.
Rectangle {
    id: root
    property var barWindow

    visible: Docker.available || Ports.count > 0
    implicitWidth: row.implicitWidth + 8
    implicitHeight: 26
    radius: Theme.radiusPill
    color: Theme.surface
    border.color: Theme.surfaceBorder
    border.width: 1

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 0   // the 6px inner padding of each button makes the 12px gap

        Clickable {
            id: docker
            visible: Docker.available
            implicitWidth: dRow.implicitWidth + 12
            implicitHeight: 22
            radius: Theme.radiusSmall
            under: Theme.surface
            onClicked: Panels.toggle("docker", docker, root.barWindow.screen)
            Row {
                id: dRow
                anchors.centerIn: parent
                spacing: 5
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "layers"; size: 14; color: Theme.accent }
                Txt { mono: true; size: 11.5; text: Docker.running }
            }
        }

        Clickable {
            id: ports
            visible: Ports.count > 0
            implicitWidth: pRow.implicitWidth + 12
            implicitHeight: 22
            radius: Theme.radiusSmall
            under: Theme.surface
            onClicked: Panels.toggle("ports", ports, root.barWindow.screen)
            Row {
                id: pRow
                anchors.centerIn: parent
                spacing: 5
                Icon { anchors.verticalCenter: parent.verticalCenter; name: "crosshair"; size: 14; color: Theme.success }
                Txt { mono: true; size: 11.5; text: ":" + (Ports.lowest?.port ?? "") }
                Txt { mono: true; size: 11.5; color: Theme.textMuted; visible: Ports.count > 1; text: "+" + (Ports.count - 1) }
            }
        }
    }
}
