// Index of all new words.
#import "style.typ": *

// Title of one part of the appendix, on a new page.
#let extra(title) = {
  pagebreak(weak: true)
  running.update(none)
  show heading: it => text(28pt, weight: "bold", fill: green, it.body)
  heading(level: 1, title)
}

// Text of any content, without its look.
#let plain(body) = {
  if type(body) == str { body } else if body.has("text") { plain(body.text) } else if body.has("children") { body.children.map(plain).join("") } else if body.has("body") { plain(body.body) } else if body == [ ] { " " } else if body.func() == smartquote { "'" } else { "" }
}

#extra[Index]

The pages on which a word is introduced.

#context {
  let places = (:)
  for mark in query(<word>) {
    let name = plain(mark.value).trim()
    if name == "" { continue }
    let page = counter(page).at(mark.location()).first()
    let old = places.at(name, default: ())
    if page not in old { places.insert(name, old + (page,)) }
  }
  columns(3, gutter: 14pt, {
    let letter = ""
    for (name, pages) in places.pairs().sorted(key: p => lower(p.at(0))) {
      let first = upper(name.clusters().at(0))
      if first != letter { letter = first; block(above: 1em, below: 0.4em, sticky: true, strong(text(fill: green, letter))) }
      block(above: 0.35em, below: 0.35em, text(9.5pt)[#name #h(1fr) #pages.map(str).join(", ")])
    }
  })
}
