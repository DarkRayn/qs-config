import QtQuick
import "../theme"

// Toggle chip: filled when on.
Rectangle {
    id: root
    property string label: ""
    property bool on: false
    property color tint: Theme.cyan
    signal toggled

    implicitWidth: text.implicitWidth + 24
    implicitHeight: 24
    radius: 12
    color: on ? tint : "transparent"
    border.width: on ? 0 : 1
    border.color: Theme.line

    Text {
        id: text
        anchors.centerIn: parent
        text: root.label
        color: root.on ? Theme.onAccent : Theme.muted
        font.family: Theme.mono
        font.pixelSize: 11
        font.bold: root.on
        font.letterSpacing: 1
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled()
    }
}
