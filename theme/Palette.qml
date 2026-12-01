pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Wallpaper state and the colour palette derived from it.
// Theme.qml reads accent1..4, bg and panel from here, so changing the
// wallpaper re-colours the whole shell. Needs ImageMagick (magick).
Singleton {
    id: root

    // Wallpaper on screen (may be a live preview) and the saved choice
    property string path: ""
    property string committedPath: ""

    // Active palette. Defaults match the stock theme.
    property color accent1: "#3fd8d0"
    property color accent2: "#ff2fd6"
    property color accent3: "#89b4fa"
    property color accent4: "#b266ff"
    property color bg: "#070b17"
    property color panel: "#0b1426"

    // Colours fade between palettes, but not while the saved one loads at login
    property bool animate: false
    Behavior on accent1 { enabled: root.animate; ColorAnimation { duration: 450 } }
    Behavior on accent2 { enabled: root.animate; ColorAnimation { duration: 450 } }
    Behavior on accent3 { enabled: root.animate; ColorAnimation { duration: 450 } }
    Behavior on accent4 { enabled: root.animate; ColorAnimation { duration: 450 } }
    Behavior on bg { enabled: root.animate; ColorAnimation { duration: 450 } }
    Behavior on panel { enabled: root.animate; ColorAnimation { duration: 450 } }

    readonly property var defaults: ({
        a1: "#3fd8d0", a2: "#ff2fd6", a3: "#89b4fa", a4: "#b266ff",
        bg: "#070b17", panel: "#0b1426"
    })

    property var cache: ({})
    property string analyzing: ""
    property string queued: ""
    readonly property string statePath: Quickshell.env("HOME") + "/.local/state/qs-config/wallpaper.json"

    function apply(p) {
        accent1 = p.a1;
        accent2 = p.a2;
        accent3 = p.a3;
        accent4 = p.a4;
        bg = p.bg;
        panel = p.panel;
    }

    // Show a wallpaper (and its colours) without saving it
    function preview(p) {
        path = p;
        if (cache[p]) apply(cache[p]);
        else request(p);
    }

    function cancelPreview() {
        path = committedPath;
        apply(committedPath && cache[committedPath] ? cache[committedPath] : defaults);
    }

    function commit(p) {
        committedPath = p;
        path = p;
        if (cache[p]) {
            apply(cache[p]);
            save();
        } else {
            request(p);
        }
    }

    // Back to Hyprland's own wallpaper and the stock colours
    function reset() {
        committedPath = "";
        path = "";
        apply(defaults);
        save();
    }

    function request(p) {
        if (cache[p]) return;
        if (proc.running) {
            queued = p;
            return;
        }
        analyzing = p;
        proc.running = true;
    }

    function onAnalyzed(text) {
        const done = analyzing;
        analyzing = "";
        if (done && text.length > 0) {
            const pal = buildPalette(text);
            const c = Object.assign({}, cache);
            c[done] = pal;
            cache = c;
            if (done === path) apply(pal);
            if (done === committedPath) save();
        }
        if (queued) {
            const q = queued;
            queued = "";
            request(q);
        }
    }

    function save() {
        const state = { path: committedPath, palette: cache[committedPath] || null };
        Quickshell.execDetached([
            "sh", "-c",
            'mkdir -p "$(dirname "$2")" && printf %s "$1" > "$2"',
            "sh", JSON.stringify(state), statePath
        ]);
    }

    function restore(text) {
        try {
            const s = JSON.parse(text);
            if (!s.path) return;
            committedPath = s.path;
            path = s.path;
            if (s.palette) {
                const c = {};
                c[s.path] = s.palette;
                cache = c;
                apply(s.palette);
            } else {
                request(s.path);
            }
        } catch (e) {
            console.log("wallpaper: could not read saved state");
        }
    }

    Process {
        id: proc
        command: ["sh", "-c", 'magick "$1[0]" -resize 64x64! -type TrueColor -depth 8 txt:-', "sh", root.analyzing]
        stdout: StdioCollector {
            onStreamFinished: root.onAnalyzed(text)
        }
    }

    FileView {
        path: root.statePath
        onLoaded: root.restore(text())
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: root.animate = true
    }

    // ---- palette maths ----
    function rgb2hsv(r, g, b) {
        r /= 255; g /= 255; b /= 255;
        const mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
        let h = 0;
        if (d > 0) {
            if (mx === r) h = ((g - b) / d) % 6;
            else if (mx === g) h = (b - r) / d + 2;
            else h = (r - g) / d + 4;
            h *= 60;
            if (h < 0) h += 360;
        }
        return [h, mx === 0 ? 0 : d / mx, mx];
    }

    function hsv2rgb(h, s, v) {
        const c = v * s;
        const x = c * (1 - Math.abs((h / 60) % 2 - 1));
        const m = v - c;
        let r = 0, g = 0, b = 0;
        if (h < 60) { r = c; g = x; }
        else if (h < 120) { r = x; g = c; }
        else if (h < 180) { g = c; b = x; }
        else if (h < 240) { g = x; b = c; }
        else if (h < 300) { r = x; b = c; }
        else { r = c; b = x; }
        return [r + m, g + m, b + m];
    }

    function hex(rgb) {
        return "#" + rgb.map(v => Math.round(Math.max(0, Math.min(1, v)) * 255).toString(16).padStart(2, "0")).join("");
    }

    function hueDist(a, b) {
        const d = Math.abs(a - b) % 360;
        return d > 180 ? 360 - d : d;
    }

    // text: ImageMagick "txt:" output of a small thumbnail
    function buildPalette(text) {
        const re = /\((\d+),(\d+),(\d+)/g;
        const B = 12;
        const buckets = [];
        for (let i = 0; i < B; i++) buckets.push({ w: 0, r: 0, g: 0, b: 0 });
        let dr = 0, dg = 0, db = 0, dn = 0;
        let m;
        while ((m = re.exec(text)) !== null) {
            const r = +m[1], g = +m[2], b = +m[3];
            const hsv = rgb2hsv(r, g, b);
            if (hsv[2] < 0.4) { dr += r; dg += g; db += b; dn++; }
            if (hsv[1] < 0.25 || hsv[2] < 0.25) continue;
            const w = hsv[1] * hsv[1] * hsv[2];
            const k = Math.floor(hsv[0] / 30) % B;
            buckets[k].w += w;
            buckets[k].r += r * w;
            buckets[k].g += g * w;
            buckets[k].b += b * w;
        }

        const order = [];
        for (let i = 0; i < B; i++) if (buckets[i].w > 0) order.push(i);
        order.sort((a, b) => buckets[b].w - buckets[a].w);

        const picked = [];
        for (const i of order) {
            const bk = buckets[i];
            const hsv = rgb2hsv(bk.r / bk.w, bk.g / bk.w, bk.b / bk.w);
            if (picked.every(p => hueDist(p.h, hsv[0]) >= 30))
                picked.push({ h: hsv[0], s: hsv[1], v: hsv[2] });
            if (picked.length === 4) break;
        }
        // Grayscale or nearly colourless image: keep the stock palette
        if (picked.length === 0) {
            return { a1: "#3fd8d0", a2: "#ff2fd6", a3: "#89b4fa", a4: "#b266ff", bg: "#070b17", panel: "#0b1426" };
        }
        // Fewer than four distinct hues: fill the gaps with neighbours of the ones found
        const found = picked.length;
        for (let k = found; k < 4; k++) {
            const base = picked[(k - found) % found];
            const off = k % 2 ? 25 : -25;
            picked.push({ h: (base.h + off + 360) % 360, s: base.s, v: base.v });
        }

        const accents = picked.map(p => hex(hsv2rgb(p.h, Math.max(0.55, Math.min(1, p.s)), Math.max(0.85, p.v))));

        let bgH = picked[0].h, bgS = 0.5;
        if (dn > 0) {
            const d = rgb2hsv(dr / dn, dg / dn, db / dn);
            if (d[1] > 0.15) { bgH = d[0]; bgS = Math.min(0.65, Math.max(0.35, d[1])); }
        }
        return {
            a1: accents[0], a2: accents[1], a3: accents[2], a4: accents[3],
            bg: hex(hsv2rgb(bgH, bgS, 0.06)),
            panel: hex(hsv2rgb(bgH, bgS, 0.12))
        };
    }

}
