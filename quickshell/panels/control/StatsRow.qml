import QtQuick
import qs.theme
import qs.services

Row {
    id: row
    spacing: 8
    readonly property real cardW: (width - 3 * spacing) / 4

    StatCard { width: row.cardW; label: "CPU"; value: Math.round(Stats.cpu) + "%"; history: Stats.cpuHistory }
    StatCard {
        width: row.cardW; label: "Memory"
        value: Stats.memUsed.toFixed(1); unit: `/${Stats.memTotal}G`
        fraction: Stats.memUsed / Stats.memTotal
    }
    StatCard {
        width: row.cardW; label: "Disk /"
        value: Math.round(Stats.diskUsed); unit: `/${Stats.diskTotal}G`
        fraction: Stats.diskUsed / Stats.diskTotal
    }
    StatCard {
        width: row.cardW; label: "Temp"
        value: Stats.temp === null ? "–" : Stats.temp + "°"; unit: Stats.temp === null ? "" : "C"
        fraction: (Stats.temp ?? 0) / Stats.tempMax
        barColor: Theme.warning
    }
}
