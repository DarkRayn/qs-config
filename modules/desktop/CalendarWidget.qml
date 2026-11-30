import Quickshell
import QtQuick
import "../../theme"
import "../../services"
import "../../components"

Panel {
    id: root
    title: "CAL"
    tint: Theme.magenta

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property var now: clock.date
    readonly property int offset: new Date(now.getFullYear(), now.getMonth(), 1).getDay()
    readonly property int days: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()

    Column {
        width: parent.width
        spacing: 4

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDateTime(root.now, "hh:mm")
            color: Theme.cyan
            font.family: Theme.pixel
            font.pixelSize: 26
        }
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDateTime(root.now, "MMMM yyyy").toUpperCase()
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: 11
        }
        Text {
            width: parent.width
            visible: Weather.ready
            horizontalAlignment: Text.AlignHCenter
            text: Weather.glyph + "  " + Weather.temp + "\u00b0" + Weather.unit + "  " + Weather.label
            color: Theme.periwinkle
            font.family: Theme.mono
            font.pixelSize: 11
        }
        Text {
            width: parent.width
            visible: Weather.ready
            horizontalAlignment: Text.AlignHCenter
            text: "H " + Weather.high + "\u00b0   L " + Weather.low + "\u00b0"
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: 11
            bottomPadding: 6
        }

        Grid {
            anchors.horizontalCenter: parent.horizontalCenter
            columns: 7

            Repeater {
                model: 7 + root.offset + root.days

                Item {
                    id: cell
                    required property int index
                    readonly property bool header: index < 7
                    readonly property int day: index - 7 - root.offset + 1
                    readonly property bool today: !header && day === root.now.getDate()

                    width: 26
                    height: 22

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: 6
                        color: Theme.magenta
                        visible: cell.today
                    }
                    Text {
                        anchors.centerIn: parent
                        text: cell.header ? "SMTWTFS"[cell.index] : (cell.day >= 1 ? String(cell.day) : "")
                        color: cell.header ? Theme.muted : (cell.today ? Theme.onAccent : Theme.fg)
                        font.family: Theme.mono
                        font.pixelSize: 11
                        font.bold: cell.today
                    }
                }
            }
        }
    }
}
