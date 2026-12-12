import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

// Shot · Record · OCR · Clips · Scratch. The panel closes first.
Row {
    id: row
    spacing: 6
    readonly property real cellW: (width - 4 * spacing) / 5

    function run(script) {
        Panels.close()
        Quickshell.execDetached([Quickshell.shellDir + "/scripts/" + script])
    }

    Repeater {
        model: [
            { id: "shot",    label: "Shot",    icon: "shot" },
            { id: "record",  label: "Record",  icon: "record" },
            { id: "ocr",     label: "OCR",     icon: "ocr" },
            { id: "clips",   label: "Clips",   icon: "clips" },
            { id: "scratch", label: "Scratch", icon: "terminal" }
        ]
        Clickable {
            id: tool
            required property var modelData
            readonly property bool recording: modelData.id === "record" && Recorder.recording
            width: row.cellW; height: 52
            radius: 10
            base: recording ? Theme.tint(Theme.danger, 0.16) : Theme.surface
            under: Theme.panelBg
            border.width: 1; border.color: recording ? Theme.powerBorder : Theme.surfaceBorder
            onClicked: row.run(modelData.id)

            Column {
                anchors.centerIn: parent
                spacing: 4
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 16; height: 16
                    Icon { anchors.fill: parent; name: tool.modelData.icon; size: 16 }
                    Rectangle {   // the red dot inside the record icon
                        visible: tool.modelData.id === "record"
                        anchors.centerIn: parent
                        width: tool.recording ? 6 : 4.5; height: width
                        radius: tool.recording ? 1 : width / 2
                        color: Theme.danger
                    }
                }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; size: 10.5
                      text: tool.recording ? "Stop" : tool.modelData.label }
            }
        }
    }
}
