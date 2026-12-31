// Look of the book: colors, boxes, code and pictures.
#import "chapters.typ": chapters

#let night = rgb("#070b0d")
#let green = rgb("#0a7a43")
#let bright = rgb("#3dff8b")
#let red = rgb("#c2123a")
#let blue = rgb("#0b6aa8")
#let gray = rgb("#5a6b6e")
#let pale = rgb("#f1f5f3")
#let mono = "JetBrains Mono"

// Chapter that stands at the top of the page.
#let running = state("running", none)

// Settings for the whole book.
#let book(body) = {
  set document(title: "Hacking Atari C", author: "Kevin Thomas")
  set page(width: 8.5in, height: 11in, margin: (inside: 0.9in, outside: 0.75in, top: 0.9in, bottom: 0.85in),
    header: context {
      set text(9pt, fill: gray)
      let old = running.get()
      let starts = query(heading.where(level: 1)).any(it => it.location().page() == here().page())
      if old != none and not starts [Chapter #old.at(0) #h(1fr) #old.at(1)]
    },
    footer: context { set text(9pt, fill: gray); align(center, counter(page).display()) })
  set text(font: "Atkinson Hyperlegible", size: 11.5pt, lang: "en", fill: rgb("#14191a"))
  set par(leading: 0.78em, spacing: 1.15em)
  show raw: set text(font: mono, size: 1.02em, features: (calt: 0))
  show heading.where(level: 2): it => block(above: 1.9em, below: 0.9em, sticky: true, text(18pt, weight: "bold", fill: green, it.body))
  show heading.where(level: 3): it => block(above: 1.4em, below: 0.7em, sticky: true, text(13pt, weight: "bold", it.body))
  set table(stroke: 0.6pt + rgb("#c5d0cc"), inset: 7pt)
  show table: it => if it.children.len() / it.columns.len() > 30 { it } else { block(breakable: false, it) }
  body
}

// First page of a chapter, with the goals.
#let chapter(key, line, goals) = {
  let number = str(chapters.position(it => it.at(0) == key) + 1)
  let title = chapters.at(int(number) - 1).at(1)
  counter(figure.where(kind: "picture")).update(0)
  counter("task").update(0)
  pagebreak(weak: true)
  running.update((number, title))
  block(width: 100%, fill: night, radius: 6pt, inset: 22pt, {
    set text(fill: white)
    grid(columns: (1fr, 108pt), column-gutter: 18pt, align: (left + horizon, right + horizon),
      {
        text(12pt, font: mono, fill: bright)[CHAPTER #number]
        v(4pt)
        show heading: it => text(32pt, weight: "bold", it.body)
        heading(level: 1, title)
        v(2pt)
        text(13pt, fill: rgb("#c9d8d2"), line)
      },
      image("/art/logo.svg", width: 104pt))
  })
  block(width: 100%, inset: (x: 4pt, y: 6pt), {
    text(weight: "bold", fill: green)[At the end of this chapter you can:]
    list(marker: text(fill: green, sym.triangle.filled.small.r), ..goals)
  })
}

// Name of another chapter, for example "chapter 24".
#let number-of(key) = {
  let place = chapters.position(it => it.at(0) == key)
  assert(place != none, message: "no chapter with the key " + key)
  place + 1
}
#let ch(key) = [chapter~#number-of(key)]

// The same at the beginning of a question.
#let Ch(key) = [Chapter~#number-of(key)]

// Box with a colored edge and a name.
#let box-of(name, color, body, breakable: false) = block(
  width: 100%, breakable: breakable, fill: color.lighten(93%), stroke: (left: 3.5pt + color), inset: (left: 13pt, rest: 11pt), radius: (right: 4pt), above: 1.4em, below: 1.4em,
  { text(9.5pt, weight: "bold", fill: color, tracking: 0.08em, upper(name)); v(-0.35em); body })

#let predict(body) = box-of("Stop and predict", blue, body)
#let practice(body) = box-of("Try it", green, body)
#let watch(body) = box-of("Watch out", red, body)
#let deeper(body) = box-of("Look deeper", gray, body)

// A new word. It is bold where it is explained.
#let word(body) = [#text(weight: "bold", fill: green, body)#metadata(body)<word>]

// Words of C that are bold, and the names of the assembler.
#let c-words = regex("\\b(?:void|unsigned|signed|char|int|static|const|extern|__fastcall__|if|else|for|while|return|break|continue|sizeof)\\b|#\\w+")
#let s-words = regex("^ {8}[.a-z]\\w*|^\\w+: +[a-z]\\w*")

// One line of code: words of the language bold and green, comments gray.
#let code-line(line, inside: false, assembly: false) = {
  if inside { return text(fill: gray, raw(line)) }
  let cut = line.position(if assembly { ";" } else { "/*" })
  let code = if cut == none { line } else { line.slice(0, cut) }
  let at = 0
  for found in code.matches(if assembly { s-words } else { c-words }) {
    raw(code.slice(at, found.start))
    text(weight: "bold", fill: green, raw(found.text))
    at = found.end
  }
  raw(code.slice(at))
  if cut != none { text(fill: gray, raw(line.slice(cut))) }
}

// Which lines stand inside of a comment that began before them.
#let comment-lines(lines) = {
  let inside = false
  let found = ()
  for line in lines {
    if not inside and line.trim().starts-with("/*") { inside = true }
    found.push(inside)
    if line.contains("*/") { inside = false }
  }
  found
}

// Code with the numbers of its lines.
#let show-lines(lines, first, above: 1.2em, assembly: false) = {
  let gray-lines = if assembly { lines.map(line => false) } else { comment-lines(lines) }
  let row(i, line) = (align(right, text(font: mono, fill: rgb("#9fb0aa"), str(first + i))), code-line(line, inside: gray-lines.at(i), assembly: assembly))
  let rows = lines.enumerate().map(((i, line)) => row(i, line))
  let size = if assembly { 7.1pt } else { 8.8pt }
  let ends = lines.enumerate().filter(((i, line)) => line == "" or i == lines.len() - 1).map(((i, line)) => i + 1)
  let start = 0
  for (number, end) in ends.enumerate() {
    let top = number == 0
    let bottom = number == ends.len() - 1
    block(width: 100%, breakable: end - start > 30, fill: pale, radius: (top: if top { 4pt } else { 0pt }, bottom: if bottom { 4pt } else { 0pt }),
      inset: (x: 5pt, top: if top { 8pt } else { 2.3pt }, bottom: if bottom { 8pt } else { 2.3pt }), above: if top { above } else { 0pt }, below: if bottom { 1.2em } else { 0pt }, {
        set text(size: size)
        set par(leading: 0.62em)
        show raw: set text(font: mono, size: size)
        grid(columns: (17pt, auto), column-gutter: 6pt, row-gutter: if assembly { 2.92pt } else { 4.6pt }, ..rows.slice(start, end).flatten())
      })
    start = end
  }
}

// Number of the first line that begins with some words, counted from a line.
#let find-line(lines, words, after: 1) = if type(words) == str {
  let same(line) = line.trim().replace(regex(" +"), " ").starts-with(words)
  let place = lines.slice(after - 1).position(same)
  assert(place != none, message: "no line begins with " + words)
  after + place
} else { words }

// Lines of a real file. Both ends are numbers or first words.
#let listing(path, from: 1, to: none, name: true) = {
  let (folder, file) = path.split("/")
  let lines = json("/sessions/" + folder + ".json").texts.at(file)
  let from = find-line(lines, from)
  let last = if to == none { lines.len() } else { find-line(lines, to, after: from) }
  if name { block(below: 0.55em, sticky: true, text(9pt, font: mono, fill: gray, file)) }
  show-lines(lines.slice(from - 1, last), from, above: if name { 0.55em } else { 1.2em }, assembly: path.ends-with(".s"))
}

// Line to write an answer on.
#let blank(width: 60pt) = box(width: width, height: 0.9em, stroke: (bottom: 0.8pt + gray))

// Words that stay together with the code or table below them.
#let keep(body) = block(sticky: true, body)

// Heading and first words of the exercises at the end of a chapter.
#let your-turn = {
  heading(level: 2)[Your turn]
  block(sticky: true)[Work in a copy of the folder. The answers are at the end of the book, and finished programs lie next to the program of the chapter. Try first, then look.]
}

// One exercise with its number.
#let task-count = counter("task")
#let task(title, body) = {
  task-count.step()
  block(breakable: false, width: 100%, above: 1.5em, {
    heading(level: 3)[#context task-count.display(). #title]
    body
  })
}

// An empty table to fill in. The first column is given.
#let fill-in(heads, first: 1.6fr, ..firsts) = block(breakable: false, table(columns: (first,) + (1fr,) * (heads.len() - 1), fill: (x, y) => if y == 0 { pale }, ..heads.map(head => strong(head)), ..firsts.pos().map(it => (it, ..range(heads.len() - 1).map(i => []))).flatten()))

// What the terminal shows. Lines that start with > are typed by the reader.
#let terminal(body) = block(
  width: 100%, breakable: false, fill: night, radius: 4pt, inset: 11pt, above: 1.2em, below: 1.2em, {
    show raw: set text(font: mono, size: 9pt)
    set par(leading: 0.62em)
    for line in body.split("\n") {
      if line.starts-with(">") { text(fill: bright, raw("PS> ")); text(fill: white, raw(line.slice(1).trim())) } else { text(fill: rgb("#b9cbc4"), raw(line)) }
      linebreak()
    }
  })

// A box of the processor with a number inside.
#let register(name, value, color: green, note: none) = stack(dir: ttb, spacing: 5pt,
  text(10pt, font: mono, weight: "bold", name),
  rect(width: 74pt, height: 36pt, radius: 4pt, stroke: 1.8pt + color, fill: color.lighten(94%), align(center + horizon, text(15pt, font: mono, weight: "bold", value))),
  if note != none { text(9pt, fill: gray, note) })

// A picture in the middle, with words below.
#let picture(body, words) = figure(block(inset: (y: 6pt), body), caption: words, supplement: [Picture], kind: "picture")

// Arrow between two parts of a picture.
#let arrow(note: none) = stack(dir: ttb, spacing: 4pt, text(9pt, fill: gray, note), text(20pt, fill: gray, sym.arrow.r.long))

// Numbered questions.
#let questions(..items) = enum(spacing: 1.1em, ..items)

// A picture from the Atari or a drawing, with words below.
#let shot(name, width: 80%, body) = figure(image("/art/" + name, width: width), caption: body, supplement: [Picture], kind: "picture")

// Screenshots of Stella, two in a row. A last one without a neighbor stands in the middle.
#let shots(name, ..words) = {
  let pictures = words.pos().enumerate(start: 1).map(((number, body)) => shot(name + "_" + str(number) + ".png", width: 84%, body))
  if calc.odd(pictures.len()) { pictures.last() = grid.cell(colspan: 2, align(center, block(width: 50%, pictures.last()))) }
  block(above: 1.4em, below: 1.4em, { set text(9.5pt); grid(columns: (1fr, 1fr), column-gutter: 12pt, row-gutter: 11pt, ..pictures) })
}

// The same screenshots, large and one below the other.
#let large-shots(name, ..words) = for (number, body) in words.pos().enumerate(start: 1) {
  shot(name + "_" + str(number) + ".png", width: 80%, body)
}

// Lines that are no program: numbers, drawings and tables of dots.
#let plain-text(lines) = block(breakable: false, width: 100%, fill: pale, radius: 4pt, inset: 11pt, above: 1.2em, below: 1.2em, {
  show raw: set text(font: mono, size: 9.5pt)
  set par(leading: 0.62em)
  for line in (lines,).flatten() { raw(line); linebreak() }
})

// Box with a rule to remember.
#let note(title, body) = box-of(title, blue, body)

// Dots of a sprite, one byte for each row, as squares.
#let dots(..rows, size: 13pt, color: rgb("#d8b400")) = box(grid(columns: (size,) * 8, rows: size, stroke: 0.5pt + rgb("#c5d0cc"),
  ..rows.pos().map(row => range(8).map(bit => {
    let on = calc.rem(calc.quo(row, calc.pow(2, 7 - bit)), 2) == 1
    grid.cell(fill: if on { color }, [])
  })).flatten()))

// ---------------------------------------------------------------------------
// Drawings
// ---------------------------------------------------------------------------

// Area with parts at fixed places.
#let canvas(width, height, ..parts) = box(width: width * 1pt, height: height * 1pt, {
  for part in parts.pos().flatten() { place(top + left, part) }
})

// Line through several points.
#let wire(color: gray, width: 1.4pt, ..points) = curve(stroke: width + color,
  curve.move((points.pos().at(0).at(0) * 1pt, points.pos().at(0).at(1) * 1pt)),
  ..points.pos().slice(1).map(p => curve.line((p.at(0) * 1pt, p.at(1) * 1pt))))

// Words with their middle at a place.
#let words(x, y, body, size: 9.5pt, color: black) = place(dx: (x - 100) * 1pt, dy: (y - 10) * 1pt,
  box(width: 200pt, height: 20pt, align(center + horizon, text(size, fill: color, body))))

// Rectangle with words in the middle.
#let part(x, y, width, height, body, color: green, size: 9.5pt) = place(dx: x * 1pt, dy: y * 1pt,
  rect(width: width * 1pt, height: height * 1pt, radius: 3pt, stroke: 1.3pt + color, fill: color.lighten(92%), inset: 3pt, align(center + horizon, text(size, body))))

// Bytes of memory next to each other, with addresses below.
#let bytes(values, addresses: none, colors: none) = {
  let cell(i, value) = rect(width: 40pt, height: 30pt, stroke: 1.2pt + (if colors == none { green } else { colors.at(i) }), fill: (if colors == none { green } else { colors.at(i) }).lighten(92%), align(center + horizon, text(13pt, font: mono, weight: "bold", value)))
  grid(columns: values.len(), column-gutter: 4pt, row-gutter: 5pt, align: center,
    ..values.enumerate().map(((i, value)) => cell(i, value)),
    ..if addresses != none { addresses.map(a => text(8pt, font: mono, fill: gray, a)) })
}

// ---------------------------------------------------------------------------
// Numbers
// ---------------------------------------------------------------------------

// Bits of a number as text.
#let bits(number, count: 8) = {
  let text = str(number, base: 2)
  "0" * (count - text.len()) + text
}

// Hex digits of a number as text.
#let hex(number, count: 2) = {
  let text = upper(str(number, base: 16))
  "0" * calc.max(count - text.len(), 0) + text
}

// Page between two parts of the book.
#let part-page(number, title) = {
  pagebreak(weak: true)
  running.update(none)
  page(fill: night, header: none, footer: none, align(center + horizon, {
    text(16pt, font: mono, fill: bright, upper(number))
    v(6pt)
    text(40pt, weight: "bold", fill: white, title)
  }))
}

// A line that stays on the page of the text below it.
#let sticky-line(body) = block(sticky: true, body)

// Headline for the answers of one chapter.
#let part-of(key) = heading(level: 2)[#Ch(key): #chapters.find(it => it.at(0) == key).at(1)]
