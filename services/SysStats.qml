pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// CPU and memory usage as 0..1, polled from /proc, plus short histories.
Singleton {
    id: root

    property real cpu: 0
    property real mem: 0
    property var cpuHist: []
    property var memHist: []
    property real prevTotal: 0
    property real prevIdle: 0

    function push(arr, v) {
        const a = arr.slice(-59);
        a.push(v);
        return a;
    }

    function parseStat(t) {
        const f = t.split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
        if (f.length < 5) return;
        const idle = f[3] + (f[4] || 0);
        const total = f.slice(0, 8).reduce((a, b) => a + b, 0);
        if (prevTotal > 0 && total > prevTotal)
            cpu = Math.max(0, Math.min(1, 1 - (idle - prevIdle) / (total - prevTotal)));
        prevTotal = total;
        prevIdle = idle;
    }

    function parseMem(t) {
        const get = k => {
            const m = t.match(new RegExp(k + ":\\s+(\\d+)"));
            return m ? Number(m[1]) : 0;
        };
        const total = get("MemTotal");
        if (total > 0) mem = 1 - get("MemAvailable") / total;
    }

    FileView { id: statFile; path: "/proc/stat" }
    FileView { id: memFile; path: "/proc/meminfo" }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statFile.reload();
            root.parseStat(statFile.text());
            memFile.reload();
            root.parseMem(memFile.text());
            root.cpuHist = root.push(root.cpuHist, root.cpu);
            root.memHist = root.push(root.memHist, root.mem);
        }
    }
}
