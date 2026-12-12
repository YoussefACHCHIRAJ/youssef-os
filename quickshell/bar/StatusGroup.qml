import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.theme
import qs.components
import qs.services

// Keyboard layout, Wi-Fi, Bluetooth, volume, battery.
Row {
    id: root
    spacing: 0
    // 10px side padding from the spec, minus each hit area's own inset
    leftPadding: 8
    rightPadding: 6

    // ---- keyboard layout badge: click cycles layouts ----
    Clickable {
        implicitWidth: Math.max(Theme.hitMin, badge.width + 4)
        implicitHeight: Theme.hitMin
        radius: Theme.radiusSmall
        onClicked: Keyboard.next()
        Rectangle {
            id: badge
            anchors.centerIn: parent
            width: kb.implicitWidth + 10
            height: kb.implicitHeight + 4
            radius: Theme.radiusBadge
            color: Theme.transparent
            border.color: Theme.badgeBorder
            border.width: 1
            Txt { id: kb; anchors.centerIn: parent; mono: true; size: 11; weight: Font.DemiBold; text: Keyboard.code }
        }
    }

    // ---- Wi-Fi / ethernet ----
    Item {
        id: net
        readonly property var devices: Networking.devices.values
        readonly property var wifiDev: devices.find(d => d.type === DeviceType.Wifi) ?? null
        readonly property var wiredUp: devices.some(d => d.type === DeviceType.Wired && d.connected)
        readonly property bool wifiUp: wifiDev?.connected ?? false
        implicitWidth: Theme.hitMin
        implicitHeight: Theme.hitMin
        Icon {
            anchors.centerIn: parent
            name: net.wifiUp ? "wifi" : net.wiredUp ? "ethernet" : "wifi-off"
            color: net.wifiUp || net.wiredUp ? Theme.text : Theme.textMuted
        }
    }

    // ---- Bluetooth: hidden when the adapter is off ----
    Item {
        id: bt
        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property int connected: (adapter?.devices?.values ?? []).filter(d => d.connected).length
        visible: adapter?.enabled ?? false
        implicitWidth: Theme.hitMin
        implicitHeight: Theme.hitMin
        Icon {
            anchors.centerIn: parent
            name: "bluetooth"
            color: bt.connected > 0 ? Theme.text : Theme.textMuted
        }
    }

    // ---- volume: click = mute, scroll = +-5% ----
    Clickable {
        id: vol
        readonly property var sink: Pipewire.defaultAudioSink
        readonly property bool muted: sink?.audio?.muted ?? false
        readonly property real level: sink?.audio?.volume ?? 0
        PwObjectTracker { objects: [vol.sink] }
        radius: Theme.radiusSmall
        onClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted
        onWheel: w => {
            if (!sink?.audio) return
            const step = w.angleDelta.y > 0 ? 0.05 : -0.05
            sink.audio.volume = Math.max(0, Math.min(1, Math.round((level + step) * 20) / 20))
        }
        Icon {
            anchors.centerIn: parent
            name: vol.muted ? "volume-x" : vol.level <= 0.001 ? "volume-0" : vol.level < 0.5 ? "volume-1" : "volume-2"
            color: vol.muted ? Theme.danger : Theme.text
        }
    }

    // ---- battery: hidden on machines without one ----
    Item {
        id: bat
        readonly property var dev: UPower.displayDevice
        readonly property real pct: {
            const p = dev?.percentage ?? 0
            return p <= 1 ? p * 100 : p   // Quickshell reports 0-1
        }
        readonly property bool charging: dev?.state === UPowerDeviceState.Charging
            || dev?.state === UPowerDeviceState.FullyCharged || dev?.state === UPowerDeviceState.PendingCharge
        readonly property color tone: charging ? Theme.text
            : pct <= 10 ? Theme.danger : pct <= 20 ? Theme.warning : Theme.text
        visible: dev?.isLaptopBattery ?? false
        implicitWidth: batRow.implicitWidth + 8
        implicitHeight: Theme.hitMin

        Row {
            id: batRow
            anchors.centerIn: parent
            spacing: 5
            // outlined battery, 20x12 like the mockup (26x14 viewBox)
            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 20; height: 12
                Rectangle {
                    x: 0.8; y: 0.8; width: 16.2; height: 9.2; radius: 2.3
                    color: Theme.transparent
                    border.color: bat.tone; border.width: 1.25
                    Rectangle {
                        x: 2; y: 2
                        height: parent.height - 4
                        width: Math.max(1, (parent.width - 4) * bat.pct / 100)
                        radius: 1.2
                        color: bat.tone
                    }
                }
                Rectangle { x: 18.2; y: 3.6; width: 1.6; height: 3.6; radius: 0.8; color: bat.tone }
                Icon {
                    visible: bat.charging
                    anchors.centerIn: parent; anchors.horizontalCenterOffset: -1.5
                    name: "bolt"; size: 9; color: Theme.barBg
                }
            }
            Txt { mono: true; size: 11.5; color: bat.tone; text: Math.round(bat.pct) + "%" }
        }
    }
}
