import QtQuick
import QtQuick.Layouts
import "../theme"

// Labeled segmented meter, e.g.  CPU ▮▮▯▯▯ 32%
Item {
    id: root

    property string label: ""
    property string value: ""
    property real level: 0
    property color tint: Theme.cyan
    property int segments: 5

    signal clicked
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        spacing: 6

        Text {
            text: root.label
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: 10
            font.letterSpacing: 1
        }

        Row {
            spacing: 2
            Repeater {
                model: root.segments
                Rectangle {
                    required property int index
                    width: 4
                    height: 10
                    radius: 1
                    color: index < Math.round(root.level * root.segments) ? root.tint : Theme.dim
                }
            }
        }

        Text {
            text: root.value
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: Theme.fontSize
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y)
    }
}
