import QtQuick
import QtQuick.Shapes
import qs.theme
import qs.components

// Label, big mono number + unit, then a bar (fraction) or a sparkline.
Rectangle {
    id: card
    property string label
    property string value
    property string unit
    property real fraction: 0
    property color barColor: Theme.accent
    property var history: null          // array of 0..100 -> sparkline

    implicitHeight: col.implicitHeight + 20
    radius: Theme.radiusCard
    color: Theme.surface
    border.color: Theme.surfaceBorder
    border.width: 1

    Column {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        spacing: 4

        Txt { size: 11; color: Theme.textMuted; text: card.label }
        Row {
            Txt { mono: true; size: 15; weight: Font.DemiBold; text: card.value; anchors.baseline: unitText.baseline }
            Txt { id: unitText; mono: true; size: 11; color: Theme.textMuted; text: card.unit }
        }

        Item {
            width: parent.width; height: 16
            visible: card.history !== null
            Shape {
                id: spark
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                readonly property var pts: {
                    const h = card.history ?? []
                    if (h.length < 2) return [Qt.point(0, 14), Qt.point(width, 14)]
                    const top = Math.max(25, ...h) * 1.1
                    const n = 30
                    return h.map((v, i) => Qt.point(width * (i + n - h.length) / (n - 1), 15 - 13 * v / top))
                }
                ShapePath {
                    strokeColor: Theme.accent
                    strokeWidth: 1.6
                    fillColor: Theme.transparent
                    joinStyle: ShapePath.RoundJoin
                    capStyle: ShapePath.RoundCap
                    PathPolyline { path: spark.pts }
                }
            }
        }

        // same 16px slot as the sparkline so all four cards line up
        Item {
            width: parent.width; height: 16
            visible: card.history === null
            Rectangle {
                anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 6 }
                height: 4; radius: 2
                color: Theme.track
                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, card.fraction))
                    height: 4; radius: 2
                    color: card.barColor
                }
            }
        }
    }
}
