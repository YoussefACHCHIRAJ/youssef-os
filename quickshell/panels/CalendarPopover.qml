import QtQuick
import qs.theme
import qs.components
import qs.services

// Month calendar under the clock.
Card {
    id: popup
    property int offset: 0          // months from today
    readonly property date today: Time.now
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    width: 260
    height: body.implicitHeight + padding * 2

    Column {
        id: body
        width: parent.width
        spacing: 8

        Item {
            width: parent.width; height: 26
            Clickable {
                anchors.left: parent.left; under: Theme.panelBg
                onClicked: popup.offset--
                Icon { anchors.centerIn: parent; name: "chevron-left"; size: 14; color: Theme.textMuted }
            }
            Txt {
                anchors.centerIn: parent; weight: Font.DemiBold
                text: Qt.formatDate(popup.shown, "MMMM yyyy")
            }
            Clickable {
                anchors.right: parent.right; under: Theme.panelBg
                onClicked: popup.offset++
                Icon { anchors.centerIn: parent; name: "chevron-right"; size: 14; color: Theme.textMuted }
            }
        }

        Grid {
            columns: 7
            columnSpacing: 2; rowSpacing: 2
            readonly property real cell: (body.width - 12) / 7
            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Txt {
                    required property string modelData
                    width: parent.cell; height: 22
                    horizontalAlignment: Text.AlignHCenter
                    size: 11; color: Theme.textMuted; text: modelData
                }
            }
            Repeater {
                // 6 weeks, Monday first
                model: 42
                Rectangle {
                    required property int index
                    readonly property int lead: (popup.shown.getDay() + 6) % 7
                    readonly property date d: new Date(popup.shown.getFullYear(), popup.shown.getMonth(), index - lead + 1)
                    readonly property bool inMonth: d.getMonth() === popup.shown.getMonth()
                    readonly property bool isToday: d.toDateString() === popup.today.toDateString()
                    width: parent.cell; height: 26
                    radius: Theme.radiusWorkspace
                    color: isToday ? Theme.accent : Theme.transparent
                    Txt {
                        anchors.centerIn: parent
                        mono: true; size: 11.5
                        weight: isToday ? Font.DemiBold : Font.Normal
                        color: isToday ? Theme.accentText : inMonth ? Theme.text : Theme.textMuted
                        opacity: inMonth || isToday ? 1 : 0.45
                        text: d.getDate()
                    }
                }
            }
        }
    }
}
