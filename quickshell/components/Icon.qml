import QtQuick
import QtQuick.Shapes
import qs.theme

// Thin-stroke icon set (Lucide-style paths on a 24x24 grid), drawn as
// vector shapes so they take any theme color. Usage: Icon { name: "wifi" }
Item {
    id: root
    property string name: ""
    property color color: Theme.text
    property real size: Theme.iconSize
    property real strokeWidth: 2
    // Icons in `filled` are painted instead of stroked.
    readonly property bool filled: ["arch", "bolt", "dot", "play", "stop", "square"].indexOf(name) >= 0

    implicitWidth: size
    implicitHeight: size

    // circle(cx, cy, r) as SVG path data
    function c(x, y, r) {
        return `M${x - r} ${y} a${r} ${r} 0 1 0 ${2 * r} 0 a${r} ${r} 0 1 0 ${-2 * r} 0 `
    }

    readonly property var paths: ({
        "arch":       "M12 2 3 21c3-2 5.5-3 9-3s6 1 9 3z",
        "timer":      c(12, 13, 8) + "M12 9v4l2 2M9 2h6",
        "layers":     "M12 3 2 8l10 5 10-5zM2 13l10 5 10-5",
        "crosshair":  c(12, 12, 3) + "M12 2v4M12 18v4M2 12h4M18 12h4",
        "wifi":       "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0" + c(12, 19.5, 0.6),
        "wifi-off":   "M12 20h.01M8.5 16.43a5 5 0 0 1 7 0M5 12.86a10 10 0 0 1 5.17-2.69M19 12.86a10 10 0 0 0-2-1.52M2 8.82a15 15 0 0 1 4.18-2.64M22 8.82a15 15 0 0 0-11.29-3.76M2 2l20 20",
        "ethernet":   "M3 20V9h18v11zM7 20v-4M12 20v-4M17 20v-4M8 9V5h8v4",
        "bluetooth":  "M7 7l10 10-5 5V2l5 5L7 17",
        "volume-x":   "M11 5 6 9H3v6h3l5 4zM16 9l5 6M21 9l-5 6",
        "volume-0":   "M11 5 6 9H3v6h3l5 4z",
        "volume-1":   "M11 5 6 9H3v6h3l5 4zM15.5 8.5a5 5 0 0 1 0 7",
        "volume-2":   "M11 5 6 9H3v6h3l5 4zM15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14",
        "sliders":    "M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12" + c(16, 6, 2) + c(10, 12, 2) + c(18, 18, 2),
        "bell-off":   "M10.27 21a2 2 0 0 0 3.46 0M17 17H4a1 1 0 0 1-.74-1.67C4.59 13.96 6 12.5 6 8a6 6 0 0 1 .26-1.74M2 2l20 20M8.67 3.01A6 6 0 0 1 18 8c0 2.69.77 4.65 1.71 6.05",
        "bolt":       "M13 2 3 14h9l-1 8 10-12h-9l1-8z",
        "chevron-left":  "M15 18l-6-6 6-6",
        "chevron-right": "M9 18l6-6-6-6",
        "dot":        c(12, 12, 6),
        "x":          "M18 6 6 18M6 6l12 12",
        "play":       "M7 4v16l13-8z",
        "stop":       "M6 6h12v12H6z",
        "lock":       "M7 11h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2zM8 11V7a4 4 0 0 1 8 0v4",
        "power":      "M12 3v9M6.3 6.3a8 8 0 1 0 11.4 0",
        "shield":     "M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z",
        "bell":       "M6 8a6 6 0 0 1 12 0c0 7 3 8 3 8H3s3-1 3-8M10 21h4",
        "moon":       "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z",
        "cup":        "M4 8h13v5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM17 10h2a2 2 0 0 1 0 4h-2",
        "sun":        c(12, 12, 4) + "M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4",
        "mic":        "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5 11a7 7 0 0 0 14 0M12 18v3",
        "mic-off":    "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5 11a7 7 0 0 0 14 0M12 18v3M3 3l18 18",
        "log-out":    "M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9",
        "rotate":     "M3 12a9 9 0 1 0 3-6.7L3 8M3 3v5h5",
        "check":      "M5 12l5 5 9-10",
        "chevron-down": "M6 9l6 6 6-6",
        "shot":       "M4 8V5h3M17 5h3v3M20 16v3h-3M7 19H4v-3" + c(12, 12, 3),
        "record":     c(12, 12, 8),
        "ocr":        "M4 7V4h16v3M9 20h6M12 4v16",
        "clips":      "M8 3h8a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zM7 5H5v16h14V5h-2",
        "terminal":   "M5 8l4 4-4 4M12 17h7",
        "shield-alert": "M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM12 9v4M12 16v.5",
        "open":       "M14 4h6v6M20 4l-9 9M18 14v5H5V6h5",
        "square":     "M7 5h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z",
        "external":   "M15 3h6v6M10 14 21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"
    })

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.filled ? Theme.transparent : root.color
            strokeWidth: root.filled ? 0 : root.strokeWidth
            fillColor: root.filled ? root.color : Theme.transparent
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.name] ?? "" }
        }
    }
}
