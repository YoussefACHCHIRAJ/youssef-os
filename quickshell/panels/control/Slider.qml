import QtQuick
import qs.theme
import qs.components

// Row: icon (click = action, e.g. mute) | 6px track | value (32px).
Item {
    id: root
    property string icon
    property color iconColor: Theme.textMuted
    property real value: 0            // 0..1
    property color fill: Theme.text
    property string label: Math.round(value * 100)
    property color labelColor: Theme.textMuted
    property bool iconClickable: false
    signal moved(real v)
    signal iconClicked()

    // 16px row like the mockup; the drag area extends to the 26px minimum
    implicitHeight: 16

    Clickable {
        id: iconBtn
        anchors { left: parent.left; leftMargin: -5; verticalCenter: parent.verticalCenter }
        hoverEnabled: root.iconClickable
        enabled: root.iconClickable
        under: Theme.surface
        radius: Theme.radiusSmall
        onClicked: root.iconClicked()
        Icon { anchors.centerIn: parent; name: root.icon; color: root.iconColor }
    }

    Item {
        id: track
        anchors { left: parent.left; leftMargin: 15 + 10; right: valueText.left; rightMargin: 10
                  top: parent.top; bottom: parent.bottom }
        Rectangle {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            height: 6; radius: 3
            color: Theme.track
            Rectangle {
                width: Math.max(6, parent.width * Math.max(0, Math.min(1, root.value)))
                height: 6; radius: 3
                color: root.fill
            }
        }
        MouseArea {
            anchors.fill: parent
            anchors.topMargin: -(Theme.hitMin - parent.height) / 2
            anchors.bottomMargin: anchors.topMargin
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            function at(x) { return Math.max(0, Math.min(1, x / width)) }
            onPressed: m => root.moved(at(m.x))
            onPositionChanged: m => { if (pressed) root.moved(at(m.x)) }
            onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
        }
    }

    Txt {
        id: valueText
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        width: 32
        horizontalAlignment: Text.AlignRight
        mono: true; size: 11
        color: root.labelColor
        text: root.label
    }
}
