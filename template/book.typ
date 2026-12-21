// Look of the book. Change fonts, colours and sizes here; the text lives in chapters/.
#import "figures.typ": *

#let ff-body = "Source Serif Pro"
#let pale = rgb("#f3f7fb")
#let line-grey = rgb("#c9d3df")
#let body-size = 10pt
#let canvas-scale = 134 / 165       // figures are drawn 165 mm wide, the column is 134 mm

#let chap-num() = counter(heading).get().first()

// ---- blocks used by the chapters ----

#let chapter(title) = heading(level: 1, title)
#let section(title) = heading(level: 2, title)

// fit: (tracking in 1/1000 em, leading in 1/100 em) – for a page that has to gain or lose a line
#let fitted(fit, body) = if fit == (0, 0) { body } else {
  set text(tracking: 0.001em * fit.at(0))
  set par(leading: 0.68em + 0.01em * fit.at(1))
  body
}

// typst query --input probe=1 main.typ "<probe>": where every block starts and ends
#let probing = "probe" in sys.inputs
#let probe(what) = if probing { context { let l = here().position(); [#metadata((what, l.page, l.y.pt()))<probe>] } }

// keep: 1 – a paragraph starts on a page only if five of its lines fit there, otherwise it goes to the next one;
// keep: 2 – a short paragraph is not divided at all
#let room = 4 * 13.5pt + 6.8pt
#let kept(keep, gap, body) = if keep == 1 {
  block(above: gap, below: 0pt, height: room, width: 100%, breakable: false)
  v(-room - if gap == auto { 0pt } else { gap })      // a block keeps its own spacing after v(), a paragraph does not
  body
} else if keep == 2 { block(above: gap, below: gap, width: 100%, breakable: false, body) } else { body }

#let p(body, fit: (0, 0), keep: 0) = kept(keep, auto, fitted(fit, par({ probe("p"); body; probe("end") })))

#let indent(lvl) = 5mm * lvl

// A term: bold run-in label, a bookmark in the PDF sidebar and an entry in the index.
#let term(lvl, name, body, fit: (0, 0)) = fitted(fit, block(above: 1.25em, below: 1.25em, inset: (left: indent(lvl)), {
  place(hide(heading(level: 2 + lvl, outlined: false, bookmarked: true, numbering: none, name)))
  [#metadata(name)<term>]
  probe("term")
  text(font: ff-sans, weight: 700, fill: if lvl == 1 { navy } else { blue }, size: 0.97em, name + ":")
  if body != none { " "; body }
  probe("end")
}))

#let more(lvl, body, fit: (0, 0), keep: 0) = kept(keep, 1.25em, fitted(fit, block(above: 1.25em, below: 1.25em, breakable: keep != 2, inset: (left: indent(lvl)), { probe("more"); body; probe("end") })))

#let item(lvl, body, fit: (0, 0)) = fitted(fit, block(above: 1em, below: 1em, inset: (left: indent(lvl)), {
  place(dx: -3.6mm, dy: 0.17em, square(size: 1.4mm, fill: accent))
  probe("item")
  body
  probe("end")
}))

#let note(body) = block(above: 1.4em, below: 1.4em, width: 100%, fill: rgb("#fdf3ec"), stroke: (left: 2.2pt + accent),
  inset: (left: 4mm, right: 4mm, y: 3mm), {
    text(font: ff-sans, weight: 700, fill: accent, "Примечание: ")
    body
  })

#let listing(lines) = block(above: 1.3em, below: 1.3em, width: 100%, fill: pale, stroke: (left: 2.2pt + navy),
  inset: (left: 3.5mm, right: 2.5mm, y: 2.8mm), breakable: true, {
    set text(font: ff-mono, size: 7.4pt, fill: ink, hyphenate: false, weight: 400)
    set par(justify: false, leading: 0.5em, spacing: 0.5em, hanging-indent: 1.4em)
    for l in lines { par(l) }
  })

#let fig(title, body) = {
  let art = block(breakable: false, width: 100%, inset: (y: 2mm), align(center, scale(canvas-scale * 100%, reflow: true, body)))
  if title == none { block(above: 1.4em, below: 1.4em, art) } else {
    figure(art, caption: title, kind: image, supplement: "Рис.")
  }
}

#let cell(fill, al, dark, opts, body) = table.cell(
  ..opts, fill: if fill == none { none } else { c(fill) }, align: al + horizon,
  if dark { text(fill: white, weight: 600, body) } else { body })

// Blank row that separates the parts of a composite table.
#let gap(opts) = table.cell(..opts, stroke: (left: none, right: none), inset: (y: 0.9mm), [])

#let tab(cols, small: false, long: false, ..cells) = block(above: 1.5em, below: 1.5em, width: 100%, breakable: long, {
  set text(font: ff-sans, size: if small { 7.6pt } else { 8.6pt }, hyphenate: true, fill: ink)
  set par(justify: false, leading: 0.5em)
  table(columns: cols, stroke: 0.5pt + rgb("#8fa3ba"), inset: (x: if small { 1mm } else { 1.8mm }, y: 1.5mm), ..cells)
})

// ---- page furniture ----

#let running-head() = context {
  let here-page = here().page()
  let chs = query(heading.where(level: 1))
  if chs.any(h => h.location().page() == here-page) { return }
  let ch = chs.filter(h => h.location().page() < here-page)
  if ch.len() == 0 { return }
  let ch = ch.last()
  let secs = query(heading.where(level: 2)).filter(h => h.location().page() <= here-page)
  let sec = if secs.len() > 0 and secs.last().location().page() >= ch.location().page() { secs.last() } else { none }
  set text(font: ff-sans, size: 8pt, fill: rgb("#5b6b7e"))
  grid(columns: (1fr, auto), column-gutter: 6mm,
    { if ch.numbering != none { numbering("1", ..counter(heading).at(ch.location())); h(2mm) }; ch.body },
    if sec != none and ch.numbering != none { numbering("1.1", ..counter(heading).at(sec.location())); h(2mm); sec.body })
  v(-2.2mm)
  line(length: 100%, stroke: 0.5pt + line-grey)
}

#let cover(title, kicker, subtitle) = page(margin: 0pt, fill: navy, header: none, footer: none, {
  // the artwork is an IPv4 header: 32 bit columns, one row per word
  let w = 176mm
  let bit = w / 32
  let rows = ((4, 4, 6, 2, 16), (16, 3, 13), (8, 8, 16), (32,), (32,), (24, 8))
  let tints = (rgb("#ffffff14"), rgb("#ffffff0a"), rgb("#ffffff1e"), rgb("#ffffff10"), rgb("#ffffff18"))
  let rh = 15mm
  let y0 = 142mm
  for i in range(33) { place(dx: bit * i, dy: y0 - 5mm, line(angle: 90deg, length: if calc.rem(i, 8) == 0 { 5mm } else { 2.4mm }, stroke: 0.5pt + rgb("#ffffff55"))) }
  for (r, row) in rows.enumerate() {
    let x = 0
    for (k, n) in row.enumerate() {
      let hot = r == 2 and k == 1
      place(dx: bit * x, dy: y0 + rh * r, rect(width: bit * n, height: rh, fill: if hot { accent } else { tints.at(calc.rem(r * 2 + k, 5)) }, stroke: 0.6pt + rgb("#ffffff38")))
      x += n
    }
  }
  place(dx: 21mm, dy: 34mm, block(width: 134mm, {
    set par(justify: false, leading: 0.42em)
    v(9mm)
    text(font: ff-sans, size: 40pt, weight: 700, fill: white, title)
    v(8mm)
    text(font: ff-sans, size: 17pt, weight: 600, fill: white, {
      kicker
      h(3.2mm)
      box(baseline: -0.8mm, circle(radius: 1.1mm, fill: accent))
      h(3.2mm)
      subtitle
    })
  }))
})

#let toc() = {
  show outline.entry.where(level: 1): it => link(it.element.location(), block(above: 1.15em, below: 0.5em, {
    set text(font: ff-sans, weight: 700, size: 10pt, fill: navy)
    grid(columns: (8mm, 1fr, auto), it.prefix(), it.element.body, it.page())
  }))
  show outline.entry.where(level: 2): it => link(it.element.location(), block(above: 0.52em, below: 0.52em, {
    set text(font: ff-sans, size: 9pt)
    grid(columns: (8mm, 9mm, 1fr, auto), [], text(fill: blue, it.prefix()), { it.element.body; " "; box(width: 1fr, repeat(gap: 1.2mm, text(fill: line-grey)[.])) }, { h(2mm); it.page() })
  }))
  outline(title: none, depth: 2, indent: 0pt)
}

#let figure-list() = {
  set text(font: ff-sans, size: 9pt)
  context for f in query(figure.where(kind: image)) {
    let loc = f.location()
    let n = numbering("1.1", counter(heading).at(loc).first(), counter(figure.where(kind: image)).at(loc).first())
    link(loc, block(above: 0.6em, below: 0.6em, grid(columns: (11mm, 1fr, auto), text(fill: blue, n),
      { f.caption.body; " "; box(width: 1fr, repeat(gap: 1.2mm, text(fill: line-grey)[.])) }, { h(2mm); str(counter(page).at(loc).first()) })))
  }
}

#let term-index() = context {
  let found = (:)
  for m in query(<term>) {
    let key = m.value
    let pg = counter(page).at(m.location()).first()
    let old = found.at(key, default: ())
    if not old.any(x => x.at(0) == pg) { old.push((pg, m.location())) }
    found.insert(key, old)
  }
  let letter(s) = { let f = upper(s.clusters().first()); if f.match(regex("[A-ZА-ЯЁ]")) != none { f } else { "0–9" } }
  let names = found.keys().sorted(key: k => (if letter(k) == "0–9" { "" } else { lower(k) }, k))
  set text(font: ff-sans, size: 8.2pt)
  set par(justify: false, leading: 0.45em, hanging-indent: 3mm)
  columns(2, gutter: 7mm, {
    let cur = none
    for k in names {
      let l = letter(k)
      if l != cur {
        cur = l
        block(above: 1.3em, below: 0.6em, sticky: true, text(size: 12pt, weight: 700, fill: accent, l))
      }
      block(above: 0.5em, below: 0.5em, {
        k
        "  "
        found.at(k).map(x => link(x.at(1), text(fill: blue, str(x.at(0))))).join(", ")
      })
    }
  })
}

#let book(body) = {
  set document(title: "Network Private Guide – Module 01. Введение в сети")
  set text(font: ff-body, size: body-size, lang: "ru", fill: ink, hyphenate: true)
  set par(justify: true, leading: 0.68em, spacing: 1.3em, linebreaks: "optimized")
  set page(width: 176mm, height: 250mm, margin: (x: 21mm, top: 24mm, bottom: 21mm), header-ascent: 8mm,
    header: running-head(),
    footer: context align(center, text(font: ff-sans, size: 8.5pt, fill: rgb("#5b6b7e"), counter(page).display())))
  set heading(numbering: "1.1")
  show heading: set text(font: ff-sans, hyphenate: false)
  show heading: set par(justify: false)
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    block(width: 100%, above: 0pt, below: 12mm, {
      if it.numbering != none { v(18mm) }
      if it.numbering != none {
        text(size: 11pt, weight: 600, fill: accent, "Глава " + counter(heading).display("1"))
        v(2.5mm, weak: true)
      }
      text(size: 25pt, weight: 700, fill: navy, it.body)
      v(4mm, weak: true)
      line(length: 100%, stroke: 1.2pt + navy)
    })
  }
  show heading.where(level: 2): it => block(above: 2.4em, below: 1.1em, sticky: true, {
    set text(size: 15pt, weight: 700, fill: navy)
    grid(columns: (auto, 1fr), column-gutter: 3.5mm, text(fill: accent, counter(heading).display("1.1")), it.body)
  })
  set figure(numbering: n => context numbering("1.1", counter(heading).get().first(), n))
  set figure.caption(separator: [.~])
  show figure: set block(above: 1.6em, below: 1.6em, breakable: false)
  show figure.caption: it => {
    set text(font: ff-sans, size: 8.8pt, fill: ink)
    text(weight: 700, fill: navy, [#it.supplement~#context it.counter.display(it.numbering).])
    " "
    it.body
  }
  body
}
