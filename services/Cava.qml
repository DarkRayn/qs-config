pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Audio spectrum from cava (raw ascii output, see config/cava.conf).
Singleton {
    id: root

    property var bars: []

    Process {
        running: true
        command: ["cava", "-p", Quickshell.shellPath("config/cava.conf")]
        stdout: SplitParser {
            onRead: line => root.bars = line.split(";").filter(s => s.length).map(s => Number(s) / 100)
        }
    }
}
