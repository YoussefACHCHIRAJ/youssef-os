pragma Singleton
import QtQuick
import Quickshell

// The ONE place for colors, sizes, radii and fonts.
// Every component imports this (`import qs.theme`); no hex values elsewhere.
Singleton {
    id: root

    // ---- colors -------------------------------------------------------
    readonly property color bgDesktop:   "#0B0C0F"
    readonly property color barBg:       "#111318"
    readonly property color barBorder:   "#1F2229"
    readonly property color panelBg:     "#121419"
    readonly property color panelBorder: "#23262E"
    readonly property color surface:     "#181B21"
    readonly property color surfaceBorder: "#22252C"
    readonly property color surface2:    "#262A32"
    readonly property color track:       "#2A2E36"
    readonly property color trackMuted:  "#4A505B"
    readonly property color badgeBorder: "#2C3038"
    readonly property color dotHollow:   "#6B717C"
    readonly property color avatarBg:    "#1E2A40"
    readonly property color powerBg:     "#1F1416"
    readonly property color powerBorder: "#3A2326"

    readonly property color text:      "#E7E9EE"
    readonly property color textMuted: "#9AA1AC"
    readonly property color accent:    "#7FB2FF"
    readonly property color accentText:  "#0B1220"
    readonly property color success:   "#5BD59A"
    readonly property color warning:   "#F2B45A"
    readonly property color danger:    "#FF7A7A"
    readonly property color shadow:    Qt.rgba(0, 0, 0, 0.5)
    readonly property color transparent: "transparent"

    // Translucency for blur (Hyprland layer rule does the blur).
    readonly property real surfaceAlpha: 0.92

    // ---- fonts --------------------------------------------------------
    readonly property string fontUi:   "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"

    // ---- sizes (logical px, 1x) --------------------------------------
    readonly property int barHeight: 36
    readonly property int barPadding: 8
    readonly property int hitMin: 26

    readonly property int radiusPill: 9
    readonly property int radiusWorkspace: 6
    readonly property int radiusTimer: 11
    readonly property int radiusBadge: 5
    readonly property int radiusButton: 8
    readonly property int radiusSmall: 7
    readonly property int radiusCard: 12
    readonly property int radiusRow: 9
    readonly property int radiusPopover: 14
    readonly property int radiusPanel: 16

    readonly property int iconSize: 15
    readonly property int popoverWidth: 340
    readonly property int panelWidth: 400
    readonly property int panelTop: 46
    readonly property int panelRight: 12
    readonly property int popoverGap: 6          // bar -> popover
    readonly property int panelBottomGap: 58     // panel max height = screen - this
    readonly property int shadowOffset: 24
    readonly property int shadowBlur: 60

    // ---- helpers ------------------------------------------------------
    // Text color/bg with alpha, e.g. the focus-timer pill background.
    function tint(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    // Hover state: +4% lightness on the element's background. Elements
    // with a transparent background pass the color they sit on.
    function hover(c) {
        const l = Math.min(1, c.hslLightness + 0.04)
        return Qt.hsla(c.hslHue < 0 ? 0 : c.hslHue, c.hslSaturation, l, c.a)
    }
    // Inter/JetBrains sizes in the spec are CSS px; Qt wants points (96 dpi).
    function pt(px) { return px * 0.75 }
}
