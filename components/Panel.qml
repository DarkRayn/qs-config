import QtQuick
import QtQuick.Shapes
import "../theme"

// Glass panel with a slanted title tab and corner brackets.
// Children go in the body area below the tab.
Rectangle {
    id: root

    property string title: ""
    property color tint: Theme.cyan
    default property alias content: body.data

    radius: 10
    color: Theme.panelGlass
    border.width: 1
    border.color: Theme.alpha(tint, 0.53)

    Item {
        id: body
        anchors.fill: parent
        anchors.margins: 16
        anchors.topMargin: 34
    }

    Item {
        id: tab
        width: tabText.implicitWidth + 36
        height: 20

        Shape {
            anchors.fill: parent
            layer.enabled: true
            layer.samples: 4
            ShapePath {
                fillColor: root.tint
                strokeColor: "transparent"
                startX: 0
                startY: 10
                PathArc { x: 10; y: 0; radiusX: 10; radiusY: 10 }
                PathLine { x: tab.width; y: 0 }
                PathLine { x: tab.width - 12; y: 20 }
                PathLine { x: 0; y: 20 }
                PathLine { x: 0; y: 10 }
            }
        }

        Text {
            id: tabText
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            color: Theme.onAccent
            font.family: Theme.mono
            font.pixelSize: 11
            font.bold: true
            font.letterSpacing: 1
        }
    }

    Bracket { rightSide: true; tint: root.tint; x: root.width - 15; y: 6 }
    Bracket { bottomSide: true; tint: root.tint; x: 6; y: root.height - 15 }
    Bracket { rightSide: true; bottomSide: true; tint: root.tint; x: root.width - 15; y: root.height - 15 }
}
