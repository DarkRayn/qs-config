pragma Singleton
import QtQuick
import "." as ThemeModule

// One file for the whole look. Accents and surface tints follow the wallpaper
// via Palette.qml; everything else is fixed here.
QtObject {
    function mix(a, b, k) {
        return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1);
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // Accents (wallpaper-driven)
    readonly property color cyan: ThemeModule.Palette.accent1
    readonly property color magenta: ThemeModule.Palette.accent2
    readonly property color periwinkle: ThemeModule.Palette.accent3
    readonly property color violet: ThemeModule.Palette.accent4

    // Surfaces (tinted by the wallpaper)
    readonly property color bg: ThemeModule.Palette.bg
    readonly property color panel: ThemeModule.Palette.panel
    readonly property color glass: alpha(mix(bg, panel, 0.35), 0.8)
    readonly property color panelGlass: alpha(mix(bg, panel, 0.8), 0.72)
    readonly property color popupGlass: alpha(mix(bg, panel, 0.15), 0.94)
    readonly property color line: mix(panel, periwinkle, 0.19)
    readonly property color dim: mix(panel, periwinkle, 0.14)

    // Status colours (fixed)
    readonly property color green: "#7ee787"
    readonly property color red: "#ff4d6d"

    // Text
    readonly property color fg: "#d6e4f5"
    readonly property color muted: "#8ea3c0"
    readonly property color onAccent: "#04121a"

    // Fonts
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property string pixel: "Silkscreen"
    readonly property int fontSize: 12

    // Geometry
    readonly property int barHeight: 36
    readonly property int dockHeight: 64
    readonly property int gap: 8
    readonly property int gapOuter: 12
    readonly property int radius: 12
    // Top offset for popups/desktop widgets so they sit below the bar
    readonly property int popupTop: barHeight + gap * 2
    readonly property int dockReserve: dockHeight + gap * 2
}
