import QtQuick
import "../theme"
import "../services"

// Small weather readout for the bar: icon + temperature.
Row {
    spacing: 6
    visible: Weather.ready

    Text {
        text: Weather.glyph
        color: Theme.periwinkle
        font.family: Theme.mono
        font.pixelSize: 15
    }
    Text {
        text: Weather.temp + "\u00b0" + Weather.unit
        color: Theme.fg
        font.family: Theme.mono
        font.pixelSize: Theme.fontSize
    }
}
