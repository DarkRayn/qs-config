import QtQuick
import QtQuick.Layouts
import "../../theme"

// One row in the power dropdown. Destructive actions need a second click.
Rectangle {
    id: root

    property string glyph: ""
    property string label: ""
    property string hint: ""
    property color tint: Theme.cyan
    property bool needsConfirm: false
    property bool armed: false
    signal activated

    function trigger() {
        if (needsConfirm && !armed) {
            armed = true;
            disarm.restart();
            return;
        }
        armed = false;
        activated();
    }

    Layout.fillWidth: true
    implicitHeight: 42
    radius: 9
    color: (mouse.containsMouse || armed) ? Theme.alpha(tint, 0.18) : "transparent"
    border.width: armed ? 1 : 0
    border.color: tint

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = false
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 12

        Text {
            Layout.preferredWidth: 22
            text: root.glyph
            color: root.tint
            font.family: Theme.mono
            font.pixelSize: 16
        }
        Text {
            Layout.fillWidth: true
            text: root.armed ? "CONFIRM?" : root.label
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: Theme.fontSize
            font.bold: true
            font.letterSpacing: 1
        }
        Text {
            text: root.hint
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.trigger()
    }
}
