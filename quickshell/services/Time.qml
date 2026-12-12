pragma Singleton
import QtQuick
import Quickshell

// Minute-precision clock: wakes once a minute, no polling.
Singleton {
    readonly property date now: clock.date
    readonly property string day: Qt.formatDateTime(clock.date, "ddd d MMM")
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm")
    SystemClock { id: clock; precision: SystemClock.Minutes }
}
