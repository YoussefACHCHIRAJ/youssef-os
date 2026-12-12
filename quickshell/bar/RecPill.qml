import QtQuick
import qs.theme
import qs.components
import qs.services

// Shown while a screen recording runs. Click to stop.
Clickable {
    visible: Recorder.recording
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 22
    radius: Theme.radiusTimer
    base: Theme.tint(Theme.danger, 0.14)
    onClicked: Recorder.stop()
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 7; height: 7; radius: 4; color: Theme.danger
            SequentialAnimation on opacity {
                running: Recorder.recording; loops: Animation.Infinite
                NumberAnimation { to: 0.35; duration: 700 }
                NumberAnimation { to: 1; duration: 700 }
            }
        }
        Txt { mono: true; size: 11.5; color: Theme.danger; text: "REC " + Recorder.label }
    }
}
