// The whole book. Every chapter has its own file.
#import "style.typ": *
#import "chapters.typ": chapters
#import "parts.typ": parts

// A line of the contents, with the number of the chapter, and with the title of the part above its first chapter.
#let line(entry) = {
  let found = chapters.position(it => it.at(1) == entry.element.body.at("text", default: ""))
  let number = if found == none { 0 } else { found + 1 }
  let part = parts.position(it => it.at(1) == number)
  if part != none {
    block(above: 1.3em, below: 0.6em, sticky: true, strong(text(fill: green)[Part #(part + 1): #parts.at(part).at(0)]))
  }
  if entry.element.body == [All the C in this book] { v(0.8em) }
  let label = if number == 0 { "" } else { str(number) }
  link(entry.element.location(), block(above: 0.62em, below: 0.62em, box(width: 2em, label) + entry.inner()))
}

#show: book

#page(margin: 0pt, header: none, footer: none, image("/art/cover.png", width: 100%, height: 100%))

#counter(page).update(1)
#{
  show outline.entry.where(level: 1): line
  include "games.typ"
  outline(title: [Contents], depth: 1, target: heading.where(level: 1))
}
#include "order.typ"
#include "end.typ"
#include "answers.typ"
#include "index.typ"
