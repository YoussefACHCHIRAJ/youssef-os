import QtQuick
import QtQuick.Effects
import qs.theme

// Panel surface: panel-bg, 1px border, radius, big soft drop shadow.
Rectangle {
    id: card
    property int padding: 12
    default property alias content: inner.data

    radius: Theme.radiusPopover
    color: Theme.tint(Theme.panelBg, Theme.surfaceAlpha)
    border.color: Theme.panelBorder
    border.width: 1

    layer.enabled: true
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Theme.shadow
        shadowVerticalOffset: Theme.shadowOffset
        shadowBlur: 1.0
        blurMax: Theme.shadowBlur
    }

    // swallow clicks so they don't reach the overlay's "click outside"
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

    Item {
        id: inner
        anchors { fill: parent; margins: card.padding }
    }
}
