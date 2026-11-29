pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Screen brightness via brightnessctl. Hidden in the UI if unavailable.
Singleton {
    id: root

    property real level: 0
    property bool available: false

    function refresh() {
        if (!getter.running) getter.running = true;
    }

    function set(v) {
        level = Math.max(0.01, Math.min(1, v));
        Quickshell.execDetached(["brightnessctl", "set", Math.round(level * 100) + "%"]);
    }

    Process {
        id: getter
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(",");
                if (p.length >= 4) {
                    root.available = true;
                    root.level = parseInt(p[3]) / 100;
                }
            }
        }
    }

    Connections {
        target: UiState
        function onQuickOpenChanged() {
            if (UiState.quickOpen) root.refresh();
        }
    }

    Component.onCompleted: refresh()
}
