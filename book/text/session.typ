// Every step of a program: which instructions a line of C became, and what they changed.
#import "style.typ": *

#let soft = rgb("#b9cbc4")
#let warm = rgb("#ff8a9f")

// Words with `code` in them.
#let marked(line) = line.split("`").enumerate().map(((i, piece)) => if calc.odd(i) { raw(piece) } else { piece }).join()

// The session of a chapter.
#let session-of(chapter) = json("/sessions/" + chapter + ".json")

// One piece of the terminal. This is faster than raw.
#let line-of(body, color: soft, bold: false) = text(font: mono, size: 6.9pt, fill: color, weight: if bold { "bold" } else { "regular" }, features: (calt: 0), body.replace(" ", "\u{a0}"))

// The 128 bytes of RAM, 32 in a row. Changed bytes are red.
#let ram-view(ram, changed) = grid(columns: (auto, 1fr), column-gutter: 8pt, row-gutter: 3pt, ..range(4).map(row => (
  line-of("$" + hex(128 + row * 32), color: bright),
  { for i in range(32) {
      let at = row * 32 + i
      let hot = at + 128 in changed
      line-of(upper(ram.slice(at * 2, at * 2 + 2)) + if calc.rem(i, 8) == 7 { "  " } else { " " }, color: if hot { warm } else { soft }, bold: hot)
  } })).flatten())

// The black box of one step.
#let step-terminal(step) = block(width: 100%, breakable: false, fill: night, radius: 3pt, inset: (x: 6pt, y: 5pt), above: 0.4em, below: 0.5em, {
  set par(leading: 0.4em, spacing: 0.5em)
  let (frame, line, cycle) = step.beam
  block(above: 0pt, below: 4pt, { line-of("> ", color: bright); line-of("stepWhile " + step.wait, color: white, bold: true); h(1fr); line-of("frame " + str(frame) + "  line " + str(line) + "  cycle " + str(cycle)) })
  let shown = step.asm.slice(0, calc.min(step.asm.len(), 12))
  block(above: 0pt, below: 4pt, columns(if shown.len() > 3 { 2 } else { 1 }, gutter: 4pt, { for it in shown { line-of(it, color: rgb("#8fd6ff")); linebreak() } }))
  if step.asm.len() > 12 { block(above: 0pt, below: 4pt, line-of("... and " + str(step.asm.len() - 12) + " more instructions")) }
  let (a, x, y, sp) = step.regs
  block(above: 0pt, below: 4pt, line-of("A=" + hex(a) + "  X=" + hex(x) + "  Y=" + hex(y) + "  SP=" + hex(sp) + "  PC=" + hex(step.next, count: 4)))
  ram-view(step.ram, step.vars.map(it => it.at(0)))
})

// The new numbers of the variables, in words.
#let variable-words(step) = {
  let named = step.vars.filter(it => it.at(1) != "")
  for (place, name, old, new) in named.slice(0, calc.min(named.len(), 8)) [#raw(name) at #raw("$" + hex(place)) was #old and is now #strong(str(new)). ]
  if named.len() > 8 [#(named.len() - 8) more bytes changed. ]
  if named.len() < step.vars.len() [The other red bytes are the stack and the notes of the compiler. ]
  if step.vars.len() == 0 [Nothing in the RAM changes. ]
}

// What went to the chips, in words.
#let chip-words(step) = for (name, value) in step.tia.slice(0, calc.min(step.tia.len(), 10)) [#raw(name) gets #raw("$" + hex(value)). ]

// The place of the beam, in words.
#let beam-words(step) = {
  let (frame, line, cycle) = step.beam
  let dot = cycle * 3 - 68
  if frame == 0 [There is no frame yet. ] else [The beam is in line #line after the vertical sync, #if dot < 0 [in the dark part at the left. ] else [at pixel #dot. ]]
}

// The words for a line of a session.
#let walk-row(data, step) = data.walks.at(step.file).find(it => it.at(0) <= step.line and step.line <= it.at(1))

// The code and the words of one step.
#let meaning-of(data, step) = {
  if step.line == 0 { return ("assembly in " + step.file, "Here the program runs assembly code, not C. The words for each of its lines stand next to its source code.") }
  let row = walk-row(data, step)
  if row == none { ("", "This part was made by the compiler.") } else { (row.at(2), row.at(3)) }
}

// One step.
#let one-step(data, step, number, total) = block(breakable: false, width: 100%, above: 0.9em, {
  let (code, meaning) = meaning-of(data, step)
  block(width: 100%, fill: pale, radius: 3pt, inset: (x: 7pt, y: 5pt), below: 0.4em, {
    set text(9pt)
    text(weight: "bold", fill: green)[Step #number] + text(fill: gray)[ of #total] + h(9pt)
    text(fill: gray)[#raw(step.file)#if step.line > 0 [ line #step.line]] + h(9pt)
    text(weight: "bold", raw(code))
  })
  step-terminal(step)
  set text(9pt)
  set par(leading: 0.55em, spacing: 0.6em)
  let row(name, body) = (text(weight: "bold", fill: green, name), body)
  grid(columns: (52pt, 1fr), row-gutter: 4.5pt, column-gutter: 5pt,
    ..row("What", marked(meaning)),
    ..row("RAM", variable-words(step)),
    ..if step.tia.len() > 0 { row("Chips", chip-words(step)) },
    ..row("Picture", beam-words(step)))
})

// Boxes of the RAM that have a name.
#let box-list(names) = if names.len() > 0 { block(width: 100%, above: 0.8em, below: 1em, { set text(9.5pt); [The variables of this program: ]; names.map(((place, name)) => raw("$" + hex(place) + " " + name)).join([, ]); [.] }) }

// ---------------------------------------------------------------------------
// The source code, and every line in words
// ---------------------------------------------------------------------------

// Line, code and meaning.
#let line-table(rows) = {
  set text(8.8pt)
  set par(leading: 0.5em, spacing: 0.6em)
  show raw: set text(size: 0.94em)
  grid(columns: (24pt, 1fr, 1.7fr), inset: (x: 5pt, y: 4pt), stroke: 0.4pt + rgb("#c5d0cc"), fill: (x, y) => if y == 0 { pale },
    grid.header([], [*The line*], [*What it does*]),
    ..rows.map(row => (align(right, text(fill: gray, str(row.at(0)))), raw(row.at(2)), marked(row.at(3)))).flatten())
}

// Lines of one file: the source code, and below it the words for each line.
#let explained(data, name, from, to) = {
  let rows = data.walks.at(name).filter(row => row.at(0) >= from and row.at(1) <= to)
  assert(rows.all(row => row.at(3).len() > 11), message: "an empty explanation in " + name)
  show-lines(data.texts.at(name).slice(from - 1, to), from, above: 0.8em, assembly: name.ends-with(".s"))
  if rows.len() > 0 {
    block(sticky: true, above: 1em, below: 0.6em, text(10pt)[*Every line in words:*])
    line-table(rows)
  }
}

// The first line of a function with its comment, and its last line.
#let range-of(data, name, function) = {
  let rows = data.walks.at(name).filter(row => row.at(4) == function)
  let lines = data.texts.at(name)
  let first = rows.first().at(0)
  while first > 1 and lines.at(first - 2) != "" { first = first - 1 }
  (first, rows.last().at(1))
}

// The code in its block, and below it every line of it in words.
#let source-piece(piece, texts, assembly) = {
  show-lines(texts.slice(piece.first - 1, piece.last), piece.first, above: 0.8em, assembly: assembly)
  block(sticky: true, above: 1em, below: 0.6em, text(10pt)[*Every line in words:*])
  line-table(piece.rows.map(row => (row.at(0), none, row.at(1), row.at(2))))
}

// One whole file in one block, and below it every line of it in words.
#let whole-file(data, name) = {
  heading(level: 3)[File: #raw(name)]
  let texts = data.texts.at(name)
  let rows = data.source.at(name).map(piece => piece.rows).flatten()
  source-piece((first: 1, last: texts.len(), rows: rows.chunks(3)), texts, name.ends-with(".s"))
}

// Number of the week, from the name of a folder such as 0x002d_shot.
#let week-of(chapter) = int(eval(chapter.slice(0, 6)))

// The folder of a program.
#let place-of(chapter) = { let week = str(week-of(chapter)); "WEEK" + if week.len() == 1 { "0" } + week + "\\" + chapter }

// The complete program, file by file: what is new comes first. No line is left out.
#let whole-code(chapter) = {
  let data = session-of(chapter)
  let names = data.source.keys()
  let fresh = names.filter(name => name in data.changes)
  let old = names.filter(name => name not in data.changes)
  [Here is the *complete* program: #names.len() #if names.len() == 1 [file] else [files] with #data.texts.values().map(lines => lines.len()).sum() lines. You see every file as a whole, and below it you read what *every line* does. The gray lines are comments. They are only for people, and the compiler skips them.]
  parbreak()
  [All files lie in the folder #raw(place-of(chapter)). Open one with an editor, for example with #raw("vim " + place-of(chapter) + "\\main.c").]
  if fresh.len() > 0 and names.len() > 1 {
    parbreak()
    [This week: #fresh.map(name => [#raw(name) (#marked(data.changes.at(name)))]).join([, ]). #if old.len() > 0 [All other files are the same as before.]]
  }
  for name in fresh { whole-file(data, name) }
  if fresh.len() > 0 and old.len() > 0 { heading(level: 3)[The files that you know already]; [Nothing has changed in them. They are here so that you have the whole program in one place.] }
  for name in old { whole-file(data, name) }
}

// Bytes to change in the finished cartridge.
#let hack(address, before, after, command) = {
  [The address is #raw("$" + hex(address, count: 4)). In the cartridge this is byte #raw("0x" + hex(address - 0xF000, count: 3)).]
  plain-text(("before",) + before + ("", "after") + after)
  terminal(command)
}

// The solution of an exercise: the code, and every line of it in words.
#let solution(path) = {
  let (chapter, name) = path.split("/")
  let data = session-of(chapter)
  block(below: 0.55em, sticky: true, text(9pt, font: mono, fill: gray, place-of(chapter) + "\\answers\\" + name + ".c"))
  for piece in data.solutions.at(name) { source-piece(piece, data.answers.at(name), false) }
}

// ---------------------------------------------------------------------------
// The way into the debugger
// ---------------------------------------------------------------------------

// The line that starts a program in the debugger.
#let start-line(chapter) = "> .\\book\\build_chapter.ps1 " + str(week-of(chapter)) + " -Step"

// A real picture of the debugger.
#let window-of(chapter, body) = figure(image("/art/debugger/" + chapter + ".png", width: 100%), caption: body, supplement: [Picture], kind: "picture")

// The short way into the debugger, before the steps of every chapter.
#let open-stella(chapter) = {
  [Do this now, and keep the window open while you read the steps:]
  enum(
    [Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.],
    [Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.
      #terminal(start-line(chapter))],
    [A large *yellow* window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the *prompt*.],
    [Type the commands of this chapter. `stepWhile pc!=` and an address means: run on until the program is at this address.])
  window-of(chapter)[The debugger at the beginning of `main`. The prompt is at the bottom left, the registers are at the top right, the RAM is below them, and the instructions are at the bottom right.]
}

// Lines for the prompt of Stella.
#let prompt(rows) = block(width: 100%, breakable: false, fill: night, radius: 3pt, inset: (x: 6pt, y: 5pt), above: 0.4em, below: 0.6em, {
  set par(leading: 0.4em, spacing: 0.4em)
  for (command, meaning) in rows { block(above: 0pt, below: 4pt, { line-of("> ", color: bright); line-of(command, color: white); h(14pt); line-of(meaning, color: rgb("#7f938b")) }) }
})

// The variables at the end of a program, and how to look at them.
#let see(number, wait, rows) = {
  terminal("> .\\book\\build_chapter.ps1 " + str(number) + " -Step")
  [In the debugger, type this behind the prompt. It runs the program to its end:]
  block(width: 100%, breakable: false, fill: night, radius: 4pt, inset: 11pt, above: 1.2em, below: 1.2em, text(9pt, font: mono, features: (calt: 0), fill: white, "> stepWhile " + wait))
  block(sticky: true)[Now look at the RAM:]
  let cells = rows.map(((place, name, value)) => (raw("$" + hex(place)), raw(name), [#value], raw(hex(value)))).flatten()
  table(columns: 4, fill: (x, y) => if y == 0 { pale }, [*Address*], [*Variable*], [*Number*], [*In the debugger*], ..cells)
}

// The way to a step that does not follow the one before.
#let way-to(step) = {
  block(sticky: true, above: 1em, below: 0.4em, text(9pt)[The program runs through lines that you know. This command brings you to the next new one:])
  block(sticky: true, above: 0.4em, below: 0.6em, prompt((("stepWhile pc!=" + lower(hex(step.pc, count: 4)), ""),)))
}

// All chosen steps, scene by scene.
#let steps(data, chapter, chosen, code: true) = {
  let total = data.scenes.map(scene => scene.steps.filter(chosen).len()).sum()
  let shown = ()
  let number = 0
  for (place, scene) in data.scenes.enumerate() {
    let kept = scene.steps.filter(chosen)
    if kept.len() == 0 { continue }
    block(sticky: true, above: 1.2em, below: 0.6em, fill: blue.lighten(93%), width: 100%, inset: 7pt, radius: 3pt, text(9.5pt)[*#scene.say* #if place > 0 [Start the program again, and type:] else [Type:]])
    prompt(scene.commands)
    let last = none
    let function = none
    for step in kept {
      let row = if step.line == 0 { none } else { walk-row(data, step) }
      let now = if row == none { step.file } else { row.at(4) }
      if now != function {
        function = now
        if row != none and code and now != "" and now not in shown {
          shown.push(now)
          let (from, to) = range-of(data, step.file, now)
          heading(level: 3)[#raw(now) in #raw(step.file)]
          explained(data, step.file, from, to)
          block(sticky: true, above: 1.2em, below: 0.6em, text(10pt)[*Now in the debugger:*])
        } else { heading(level: 4)[#raw(now)#if row != none [ in #raw(step.file)]] }
      }
      if last != none and last != step.pc { way-to(step) }
      last = step.next
      number += 1
      one-step(data, step, number, total)
    }
  }
}

// Lines that did not run, honestly.
#let missing-list(data) = if data.missing.len() > 0 {
  heading(level: 3)[Lines that did not run]
  [In our recordings, #data.missing.len() #if data.missing.len() == 1 [line] else [lines] of this program never ran. You find the words for them next to the source code:]
  block({ set text(8.5pt); for (file, line, source) in data.missing [#text(fill: gray)[#raw(file) #line] #h(5pt) #raw(source) \ ] })
}

// How to read the black boxes.
#let how-to-read = [After each step you see the instructions that the compiler made from this line of C, the registers, and all 128 bytes of the RAM. Red is what has just changed. Below it you read what the line does. Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`. #Ch("steps") explains the yellow window slowly.]

// The last part of a chapter: the source code, every line of it, the way into the debugger, and every new step.
#let every-step(chapter) = {
  let data = session-of(chapter)
  let is-new(step) = step.line > 0 and { let row = walk-row(data, step); row != none and (step.file, row.at(4)) in data.fresh }
  heading(level: 2)[The program, step by step]
  if data.fresh.len() == 0 {
    [This program has no new function. You have seen the steps of all of them in the chapters before. Here are all of them once more, from the first line on.]
    heading(level: 3)[Open the debugger]
    open-stella(chapter)
    steps(data, chapter, step => step.line > 0, code: false)
    return
  }
  [Now we watch the program in the debugger, *step by step*. Functions that you know from the chapters before run on by themselves.]
  heading(level: 3)[Open the debugger]
  open-stella(chapter)
  heading(level: 3)[How to read the steps]
  how-to-read
  box-list(data.names)
  steps(data, chapter, is-new, code: false)
  missing-list(data)
}
