import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../services"

Rectangle {
    readonly property bool isOpen: UiState.activePlugin === "ollama"
    readonly property color activeColor: Ollama.busy ? Theme.green : Theme.magenta

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 24
    width: implicitWidth
    height: implicitHeight
    radius: 8
    color: Theme.alpha(activeColor, (isOpen || Ollama.busy) ? 0.28 : 0.13)
    border.width: 1
    border.color: Theme.alpha(activeColor, isOpen ? 0.8 : 0.35)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: "\uf0e7"
            color: activeColor
            font.family: Theme.mono
            font.pixelSize: 12
        }
        Text {
            text: Ollama.busy ? "RUN" : "LLM"
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: 11
            font.bold: true
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: UiState.togglePlugin("ollama")
    }
}
