import QtQuick
import qs.theme

// Rounded hit area with a hover state (+4% lightness) and pointer cursor.
// `base` is the resting background; use `under` for transparent buttons
// so the hover color is computed from what they sit on.
Rectangle {
    id: root
    property color base: Theme.transparent
    property color under: Theme.barBg
    property bool hoverEnabled: true
    readonly property bool hovered: area.containsMouse
    property alias acceptedButtons: area.acceptedButtons
    signal clicked(var mouse)
    signal wheel(var wheel)

    implicitWidth: Theme.hitMin
    implicitHeight: Theme.hitMin
    radius: Theme.radiusButton
    color: hovered && hoverEnabled ? Theme.hover(base.a > 0.05 ? base : under) : base

    Behavior on color { ColorAnimation { duration: 90 } }

    MouseArea {
        id: area
        // never smaller than the 26px minimum hit area
        anchors.fill: parent
        anchors.topMargin: -Math.max(0, (Theme.hitMin - root.height) / 2)
        anchors.bottomMargin: anchors.topMargin
        anchors.leftMargin: -Math.max(0, (Theme.hitMin - root.width) / 2)
        anchors.rightMargin: anchors.leftMargin
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: m => root.clicked(m)
        onWheel: w => root.wheel(w)
    }
}
