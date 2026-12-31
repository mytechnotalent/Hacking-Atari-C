// Answers of all chapters.
#import "style.typ": *

#pagebreak(weak: true)
#running.update(none)
#{
  show heading: it => text(28pt, weight: "bold", fill: green, it.body)
  heading(level: 1)[Answers]
}

Try each question yourself first. An answer that you have looked up is forgotten tomorrow. An answer that you have fought for stays.

The programs here show only the parts that change. All of them are tested. The script puts such a part into a copy of the program for you, for example with `.\book\build_chapter.ps1 56 -Answer run -Run`.

#include "solutions.typ"
