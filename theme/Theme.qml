pragma Singleton
import QtQuick

// One file for the whole look. Edit here, everything else follows.
QtObject {
    // Surfaces
    readonly property color bg: "#070b17"
    readonly property color panel: "#0b1426"
    readonly property color glass: Qt.rgba(0.027, 0.051, 0.11, 0.8)
    readonly property color panelGlass: Qt.rgba(0.039, 0.071, 0.141, 0.72)
    readonly property color popupGlass: Qt.rgba(0.027, 0.047, 0.098, 0.94)
    readonly property color line: "#1f3355"
    readonly property color dim: "#1c2a44"

    // Accents
    readonly property color cyan: "#3fd8d0"
    readonly property color magenta: "#ff2fd6"
    readonly property color periwinkle: "#89b4fa"
    readonly property color violet: "#b266ff"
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

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }
}
