import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Notifications
import qs.theme
import qs.components
import qs.services

// One notification. Full variant: icon tile, title + time, body, actions.
// Compact variant (no body): one row. Click = default action,
// right-click or the hover ✕ = dismiss. `floating` = toast styling.
Rectangle {
    id: card
    required property var notif
    property bool floating: false
    readonly property bool compact: (notif?.body ?? "").trim() === ""
    readonly property bool hovered: hover.hovered
    readonly property var actions: (notif?.actions ?? []).filter(a => a.identifier !== "default")
    readonly property color tone: notif?.urgency === NotificationUrgency.Critical ? Theme.warning
        : notif?.urgency === NotificationUrgency.Low ? Theme.textMuted : Theme.accent
    readonly property string iconSource: {
        if (!notif) return ""
        if (notif.image) return notif.image
        if (notif.appIcon) return notif.appIcon.startsWith("/") || notif.appIcon.includes("://")
            ? notif.appIcon : Quickshell.iconPath(notif.appIcon, true)
        return ""
    }
    function rel(ms) {
        const m = Math.floor((Time.now.getTime() - ms) / 60000)
        return m < 1 ? "now" : m < 60 ? `${m}m` : m < 1440 ? `${Math.floor(m / 60)}h` : `${Math.floor(m / 1440)}d`
    }

    implicitHeight: (compact ? 10 : 12) * 2 + content.implicitHeight
    radius: Theme.radiusCard
    color: floating ? Theme.tint(Theme.panelBg, Theme.surfaceAlpha) : Theme.surface
    border.width: 1
    border.color: floating ? Theme.panelBorder : Theme.surfaceBorder

    layer.enabled: floating
    layer.effect: MultiEffect {
        shadowEnabled: true; shadowColor: Theme.shadow
        shadowVerticalOffset: 12; shadowBlur: 1.0; blurMax: 32
    }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Notifs.defaultAction(card.notif) ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: m => {
            if (m.button === Qt.RightButton) { Notifs.dismiss(card.notif); return }
            const a = Notifs.defaultAction(card.notif)
            if (a) Notifs.invoke(card.notif, a)
        }
    }

    Item {
        id: content
        anchors { left: parent.left; right: parent.right; top: parent.top
                  leftMargin: 12; rightMargin: 12; topMargin: card.compact ? 10 : 12 }
        implicitHeight: Math.max(30, text.implicitHeight)

        // 30x30 tinted icon tile
        Rectangle {
            id: tile
            width: 30; height: 30; radius: Theme.radiusButton
            anchors.verticalCenter: card.compact ? parent.verticalCenter : undefined
            color: Theme.tint(card.tone, 0.14)
            Image {
                id: img
                anchors.centerIn: parent
                width: 18; height: 18
                sourceSize: Qt.size(36, 36)
                source: card.iconSource
                visible: status === Image.Ready
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: !img.visible
                name: card.notif?.urgency === NotificationUrgency.Critical ? "shield-alert" : "bell"
                color: card.tone
            }
        }

        Column {
            id: text
            anchors { left: tile.right; leftMargin: 10; right: parent.right
                      verticalCenter: card.compact ? parent.verticalCenter : undefined }
            spacing: 3

            Item {
                width: parent.width; height: title.implicitHeight
                Txt {
                    id: title
                    anchors { left: parent.left; right: corner.left; rightMargin: 8 }
                    elide: Text.ElideRight
                    size: 12.5; weight: Font.DemiBold
                    text: card.notif?.summary || card.notif?.appName || "Notification"
                }
                Item {
                    id: corner
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: Math.max(time.implicitWidth, 18); height: 18
                    Txt { id: time; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                          visible: !card.hovered; size: 11; color: Theme.textMuted
                          text: card.notif ? card.rel(Notifs.age(card.notif)) : "" }
                    Clickable {
                        anchors.centerIn: parent
                        visible: card.hovered
                        width: 20; height: 20; radius: 6
                        under: card.color
                        onClicked: Notifs.dismiss(card.notif)
                        Icon { anchors.centerIn: parent; name: "x"; size: 11; strokeWidth: 2.4; color: Theme.textMuted }
                    }
                }
            }
            Txt {
                width: parent.width
                visible: !card.compact
                size: 12; color: Theme.textMuted
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                lineHeight: 1.15
                textFormat: Text.PlainText
                text: card.notif?.body ?? ""
            }
            Row {
                visible: card.actions.length > 0
                topPadding: 4
                spacing: 6
                Repeater {
                    model: card.actions
                    Clickable {
                        required property var modelData
                        required property int index
                        width: label.implicitWidth + 20; height: 26
                        radius: Theme.radiusSmall
                        base: index === 0 ? Theme.surface2 : Theme.transparent
                        under: card.color
                        onClicked: Notifs.invoke(card.notif, modelData)
                        Txt { id: label; anchors.centerIn: parent; size: 11.5
                              color: index === 0 ? Theme.text : Theme.textMuted; text: modelData.text }
                    }
                }
            }
        }
    }
}
