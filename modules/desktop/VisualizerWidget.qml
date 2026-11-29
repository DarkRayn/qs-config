import QtQuick
import "../../theme"
import "../../services"
import "../../components"

Panel {
    id: root
    title: "CAVA"
    tint: Theme.magenta

    readonly property int count: 48

    Item {
        id: area
        anchors.fill: parent
        readonly property real gapW: 6
        readonly property real barW: (width - gapW * (root.count - 1)) / root.count

        Repeater {
            model: root.count
            Rectangle {
                required property int index
                x: index * (area.barW + area.gapW)
                width: area.barW
                anchors.bottom: parent.bottom
                height: Math.max(3, (Cava.bars[index] ?? 0) * area.height)
                radius: 3
                gradient: Gradient {
                    GradientStop { position: 0; color: Theme.magenta }
                    GradientStop { position: 0.45; color: Theme.periwinkle }
                    GradientStop { position: 1; color: Theme.cyan }
                }
            }
        }
    }
}
