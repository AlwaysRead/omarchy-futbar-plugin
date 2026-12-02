import QtQuick

// Font-independent match event icons.
Canvas {
  id: pitchIcon
  property string kind: "goal"
  property color iconColor: "#ffffff"

  width: 11
  height: 11
  onKindChanged: requestPaint()
  onIconColorChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  onPaint: {
    var ctx = getContext("2d")
    ctx.reset()
    var w = width
    var h = height
    if (w <= 2 || h <= 2) return

    ctx.strokeStyle = iconColor.toString()
    ctx.fillStyle = iconColor.toString()
    ctx.lineCap = "round"
    ctx.lineJoin = "round"

    if (kind === "yellow" || kind === "red") {
      ctx.fillStyle = kind === "red" ? "#fb7185" : "#facc15"
      ctx.fillRect(w * 0.24, h * 0.12, w * 0.52, h * 0.76)
      return
    }
    if (kind === "subIn" || kind === "subOut") {
      ctx.lineWidth = Math.max(1.5, w * 0.13)
      var up = kind === "subIn"
      var tip = up ? h * 0.18 : h * 0.82
      var tail = up ? h * 0.82 : h * 0.18
      var shoulder = up ? h * 0.43 : h * 0.57
      ctx.beginPath()
      ctx.moveTo(w * 0.5, tail)
      ctx.lineTo(w * 0.5, tip)
      ctx.moveTo(w * 0.22, shoulder)
      ctx.lineTo(w * 0.5, tip)
      ctx.lineTo(w * 0.78, shoulder)
      ctx.stroke()
      return
    }

    if (kind === "assist") {
      // Side-profile football boot silhouette
      ctx.beginPath()
      ctx.moveTo(w * 0.18, h * 0.24)
      ctx.lineTo(w * 0.42, h * 0.24)
      ctx.lineTo(w * 0.46, h * 0.48)
      ctx.quadraticCurveTo(w * 0.72, h * 0.50, w * 0.88, h * 0.64)
      ctx.quadraticCurveTo(w * 0.90, h * 0.74, w * 0.82, h * 0.74)
      ctx.lineTo(w * 0.16, h * 0.74)
      ctx.closePath()
      ctx.fill()

      // Sole studs
      ctx.lineWidth = Math.max(1.1, w * 0.10)
      var studXs = [0.22, 0.48, 0.74]
      for (var i = 0; i < studXs.length; i++) {
        ctx.beginPath()
        ctx.moveTo(w * studXs[i], h * 0.74)
        ctx.lineTo(w * studXs[i], h * 0.87)
        ctx.stroke()
      }
      return
    }

    // Classic soccer ball (outer ring + center pentagon + radiating spokes)
    var cx = w / 2
    var cy = h / 2
    var r = Math.min(w, h) * 0.41
    ctx.lineWidth = Math.max(1.0, w * 0.095)
    ctx.beginPath()
    ctx.arc(cx, cy, r, 0, Math.PI * 2)
    ctx.stroke()

    var pr = r * 0.42
    ctx.beginPath()
    for (var p = 0; p < 5; p++) {
      var a = -Math.PI / 2 + (p * Math.PI * 2) / 5
      var px = cx + Math.cos(a) * pr
      var py = cy + Math.sin(a) * pr
      if (p === 0) ctx.moveTo(px, py)
      else ctx.lineTo(px, py)
    }
    ctx.closePath()
    ctx.fill()

    for (var s = 0; s < 5; s++) {
      var sa = -Math.PI / 2 + (s * Math.PI * 2) / 5
      ctx.beginPath()
      ctx.moveTo(cx + Math.cos(sa) * pr, cy + Math.sin(sa) * pr)
      ctx.lineTo(cx + Math.cos(sa) * r, cy + Math.sin(sa) * r)
      ctx.stroke()
    }
  }
}
