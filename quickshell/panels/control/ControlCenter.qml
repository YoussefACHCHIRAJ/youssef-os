import QtQuick
import qs.theme
import qs.components
import qs.services
import ".."

// Control center: header, toggles, sliders, stats, dev services, tools,
// notifications.
// Scrolls when taller than maxHeight (= monitor height - 58).
Card {
    id: cc
    property real maxHeight: 800
    width: Theme.panelWidth
    height: Math.min(maxHeight, body.implicitHeight + padding * 2)
    radius: Theme.radiusPanel
    padding: 14

    // services that only work while the panel is open
    Component.onCompleted: { Stats.active = true; Brightness.active = true; Vpn.active = true; DevServices.active = true }
    Component.onDestruction: { Stats.active = false; Brightness.active = false; Vpn.active = false; DevServices.active = false }

    Flickable {
        id: flick
        anchors.fill: parent
        contentHeight: body.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
            id: body
            width: flick.width
            spacing: 12

            Header { width: parent.width; onPowerClicked: b => powerMenu.visible = !powerMenu.visible }
            QuickToggles { width: parent.width }
            SlidersCard { width: parent.width }
            StatsRow { width: parent.width }
            DevServicesCard { width: parent.width }
            ToolsRow { width: parent.width }
            NotificationsSection { width: parent.width }
        }
    }

    // power menu floats over the content; a click elsewhere in the panel closes it
    MouseArea {
        anchors.fill: parent
        visible: powerMenu.visible
        onPressed: powerMenu.visible = false
    }
    PowerMenu {
        id: powerMenu
        visible: false
        anchors { right: parent.right; top: parent.top; topMargin: 36 + 6 }
        onDone: visible = false
        onVisibleChanged: armed = ""
    }
}
