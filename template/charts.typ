// Figures redrawn by hand instead of low-resolution scans. All curves are computed.
#import "figures.typ": *

#let grid-grey = rgb("#aebccb")
#let sig = (paint: navy, thickness: 1.9pt, join: "round", cap: "round")
#let harm = (paint: accent, thickness: 1.2pt)

#let lab(x, y, body, size: 10pt, fill: ink, w: 200pt, al: center) = place(top + left,
  dx: x - (if al == center { w / 2 } else if al == right { w } else { 0pt }), dy: y,
  box(width: w, align(al, text(font: ff-sans, weight: 600, size: size, fill: fill, top-edge: "cap-height", bottom-edge: "baseline", hyphenate: false, body))))

#let poly(pts, stroke, fill: none) = place(top + left, curve(stroke: stroke, fill: fill,
  curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))

#let plot(f, x0, x1, map, stroke, n: 160) = poly(range(n + 1).map(i => { let x = x0 + (x1 - x0) * i / n; map(x, f(x)) }), stroke)

#let arrow(from, to, stroke-color: navy, w: 0.9pt) = {
  let (dx, dy) = (to.at(0) - from.at(0), to.at(1) - from.at(1))
  let n = calc.sqrt(dx.pt() * dx.pt() + dy.pt() * dy.pt())
  let (ux, uy) = (dx.pt() / n, dy.pt() / n)
  let (s, h) = (7pt, 2.6pt)
  let b = (to.at(0) - ux * s, to.at(1) - uy * s)
  poly((from, (to.at(0) - ux * s * 0.8, to.at(1) - uy * s * 0.8)), w + stroke-color)
  poly((to, (b.at(0) - uy * h, b.at(1) + ux * h), (b.at(0) + uy * h, b.at(1) - ux * h), to), none, fill: stroke-color)
}

// Line code: segs = ((length in bits, level -1..1), ...); wave = first harmonic, x in bits.
#let line-code(segs, wave, cell: 40pt, amp: 33pt, bits: (), notes: ()) = {
  let n = segs.map(s => s.at(0)).sum()
  let pad = 6pt
  let top-y = if bits.len() > 0 { 22pt } else { 10pt }
  let cy = top-y + 8pt + amp
  let bottom = cy + amp + 16pt
  let h = bottom + if notes.len() > 0 { 20pt } else { 0pt }
  let at-pt(x, y) = (pad + cell * x, cy - amp * y)
  box(width: cell * n + 2 * pad, height: h, {
    for i in range(int(calc.round(n)) + 1) {
      place(line(start: (pad + cell * i, 0pt), end: (pad + cell * i, bottom), stroke: (paint: grid-grey, thickness: 0.8pt, dash: "dashed")))
    }
    for (i, b) in bits.enumerate() { lab(pad + cell * (i + 0.5), 5pt, b) }
    plot(wave, 0, n, at-pt, harm)
    {
      let pts = ()
      let x = 0
      for (len, lv) in segs { pts.push(at-pt(x, lv)); x += len; pts.push(at-pt(x, lv)) }
      poly(pts, sig)
    }
    for (i, t) in notes.enumerate() { lab(pad + cell * n * (i + 1) / 3, bottom + 8pt, t) }
  })
}

#let sine(period, shift: 0) = x => calc.sin(2 * calc.pi * (x - shift) / period)
#let alternating(n, len: 1) = range(n).map(i => (len, if calc.even(i) { 1 } else { -1 }))
#let two(a, b) = stack(dir: ttb, spacing: 16pt, a, b)

// Amplitude-frequency response; band: draw the half-level rectangle.
#let response(one, zero, freq, half: none, band: none, ratio: none) = box(width: 300pt, height: 186pt, {
  let (x0, y0) = (34pt, 158pt)
  if band != none {
    let g = 0.8pt + navy
    place(dx: 86pt, dy: 34pt, rect(width: 108pt, height: 124pt, fill: rgb("#e6eff8")))
    for y in (34pt, 96pt) { place(line(start: (x0, y), end: (264pt, y), stroke: g)) }
    for x in (86pt, 194pt) { place(line(start: (x, 34pt), end: (x, y0), stroke: g)) }
  }
  place(curve(stroke: (paint: accent, thickness: 1.9pt),
    curve.move((x0, y0)),
    curve.cubic((62pt, 154pt), (85pt, 126pt), (86pt, 96pt)),
    curve.cubic((86pt, 52pt), (112pt, 34pt), (140pt, 34pt)),
    curve.cubic((168pt, 34pt), (194pt, 52pt), (194pt, 96pt)),
    curve.cubic((195pt, 126pt), (214pt, 155pt), (244pt, y0))))
  arrow((x0, 174pt), (x0, 2pt))
  arrow((x0 - 4pt, y0), (288pt, y0))
  lab(x0 - 8pt, 31pt, one, al: right)
  lab(x0 - 8pt, y0 - 3pt, zero, al: right)
  if half != none { lab(x0 - 8pt, 93pt, half, al: right) }
  if freq != none { lab(288pt, y0 + 8pt, freq, al: right) }
  if band != none {
    lab(140pt, y0 + 7pt, band)
    arrow((140pt, 178pt), (194pt, 178pt), stroke-color: accent)
    arrow((140pt, 178pt), (86pt, 178pt), stroke-color: accent)
  }
  if ratio != none { set par(leading: 0.5em, justify: false); lab(42pt, 6pt, ratio, al: left, w: 250pt) }
})

// A periodic signal and its first and third harmonics.
#let fourier = {
  let a = 0.28
  let sum = x => calc.sin(x) + a * calc.sin(3 * x)
  let panel(body, w: 180pt) = box(width: w, height: 124pt, {
    arrow((14pt, 122pt), (14pt, 2pt))
    arrow((14pt, 62pt), (w - 4pt, 62pt))
    lab(9pt, 12pt, "1", al: right)
    lab(9pt, 113pt, "0", al: right)
    body
  })
  let span = 142pt
  let map = (x, y) => (14pt + span * x / (2 * calc.pi), 62pt - 48pt * y)
  let full = 2 * calc.pi
  let dash(c) = (paint: c, thickness: 1.2pt, dash: "dashed")
  grid(columns: 2, column-gutter: 24pt,
    panel(plot(sum, 0, full, map, (paint: navy, thickness: 1.7pt))),
    panel(w: 188pt, {
      plot(calc.sin, 0, full, map, dash(accent))
      plot(x => a * calc.sin(3 * x), 0, full, map, dash(blue))
      plot(sum, 0, full, map, (paint: navy, thickness: 1.7pt))
      lab(9pt, 59pt, "D", al: right)
      lab(89pt, 50pt, "T/2", al: left)
      lab(81pt, 67pt, "K", al: right)
      lab(159pt, 50pt, "T", al: left)
      lab(180pt, 50pt, "t", al: right)
      lab(184pt, 68pt, "ωt", al: right)
    }))
}

// Timing diagram: clock, data bits and the coded signal.
// halves: level of the coded signal for each half of a bit; lead/tail: level before and after.
#let timing(clock, data-name, code-name, bits, halves, period: none, lead: ()) = {
  let cell = 34pt
  let x0 = 92pt
  let n = bits.len()
  let right-x = x0 + cell * n + 16pt
  let rows = (30pt, 76pt, 132pt)
  let red = (paint: accent, thickness: 1.6pt, join: "round")
  box(width: right-x + 4pt, height: if period != none { 190pt } else { 158pt }, {
    for i in range(n) { place(line(start: (x0 + cell * i, 6pt), end: (x0 + cell * i, 156pt), stroke: 0.9pt + grid-grey)) }
    for y in rows { place(line(start: (x0 - 22pt, y), end: (right-x, y), stroke: 0.9pt + grid-grey)) }
    // clock
    let p = ((x0 - 16pt, rows.at(0)),)
    for i in range(n) { let x = x0 + cell * i; p += ((x, rows.at(0)), (x, 8pt), (x + cell / 2, 8pt), (x + cell / 2, rows.at(0))) }
    p.push((right-x, rows.at(0)))
    poly(p, red)
    // data
    let lv(b) = if b == "1" { 54pt } else { rows.at(1) }
    let p = ((x0 - 16pt, rows.at(1)), (x0, rows.at(1)))
    for (i, b) in bits.enumerate() { p += ((x0 + cell * i, lv(b)), (x0 + cell * (i + 1), lv(b))) }
    p += ((x0 + cell * n, rows.at(1)), (right-x, rows.at(1)))
    poly(p, red)
    for (i, b) in bits.enumerate() { lab(x0 + cell * (i + 0.5), 84pt, b) }
    // coded signal
    let y(v) = rows.at(2) - 16pt * v
    let p = lead.map(v => (x0 - 16pt, y(v))) + ((x0 - 16pt, y(0)), (x0, y(0)))
    for (i, v) in halves.enumerate() { p += ((x0 + cell / 2 * i, y(v)), (x0 + cell / 2 * (i + 1), y(v))) }
    p += ((x0 + cell * n, y(0)), (right-x, y(0)))
    poly(p, red)
    lab(x0 - 28pt, 20pt, clock, al: right)
    lab(x0 - 28pt, 66pt, data-name, al: right)
    lab(x0 - 28pt, 128pt, code-name, al: right)
    if period != none {
      arrow((x0 + cell / 2, 160pt), (x0, 160pt))
      arrow((x0 + cell / 2, 160pt), (x0 + cell, 160pt))
      for (i, t) in period.enumerate() { lab(x0 + cell / 2, 167pt + 13pt * i, t) }
    }
  })
}

// Dotted-decimal address split into bits.
#let ip-bits(octets, heads, weights, bits, sums) = {
  let lw = 60pt
  let w = (18.5pt, 13.6pt, 13.6pt, 13.6pt, 10pt, 9.8pt, 9.8pt, 9.8pt)
  let ow = w.sum()
  let gap = 3pt
  let (top-y, rh) = (20pt, 30pt)
  let total = lw + 4 * (ow + gap)
  let thin = 0.5pt + rgb("#8fa3ba")
  box(width: total, height: top-y + 3 * rh + 52pt, {
    for (r, head) in heads.enumerate() {
      place(dx: 0pt, dy: top-y + rh * r, rect(width: lw, height: rh, fill: navy, stroke: thin, inset: 2pt,
        align(center + horizon, { set par(leading: 0.35em, justify: false); text(font: ff-sans, weight: 600, size: 7.6pt, fill: white, hyphenate: false, head) })))
    }
    for o in range(4) {
      let ox = lw + gap + (ow + gap) * o
      lab(ox + ow / 2, 6pt, octets.at(o), size: 11pt)
      let x = ox
      let row = bits.at(o)
      for k in range(8) {
        let on = row.at(k) == "1"
        for r in range(3) {
          let v = (weights.at(k), row.at(k), if on { weights.at(k) } else { "0" }).at(r)
          let fill = if on and r > 0 { rgb("#c6dbf0") } else if r == 0 { rgb("#e6eff8") } else { white }
          place(dx: x, dy: top-y + rh * r, rect(width: w.at(k), height: rh, fill: fill, stroke: thin, inset: 0pt,
            align(center + horizon, text(font: ff-sans, weight: if on { 700 } else { 400 }, size: 8.6pt, fill: ink, v))))
        }
        if on {
          let cx = x + w.at(k) / 2
          let mid = ox + ow / 2
          arrow((cx, top-y + 3 * rh + 3pt), (mid + (cx - mid) * 0.62, top-y + 3 * rh + 34pt), stroke-color: accent)
        }
        x += w.at(k)
      }
      lab(ox + ow / 2, top-y + 3 * rh + 40pt, sums.at(o), size: 10.5pt)
    }
  })
}

// RJ-45 pinout T568A / T568B.
#let t568(pairs, names) = {
  let col = (blue: rgb("#3b82c4"), orange: rgb("#e8741e"), green: rgb("#5da447"), brown: rgb("#9a6238"))
  let jack(x0, name, wires, groups) = {
    let y0 = 76pt
    let px(i) = x0 + 29pt + 13.4pt * i
    place(dx: x0, dy: y0, rect(width: 153pt, height: 97pt, fill: rgb("#d5dbe2"), stroke: 1.4pt + navy))
    poly(((17, 12), (136, 12), (136, 52), (118, 52), (118, 68), (98, 68), (98, 82), (55, 82), (55, 68), (35, 68), (35, 52), (17, 52), (17, 12))
      .map(p => (x0 + p.at(0) * 1pt, y0 + p.at(1) * 1pt)), 1pt + navy, fill: white)
    for (i, (wire, striped)) in wires.enumerate() {
      let k = col.at(wire)
      place(dx: px(i) - 3.2pt, dy: y0 + 12pt, box(width: 6.4pt, height: 26pt, clip: true, {
        if striped {
          for j in range(5) { place(dy: 9pt * j - 7pt, line(start: (-1pt, 6pt), end: (8pt, -2pt), stroke: 3.4pt + k)) }
        } else { rect(width: 100%, height: 100%, fill: k) }
      }))
      place(dx: px(i) - 3.2pt, dy: y0 + 12pt, rect(width: 6.4pt, height: 26pt, stroke: 0.7pt + k))
      lab(px(i), y0 + 41.5pt, str(i + 1), size: 9pt)
    }
    for (label, a, b, wire, high) in groups {
      let mid = (px(a) + px(b)) / 2
      let s = (paint: col.at(wire), thickness: 1.5pt, join: "round")
      if high { poly(((px(a), y0 - 5pt), (px(a), y0 - 36pt), (mid, y0 - 48pt), (px(b), y0 - 36pt), (px(b), y0 - 5pt)), s) } else { poly(((px(a), y0 - 5pt), (mid, y0 - 20pt), (px(b), y0 - 5pt)), s) }
      lab(mid, if high { y0 - 60pt } else { y0 - 31pt }, label, size: 9pt)
    }
    lab(x0 + 76.5pt, y0 + 105pt, name, size: 12pt)
  }
  let (p1, p2, p3, p4) = pairs
  box(width: 440pt, height: 194pt, {
    jack(0pt, names.at(0), (("green", true), ("green", false), ("orange", true), ("blue", false), ("blue", true), ("orange", false), ("brown", true), ("brown", false)),
      ((p3, 0, 1, "green", false), (p1, 3, 4, "blue", false), (p4, 6, 7, "brown", false), (p2, 2, 5, "orange", true)))
    jack(286pt, names.at(1), (("orange", true), ("orange", false), ("green", true), ("blue", false), ("blue", true), ("green", false), ("brown", true), ("brown", false)),
      ((p2, 0, 1, "orange", false), (p1, 3, 4, "blue", false), (p4, 6, 7, "brown", false), (p3, 2, 5, "green", true)))
  })
}

// 1000BASE-T: four pairs, both directions at once on every pair.
#let gigabit(hybrid, rate, tx, rx) = {
  let row(y) = {
    let (l, r, bw, bh) = (128pt, 306pt, 34pt, 78pt)
    for x in (l, r) { place(dx: x, dy: y, rect(width: bw, height: bh, fill: rgb("#e6eff8"), stroke: 1pt + navy)) }
    let wave(sign) = plot(t => sign * calc.sin(2 * calc.pi * t), 0, 1.5, (t, v) => (l + bw + (r - l - bw) * t / 1.5, y + bh / 2 - 9pt * v), 1.4pt + (if sign > 0 { accent } else { blue }))
    wave(1)
    wave(-1)
    let tri(x, yy, dir, name) = {
      poly(((x - 11pt * dir, yy - 12pt), (x + 13pt * dir, yy), (x - 11pt * dir, yy + 12pt), (x - 11pt * dir, yy - 12pt)), 1pt + navy, fill: rgb("#c6dbf0"))
      lab(x - 3.5pt * dir, yy - 2.6pt, name, size: 7.4pt)
    }
    let (yt, yr) = (y + 17pt, y + bh - 17pt)
    let m(x) = 468pt - x
    arrow((36pt, yt), (65pt, yt))
    tri(76pt, yt, 1, tx)
    arrow((89pt, yt), (l, yt))
    arrow((l, yr), (87pt, yr))
    tri(76pt, yr, -1, rx)
    arrow((63pt, yr), (36pt, yr))
    arrow((m(36pt), yt), (m(65pt), yt))
    tri(m(76pt), yt, -1, tx)
    arrow((m(89pt), yt), (r + bw, yt))
    arrow((r + bw, yr), (m(87pt), yr))
    tri(m(76pt), yr, 1, rx)
    arrow((m(63pt), yr), (m(36pt), yr))
    lab(34pt, y + bh / 2 - 3.5pt, rate)
    lab(434pt, y + bh / 2 - 3.5pt, rate)
  }
  box(width: 468pt, height: 402pt, {
    lab(145pt, 2pt, hybrid)
    lab(323pt, 2pt, hybrid)
    for i in range(4) { row(18pt + 100pt * i) }
  })
}

// How to read a global unicast address; rows: (caption, prefix, subnet, interface id).
#let reading(short, full, prefix, iface) = {
  let part(body, note) = stack(dir: ttb, spacing: 4pt, body,
    box(width: 100%, height: 4pt, stroke: (left: 0.9pt + navy, right: 0.9pt + navy, bottom: 0.9pt + navy)),
    align(center, text(size: 9pt, weight: 600, fill: ink, note)))
  let t(s, col) = text(font: ff-mono, size: 12pt, weight: 600, fill: col, s)
  let one(r) = (align(right, text(size: 10.5pt, weight: 600, fill: ink, r.at(0))),
    part(align(center, t(r.at(1), blue) + t(r.at(2), accent)), prefix), part(align(center, t(r.at(3), ink)), iface))
  set text(font: ff-sans, hyphenate: false)
  set par(justify: false)
  grid(columns: (96pt, 154pt, 168pt), column-gutter: 7pt, row-gutter: 20pt, ..one(short), ..one(full))
}

// Values of the Scope field.
#let scopes(value, name, items) = {
  let hex = ("0", "1", "2", "3", "4", "5", "6", "7", "8", "9–D", "E", "F")
  let head(b) = table.cell(fill: navy, text(fill: white, b))
  let line(i) = (table.cell(fill: rgb("#c6dbf0"), hex.at(i)), table.cell(fill: rgb("#e6eff8"), align: left, items.at(i)))
  set text(font: ff-sans, size: 11pt, weight: 600, fill: ink, hyphenate: false)
  set par(justify: false)
  table(columns: (62pt, 150pt, 62pt, 150pt), align: center + horizon, stroke: 0.6pt + rgb("#8fa3ba"), inset: (x: 6pt, y: 5.5pt),
    head(value), head(name), head(value), head(name), ..range(6).map(i => line(i) + line(i + 6)).flatten())
}

// ---- icons ----

#let stopwatch(x, y, w, h) = at(x, y, box(width: w, height: h, {
  let (dark, mid, light) = (rgb("#1f7a43"), rgb("#34a862"), rgb("#eaf7ee"))
  let r = calc.min(w * 0.46, h * 0.4)
  let (cx, cy) = (w / 2, h - r - 1pt)
  let disc(rad, fill, stroke) = place(dx: cx - rad, dy: cy - rad, circle(radius: rad, fill: fill, stroke: stroke))
  let polar(rad, a) = (cx + rad * calc.sin(a), cy - rad * calc.cos(a))
  place(dx: cx - r * 0.13, dy: cy - r * 1.3, rect(width: r * 0.26, height: r * 0.36, fill: dark))
  place(dx: cx - r * 0.3, dy: cy - r * 1.42, rect(width: r * 0.6, height: r * 0.2, radius: r * 0.07, fill: mid, stroke: 0.6pt + dark))
  for a in (-42deg, 42deg) {
    place(line(start: polar(r * 0.95, a), end: polar(r * 1.2, a), stroke: (paint: dark, thickness: r * 0.17, cap: "round")))
  }
  disc(r, mid, 0.9pt + dark)
  disc(r * 0.8, light, 0.8pt + dark)
  for i in range(12) {
    let a = 30deg * i
    let long = calc.rem(i, 3) == 0
    place(line(start: polar(r * (if long { 0.56 } else { 0.64 }), a), end: polar(r * 0.71, a), stroke: (if long { 1.3pt } else { 0.7pt }) + dark))
  }
  place(line(start: polar(r * -0.14, 48deg), end: polar(r * 0.55, 48deg), stroke: (paint: accent, thickness: 1.5pt, cap: "round")))
  disc(r * 0.075, accent, none)
}))

#let database(x, y, w, h) = at(x, y, box(width: w, height: h, {
  let (body, top, seam) = (rgb("#07699b"), rgb("#58a9d1"), rgb("#bfe0f0"))
  let ry = h * 0.11
  let k = 0.5523
  let bow(yy) = (curve.cubic((0pt, yy + ry * k), (w / 2 * (1 - k), yy + ry), (w / 2, yy + ry)), curve.cubic((w / 2 * (1 + k), yy + ry), (w, yy + ry * k), (w, yy)))
  place(curve(fill: body, curve.move((0pt, ry)), curve.line((0pt, h - ry)), ..bow(h - ry), curve.line((w, ry)), curve.close()))
  for i in (1, 2) { place(curve(stroke: 1.6pt + seam, curve.move((0pt, ry + (h - 2 * ry) * i / 3)), ..bow(ry + (h - 2 * ry) * i / 3))) }
  place(ellipse(width: w, height: 2 * ry, fill: top, stroke: 0.8pt + body))
}))

// Two light pulses; spread: after modal dispersion.
#let pulses(x, y, w, h, spread: false) = at(x, y, box(width: w, height: h, {
  let base = h - 2pt
  let s = (paint: ink, thickness: 1.5pt, join: "round", cap: "round")
  if spread {
    let f = t => 0.62 * (calc.exp(-calc.pow((t - 0.31) / 0.135, 2)) + calc.exp(-calc.pow((t - 0.72) / 0.135, 2)))
    plot(f, 0, 1, (t, v) => (w * t, base - (h - 5pt) * v), s)
  } else {
    poly(((0, 0), (0.14, 0), (0.14, 1), (0.35, 1), (0.35, 0), (0.65, 0), (0.65, 1), (0.86, 1), (0.86, 0), (1, 0))
      .map(p => (w * p.at(0), base - (h - 5pt) * p.at(1))), s)
  }
}))
