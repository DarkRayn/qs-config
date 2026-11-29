import QtQuick
import "../theme"

// Line graph of values in 0..1; newest value on the right.
Canvas {
    id: root
    property var values: []
    property color tint: Theme.cyan
    property int capacity: 60

    onValuesChanged: requestPaint()
    onTintChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        const v = values;
        if (!v || v.length < 2) return;
        const step = width / (capacity - 1);
        const x = i => width - (v.length - 1 - i) * step;
        const y = val => height - 2 - Math.max(0, Math.min(1, val)) * (height - 4);

        ctx.beginPath();
        ctx.moveTo(x(0), height);
        for (let i = 0; i < v.length; i++) ctx.lineTo(x(i), y(v[i]));
        ctx.lineTo(x(v.length - 1), height);
        ctx.closePath();
        ctx.fillStyle = Qt.rgba(tint.r, tint.g, tint.b, 0.15);
        ctx.fill();

        ctx.beginPath();
        ctx.moveTo(x(0), y(v[0]));
        for (let i = 1; i < v.length; i++) ctx.lineTo(x(i), y(v[i]));
        ctx.strokeStyle = tint;
        ctx.lineWidth = 1.6;
        ctx.stroke();
    }
}
