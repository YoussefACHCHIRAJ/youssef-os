import QtQuick
import qs.theme

// Text with spec sizes in CSS px. `mono` switches to JetBrains Mono.
Text {
    property real size: 12.5
    property bool mono: false
    property int weight: Font.Normal

    color: Theme.text
    font.family: mono ? Theme.fontMono : Theme.fontUi
    font.pointSize: Theme.pt(size)
    font.weight: weight
    renderType: Text.NativeRendering
    verticalAlignment: Text.AlignVCenter
}
