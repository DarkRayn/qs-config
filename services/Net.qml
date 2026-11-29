pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Connection name and wifi radio state via NetworkManager (nmcli).
Singleton {
    id: root

    property bool online: false
    property bool wifiOn: false
    property string label: "--"

    function parse(t) {
        const s = t.trim();
        if (!s) {
            online = false;
            label = "OFFLINE";
            return;
        }
        const parts = s.split(":");
        online = true;
        if (parts[0] === "ethernet") {
            label = "ETH";
        } else {
            const name = parts.slice(2).join(":");
            label = name.length > 12 ? name.slice(0, 12) : name;
        }
    }

    function refresh() {
        if (!proc.running) proc.running = true;
        if (!wifiProc.running) wifiProc.running = true;
    }

    function toggleWifi() {
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiOn ? "off" : "on"]);
        wifiOn = !wifiOn;
        recheck.restart();
    }

    Process {
        id: proc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE,CONNECTION device 2>/dev/null | grep ':connected:' | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Process {
        id: wifiProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiOn = text.trim() === "enabled"
        }
    }

    Timer { id: recheck; interval: 1500; onTriggered: root.refresh() }

    Timer {
        interval: 8000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
