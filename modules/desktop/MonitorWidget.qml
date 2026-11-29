import QtQuick
import "../../theme"
import "../../services"
import "../../components"

Panel {
    title: "MONITOR"
    tint: Theme.periwinkle

    Column {
        width: parent.width
        spacing: 8

        MonRow {
            width: parent.width
            name: "CPU"
            tint: Theme.cyan
            values: SysStats.cpuHist
            current: SysStats.cpu
        }
        MonRow {
            width: parent.width
            name: "MEM"
            tint: Theme.periwinkle
            values: SysStats.memHist
            current: SysStats.mem
        }
    }
}
