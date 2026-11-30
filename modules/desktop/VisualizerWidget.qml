import QtQuick
import "../../theme"
import "../../services"
import "../../components"

// Winamp-style segmented spectrum: square blocks, LED-grid background,
// and peak blocks that hold briefly then fall.
Panel {
    id: root
    title: "CAVA"
    tint: Theme.magenta

    readonly property int count: 64      // keep in sync with bars in config/cava.conf
    readonly property int blockH: 5
    readonly property int blockGap: 2
    readonly property int colGap: 4
    readonly property int peakHold: 10   // frames before a peak starts to fall
    readonly property real peakFall: 0.03

    property var peaks: []
    property var holds: []

    function mix(a, b, k) {
        return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1);
    }

    // cyan at the bottom, periwinkle in the middle, magenta at the top
    function segColor(t) {
        return t <= 0.5 ? mix(Theme.cyan, Theme.periwinkle, t * 2)
                        : mix(Theme.periwinkle, Theme.magenta, (t - 0.5) * 2);
    }

    Connections {
        target: Cava
        function onBarsChanged() {
            const bars = Cava.bars;
            const p = root.peaks.slice();
            const h = root.holds.slice();
            for (let i = 0; i < root.count; i++) {
                const v = bars[i] ?? 0;
                const cur = p[i] ?? 0;
                if (v >= cur) {
                    p[i] = v;
                    h[i] = root.peakHold;
                } else if ((h[i] ?? 0) > 0) {
                    h[i] = h[i] - 1;
                    p[i] = cur;
                } else {
                    p[i] = Math.max(0, cur - root.peakFall);
                    h[i] = 0;
                }
            }
            root.peaks = p;
            root.holds = h;
            canvas.requestPaint();
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            const pitch = root.blockH + root.blockGap;
            const segs = Math.max(2, Math.floor((height + root.blockGap) / pitch));
            const colW = (width - root.colGap * (root.count - 1)) / root.count;
            const w = Math.floor(colW);
            const bars = Cava.bars;

            for (let c = 0; c < root.count; c++) {
                const x = Math.round(c * (colW + root.colGap));
                const v = Math.max(0, Math.min(1, bars[c] ?? 0));
                const lvl = Math.max(1, Math.round(v * segs));
                const pk = Math.min(segs - 1, Math.round((root.peaks[c] ?? 0) * segs));

                for (let s = 0; s < segs; s++) {
                    const y = height - (s + 1) * pitch + root.blockGap;
                    const col = root.segColor(s / (segs - 1));

                    if (s < lvl) {
                        ctx.fillStyle = Qt.rgba(col.r, col.g, col.b, 0.16);
                        ctx.fillRect(x - 2, y - 2, w + 4, root.blockH + 4);
                        ctx.fillStyle = col;
                        ctx.fillRect(x, y, w, root.blockH);
                    } else if (s === pk && pk >= lvl) {
                        const light = root.mix(col, Qt.rgba(1, 1, 1, 1), 0.45);
                        ctx.fillStyle = Qt.rgba(light.r, light.g, light.b, 0.2);
                        ctx.fillRect(x - 2, y - 2, w + 4, root.blockH + 4);
                        ctx.fillStyle = light;
                        ctx.fillRect(x, y, w, root.blockH);
                    } else {
                        ctx.fillStyle = Qt.rgba(0.56, 0.64, 0.75, 0.09);
                        ctx.fillRect(x, y, w, root.blockH);
                    }
                }
            }
        }
    }
}
