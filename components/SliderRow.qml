import QtQuick
import QtQuick.Layouts
import "../theme"

// LABEL ====o----  42
RowLayout {
    id: root
    property string label: ""
    property real value: 0
    property color tint: Theme.cyan
    signal moved(real v)

    spacing: 10

    Text {
        Layout.preferredWidth: 36
        text: root.label
        color: Theme.muted
        font.family: Theme.mono
        font.pixelSize: 11
        font.letterSpacing: 1
    }
    Slider {
        Layout.fillWidth: true
        value: root.value
        tint: root.tint
        onMoved: v => root.moved(v)
    }
    Text {
        Layout.preferredWidth: 32
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.value * 100)
        color: Theme.fg
        font.family: Theme.mono
        font.pixelSize: Theme.fontSize
    }
}
