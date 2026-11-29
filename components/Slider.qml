import QtQuick
import "../theme"

// Simple horizontal slider, value 0..1. Emits moved(v) while dragging.
Item {
    id: root
    property real value: 0
    property color tint: Theme.cyan
    signal moved(real v)

    implicitHeight: 14

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Theme.dim

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            radius: 3
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: root.tint }
                GradientStop { position: 1; color: Theme.periwinkle }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        function set(x) {
            root.moved(Math.max(0, Math.min(1, x / width)));
        }
        onPressed: m => set(m.x)
        onPositionChanged: m => {
            if (pressed) set(m.x);
        }
    }
}
