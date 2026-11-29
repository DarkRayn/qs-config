pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var all: []
    property var barLeft: []
    property var barRight: []
    property var desktop: []

    readonly property string pluginDir: Qt.resolvedUrl("../plugins").toString().replace(/^file:\/\//, "")

    function reload(): void {
        scanner.running = true;
    }

    function entryUrl(plugin, field): url {
        if (!plugin || !plugin[field]) return "";
        return Qt.resolvedUrl("../plugins/" + plugin.id + "/" + plugin[field]);
    }

    function findById(pluginId) {
        for (let i = 0; i < root.all.length; i++) {
            if (root.all[i].id === pluginId) return root.all[i];
        }
        return null;
    }

    Process {
        id: scanner
        command: ["sh", "-c", "jq -s . " + JSON.stringify(root.pluginDir) + "/*/manifest.json 2>/dev/null || echo []"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(this.text || "[]").filter(p => p && p.enabled !== false);
                    root.all = list;
                    root.barLeft = list.filter(p => p.slot === "barLeft" && p.barEntry);
                    root.barRight = list.filter(p => p.slot === "barRight" && p.barEntry);
                    root.desktop = list.filter(p => p.desktopEntry);
                    console.log("Plugins loaded:", list.length);
                } catch (e) {
                    console.warn("Plugins: failed to parse manifests:", e, this.text);
                }
            }
        }
    }
}
