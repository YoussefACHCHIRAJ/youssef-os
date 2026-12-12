import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import "control"

// Full-screen transparent layer hosting the open panel on one monitor.
// The bar strip is cut out of its input mask so bar buttons keep working;
// anywhere else outside the card closes it, and so does Esc.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    readonly property bool open: Panels.current !== "" && Panels.screen === modelData

    visible: open
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.transparent
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-panel"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region {
        item: hitArea
        Region { item: barStrip; intersection: Intersection.Subtract }
    }

    Item { id: barStrip; width: parent.width; height: Theme.barHeight }

    Item {
        id: hitArea
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Panels.close()
        }

        // Control center: top-right, 46px from the top, 12px from the edge.
        Loader {
            active: win.open && Panels.current === "control"
            x: win.width - Theme.panelWidth - Theme.panelRight
            y: Theme.panelTop
            sourceComponent: ControlCenter { maxHeight: win.height - Theme.panelBottomGap }
        }

        // Popovers hang under their bar item, clamped to the screen.
        Loader {
            id: popover
            active: win.open && Panels.current !== "control"
            readonly property real w: item ? item.width : 0
            x: Math.max(Theme.panelRight, Math.min(win.width - w - Theme.panelRight, Panels.anchorX - w / 2))
            y: Theme.barHeight + Theme.popoverGap
            sourceComponent: {
                switch (Panels.current) {
                case "docker":   return dockerC
                case "ports":    return portsC
                case "calendar": return calendarC
                }
                return null
            }
        }
    }

    readonly property real maxPanelHeight: height - Theme.panelBottomGap

    Component { id: dockerC;   DockerPopover   { maxHeight: win.maxPanelHeight } }
    Component { id: portsC;    PortsPopover    { maxHeight: win.maxPanelHeight } }
    Component { id: calendarC; CalendarPopover {} }
}
