import QtQuick
import Quickshell.Services.Pipewire
import qs.theme
import qs.components
import qs.services

// Brightness, volume, mic + output / input device pickers.
Rectangle {
    id: card
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    property string picking: ""          // "" | "sink" | "source"

    function nodeName(n) {
        if (!n) return "None"
        return (n.description || n.nickname || n.name).replace(/ (Analog|Digital) Stereo$/, "")
    }
    readonly property var devices: Pipewire.nodes.values.filter(n =>
        n.audio && !n.isStream && n.isSink === (picking === "sink"))

    PwObjectTracker { objects: [card.sink, card.source] }

    implicitHeight: col.implicitHeight + 24
    radius: Theme.radiusCard
    color: Theme.surface
    border.color: Theme.surfaceBorder
    border.width: 1

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 10

        Slider {
            width: parent.width
            visible: Brightness.available
            icon: "sun"
            value: Brightness.value
            onMoved: v => Brightness.set(v)
        }
        Slider {
            readonly property bool muted: card.sink?.audio?.muted ?? false
            width: parent.width
            icon: muted ? "volume-x" : "volume-2"
            iconColor: muted ? Theme.danger : Theme.textMuted
            iconClickable: true
            value: card.sink?.audio?.volume ?? 0
            fill: muted ? Theme.trackMuted : Theme.text
            label: muted ? "mute" : Math.round(value * 100)
            labelColor: muted ? Theme.danger : Theme.textMuted
            onIconClicked: if (card.sink?.audio) card.sink.audio.muted = !muted
            onMoved: v => { if (card.sink?.audio) card.sink.audio.volume = v }
        }
        Slider {
            readonly property bool muted: card.source?.audio?.muted ?? false
            width: parent.width
            visible: card.source !== null
            icon: muted ? "mic-off" : "mic"
            iconColor: muted ? Theme.danger : Theme.textMuted
            iconClickable: true
            value: card.source?.audio?.volume ?? 0
            fill: muted ? Theme.trackMuted : Theme.text
            label: muted ? "mute" : Math.round(value * 100)
            labelColor: muted ? Theme.danger : Theme.textMuted
            onIconClicked: if (card.source?.audio) card.source.audio.muted = !muted
            onMoved: v => { if (card.source?.audio) card.source.audio.volume = v }
        }

        Item { width: parent.width; height: 1   // divider, 2px extra air like the mockup
               Rectangle { width: parent.width; height: 1; y: 2; color: Theme.surfaceBorder } }

        // Output / Input: click to pick another device
        Item {
            width: parent.width; height: 22
            Clickable {
                anchors { left: parent.left; leftMargin: -4; verticalCenter: parent.verticalCenter }
                width: outRow.implicitWidth + 8; height: 24
                radius: Theme.radiusSmall; under: Theme.surface
                onClicked: card.picking = card.picking === "sink" ? "" : "sink"
                Row {
                    id: outRow
                    anchors.centerIn: parent
                    Txt { size: 11.5; color: Theme.textMuted; text: "Output: " }
                    Txt { size: 11.5; text: card.nodeName(card.sink)
                          width: Math.min(implicitWidth, 150); elide: Text.ElideRight }
                }
            }
            Clickable {
                anchors { right: parent.right; rightMargin: -4; verticalCenter: parent.verticalCenter }
                width: inRow.implicitWidth + 8; height: 24
                radius: Theme.radiusSmall; under: Theme.surface
                onClicked: card.picking = card.picking === "source" ? "" : "source"
                Row {
                    id: inRow
                    anchors.centerIn: parent
                    Txt { size: 11.5; color: Theme.textMuted; text: "Input: " }
                    Txt { size: 11.5; text: card.nodeName(card.source)
                          width: Math.min(implicitWidth, 120); elide: Text.ElideRight }
                }
            }
        }

        // device list for the picker
        Column {
            width: parent.width
            visible: card.picking !== ""
            spacing: 2
            Repeater {
                model: card.picking ? card.devices : []
                Clickable {
                    id: dev
                    required property var modelData
                    readonly property bool current: modelData === (card.picking === "sink" ? card.sink : card.source)
                    width: parent.width; height: 28
                    radius: Theme.radiusSmall; under: Theme.surface
                    onClicked: {
                        if (card.picking === "sink") Pipewire.preferredDefaultAudioSink = modelData
                        else Pipewire.preferredDefaultAudioSource = modelData
                        card.picking = ""
                    }
                    Icon { id: tick; anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter }
                           name: "check"; size: 13; color: Theme.accent; visible: dev.current }
                    Txt { anchors { left: parent.left; leftMargin: 26; right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                          size: 12; elide: Text.ElideRight
                          color: dev.current ? Theme.text : Theme.textMuted
                          text: card.nodeName(dev.modelData) }
                }
            }
        }
    }
}
