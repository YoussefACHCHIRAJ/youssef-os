import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme
import qs.components
import qs.services

// Top bar, one per monitor (see shell.qml).
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    readonly property var hyprMonitor: Hyprland.monitorFor(modelData)

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: Theme.transparent
    WlrLayershell.namespace: "qs-bar"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        anchors.fill: parent
        color: Theme.tint(Theme.barBg, Theme.surfaceAlpha)
        // a click on empty bar space counts as "outside" for open panels
        MouseArea { anchors.fill: parent; onClicked: Panels.close() }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 1
            color: Theme.barBorder
        }
    }

    // ---- left ----
    Row {
        anchors { left: parent.left; leftMargin: Theme.barPadding; verticalCenter: parent.verticalCenter }
        spacing: 10

        Launcher {}
        Workspaces { monitor: bar.hyprMonitor }
        FocusPill {}
    }

    // ---- center: absolutely centered on the monitor ----
    Clock { anchors.centerIn: parent; barWindow: bar }

    // ---- right ----
    Row {
        anchors { right: parent.right; rightMargin: Theme.barPadding; verticalCenter: parent.verticalCenter }
        spacing: 6

        RecPill { anchors.verticalCenter: parent.verticalCenter }
        DevPill { barWindow: bar }
        StatusGroup {}
        ControlButton { barWindow: bar }
    }
}
