// Drawing primitives used by the generated figures.
#let ff-sans = "Source Sans 3"
#let ff-mono = "Source Code Pro"

// Colours of the original drawings and tables -> colours of the book.
#let navy = rgb("#1f3a5f")
#let ink = rgb("#1c2430")
#let accent = rgb("#c2410c")
#let blue = rgb("#2a6fb0")
#let palette = (
  "000000": navy, "244061": navy, "44546A": navy,
  "CC3300": accent, "FF0000": accent, "2E74B5": blue,
  "7DAFDD": rgb("#8db8e0"), "BDD6EE": rgb("#c6dbf0"), "DEEAF6": rgb("#e6eff8"),
)
#let c(hex) = palette.at(hex, default: rgb("#" + hex))
#let tc(hex) = if hex in ("000000", "auto", "262626", "231F20") { ink } else { c(hex) }
#let at(x, y, body) = place(top + left, dx: x, dy: y, body)
#let bx(x, y, w, h, fill, stroke) = at(x, y, rect(width: w, height: h, fill: fill, stroke: stroke))

// Text box: shrinks the type a little when the original frame is too small for it.
// halo: white patch under a free label so that lines do not run through the letters.
#let tb(x, y, w, h, ins, anchor, size, col, rot, halo, body) = at(x, y, context {
  let iw = calc.max(w - ins.at(0) - ins.at(2), 6pt)
  let ih = h - ins.at(1) - ins.at(3)
  // a label that fits the frame without its inner margins stays on one line
  let free = measure({ set text(font: ff-sans, weight: 600, size: size); body }).width
  let wide = halo and free > iw and free <= w
  let (iw, left) = if wide { (w, 0pt) } else { (iw, ins.at(0)) }
  let make(k) = block(width: iw, {
    set text(font: ff-sans, weight: 600, size: size * k, fill: col, top-edge: "cap-height", bottom-edge: "baseline", hyphenate: false, lang: "ru")
    set par(justify: false, leading: 0.6em * k, spacing: 0.6em * k, first-line-indent: 0pt)
    set align(center)
    show regex("\([\w -]{1,14}\)\.?"): it => box(it)     // keep "(500 byte)" and "(User-PI)" whole
    if halo { show text: it => highlight(fill: white, extent: 0pt, top-edge: "cap-height", bottom-edge: "baseline", it); body } else { body }
  })
  let k = 1.0
  while k > 0.72 and measure(make(k)).height > calc.max(ih, h - 2pt) { k -= 0.04 }
  let it = make(k)
  let mh = measure(it).height
  let dy = if anchor == top { ins.at(1) } else if anchor == bottom { h - ins.at(3) - mh } else { (h + ins.at(1) - ins.at(3) - mh) / 2 }
  let whole = box(width: w, height: h, place(std.top + std.left, dx: left, dy: dy, it))
  if rot == 0deg { whole } else { rotate(rot, origin: center + horizon, whole) }
})

#let pic(x, y, w, h, name, crop, stroke, flip: false, rot: 0deg) = {
  let (l, t, r, b) = crop
  let fw = w / (1 - l / 100%  - r / 100%)
  let fh = h / (1 - t / 100% - b / 100%)
  let im = box(width: w, height: h, clip: true,
    place(top + left, dx: -fw * (l / 100%), dy: -fh * (t / 100%), image("/images/" + name, width: fw, height: fh, fit: "stretch")))
  if flip { im = scale(x: -100%, im) }
  if rot != 0deg { im = rotate(rot, im) }
  at(x, y, im)
  if stroke != none { at(x, y, rect(width: w, height: h, fill: none, stroke: stroke)) }
}

// Table drawn on the canvas; cells: (column, row, columns, rows, fill, text, align).
#let art-table(x, y, w, h, cols, rows, cells, size: 10pt) = {
  let cx(i) = w * (cols.slice(0, i).sum(default: 0) / cols.sum())
  let ry(i) = h * (rows.slice(0, i).sum(default: 0) / rows.sum())
  for (cc, rr, cs, rs, fill, body, al) in cells {
    let (x0, y0, x1, y1) = (cx(cc), ry(rr), cx(cc + cs), ry(rr + rs))
    let dark = fill == "244061"
    at(x + x0, y + y0, rect(width: x1 - x0, height: y1 - y0, fill: c(fill), stroke: 0.6pt + navy, inset: (x: 5pt, y: 1pt),
      align(al + horizon, {
        set par(justify: false, leading: 0.45em)
        text(font: ff-sans, weight: 600, size: if dark { size + 0.6pt } else { size }, fill: if dark { white } else { ink },
          hyphenate: false, lang: "ru", body)
      })))
  }
}

// w, h: visible part of the canvas that starts at (x, y).
#let canvas(x, y, w, h, body) = box(width: w, height: h, clip: false, place(top + left, dx: -x, dy: -y, body))
