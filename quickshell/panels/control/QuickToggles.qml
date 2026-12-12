import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.theme
import qs.services

// 3 x 2 grid of toggles.
Grid {
    id: grid
    columns: 3
    spacing: 8
    readonly property real tileW: (width - 2 * spacing) / 3

    readonly property var wifiDev: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property string ssid: (wifiDev?.networks?.values ?? []).find(n => n.connected)?.name ?? ""
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int btConnected: (adapter?.devices?.values ?? []).filter(d => d.connected).length

    Tile {
        width: grid.tileW
        icon: "wifi"; title: "Wi-Fi"
        active: Networking.wifiEnabled
        subtitle: !Networking.wifiEnabled ? "Off" : grid.ssid || "Not connected"
        onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
        onSecondary: { Panels.close(); Quickshell.execDetached(["nm-connection-editor"]) }
    }
    Tile {
        width: grid.tileW
        icon: "bluetooth"; title: "Bluetooth"
        active: grid.adapter?.enabled ?? false
        subtitle: !grid.adapter ? "No adapter" : !grid.adapter.enabled ? "Off"
            : grid.btConnected === 0 ? "On · no devices"
            : `On · ${grid.btConnected} device${grid.btConnected > 1 ? "s" : ""}`
        onToggled: if (grid.adapter) grid.adapter.enabled = !grid.adapter.enabled
        onSecondary: { Panels.close(); Quickshell.execDetached(["blueman-manager"]) }
    }
    Tile {
        width: grid.tileW
        icon: "shield"; title: "VPN"
        active: Vpn.on
        subtitle: Vpn.configured ? `${Vpn.primary.name} · ${Vpn.on ? "on" : "off"}` : "Not set up"
        onToggled: Vpn.toggle()
        onSecondary: { Panels.close(); Quickshell.execDetached(["nm-connection-editor"]) }
    }
    Tile {
        width: grid.tileW
        icon: Notifs.dnd ? "bell-off" : "bell"; title: "Focus"
        active: Notifs.dnd
        subtitle: Notifs.dnd ? "DND on" : "DND off"
        onToggled: Notifs.toggleDnd()
    }
    Tile {
        width: grid.tileW
        icon: "moon"; title: "Night light"
        active: NightLight.on
        subtitle: NightLight.on ? `On · ${NightLight.temperature}K` : `from ${NightLight.from}`
        onToggled: NightLight.toggle()
    }
    Tile {
        width: grid.tileW
        icon: "cup"; title: "Caffeine"
        active: Caffeine.on
        subtitle: Caffeine.on ? "idle inhibited" : "off"
        onToggled: Caffeine.toggle()
    }
}
