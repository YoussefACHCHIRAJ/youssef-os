import QtQuick
import Quickshell
import qs.theme
import qs.components

Clickable {
    implicitWidth: 28
    implicitHeight: 28
    onClicked: Quickshell.execDetached([Quickshell.shellDir + "/scripts/launcher"])
    Icon { anchors.centerIn: parent; name: "arch"; size: 16; color: Theme.accent }
}
