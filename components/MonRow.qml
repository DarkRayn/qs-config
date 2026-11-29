import QtQuick
import QtQuick.Layouts
import "../theme"

// NAME  ~~~sparkline~~~  42%
RowLayout {
    id: root
    property string name: ""
    property color tint: Theme.cyan
    property var values: []
    property real current: 0

    spacing: 10

    Text {
        Layout.preferredWidth: 36
        text: root.name
        color: Theme.muted
        font.family: Theme.mono
        font.pixelSize: 11
        font.letterSpacing: 1
    }
    Sparkline {
        Layout.fillWidth: true
        Layout.preferredHeight: 34
        values: root.values
        tint: root.tint
    }
    Text {
        Layout.preferredWidth: 40
        horizontalAlignment: Text.AlignRight
        text: Math.round(root.current * 100) + "%"
        color: root.tint
        font.family: Theme.mono
        font.pixelSize: Theme.fontSize
    }
}
