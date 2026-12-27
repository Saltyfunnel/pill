import QtQuick
import "../Common"

// Border trace: two accent lines start at the top centre, run round the
// edge of the pill and meet at the bottom. Same interface as before:
// set `target`, call burst().
Canvas {
    id: fx
    property Item target
    property real t: 0                       // animation clock
    readonly property real tail: 0.45        // trail length (fraction of half the edge)
    readonly property int duration: 700      // ms

    x: target ? target.x : 0
    y: target ? target.y : 0
    width: target ? target.width : 0
    height: target ? target.height : 0
    visible: anim.running

    function burst() { anim.restart() }

    NumberAnimation {
        id: anim
        target: fx; property: "t"
        from: 0; to: 1 + fx.tail
        duration: fx.duration
        easing.type: Easing.InOutSine
    }
    onTChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        if (!target || width < 4 || height < 4) return

        // Line sits 1px inside the edge of the pill.
        const m = 1
        const r = Math.max(0, Math.min(target.radius, width / 2, height / 2) - m)
        const cx = width / 2, right = width - m, bottom = height - m
        const flat = Math.max(0, right - r - cx)        // top and bottom straights
        const arc = Math.PI / 2 * r                     // one corner
        const side = Math.max(0, height - 2 * m - 2 * r)
        const total = 2 * flat + 2 * arc + side

        // Point at distance s along the right half, top centre to bottom centre.
        function point(s) {
            if (s <= flat) return [cx + s, m]
            s -= flat
            if (s <= arc && r > 0) {
                const a = s / r
                return [right - r + r * Math.sin(a), m + r - r * Math.cos(a)]
            }
            s -= arc
            if (s <= side) return [right, m + r + s]
            s -= side
            if (s <= arc && r > 0) {
                const a = s / r
                return [right - r + r * Math.cos(a), bottom - r + r * Math.sin(a)]
            }
            s -= arc
            return [right - r - s, bottom]
        }

        const head = Math.min(1, t) * total
        const start = Math.max(0, t - tail) * total
        if (head - start < 0.5) return

        ctx.lineWidth = 2
        ctx.lineCap = "round"
        ctx.strokeStyle = Theme.fill
        const steps = Math.ceil((head - start) / 3)

        // Draw the right half, then its mirror image on the left.
        for (const mirror of [false, true]) {
            ctx.beginPath()
            for (let i = 0; i <= steps; i++) {
                const p = point(start + (head - start) * i / steps)
                const px = mirror ? width - p[0] : p[0]
                if (i === 0) ctx.moveTo(px, p[1])
                else ctx.lineTo(px, p[1])
            }
            ctx.stroke()
        }
    }
}
