#!/usr/bin/env python3
# MIT License
#
# Copyright (c) 2026 Kevin Thomas
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#
# Author:  Kevin Thomas
# Email:   kevin@mytechnotalent.com
# GitHub:  https://github.com/mytechnotalent
# File:    make_text.py
# Desc:    Turn the chapters into the files of the book.
# Created: 2026
"""Turn the chapters into the files of the book.

Typst builds the PDF from ``book/text``. The files with a number, the answers
and the list of the chapters are made here from ``book/chapters``.
"""

from __future__ import annotations

import json
import re
from collections.abc import Callable

import marks
import pages
import project
from pages import Block, Chapter

#: Folder of the files for Typst.
TEXT = project.ROOT / "book" / "text"
#: Marks inside of a line: code, a new word, bold, slanted, and a chapter.
MARK = re.compile(
    r"`([^`]+)`|\[\[([^\]]+)\]\]|\*\*(.+?)\*\*"
    r"|(?<!\w)([_*])(?! )([^_*]+)(?<! )\4(?!\w)|\{(ch|Ch|n):([\w-]+)\}"
)
#: Signs that mean something for Typst.
SIGNS = re.compile(r"([\\#$*_@<>`~\[\]])")
#: First lines of the file with the answers.
IMPORTS = ('#import "style.typ": *', '#import "session.typ": solution')
#: What a chapter needs from the file with the sessions.
NAMES = "every-step, hack, see, solution, whole-code"
#: Headline of the section that runs the program.
RUN = "Run it"
#: Words below the picture of a program that draws nothing.
DEBUGGER = "The debugger at the end of the program. The RAM at the top right holds the numbers of the table."
#: Longest text of a narrow column.
NARROW = 26
#: Name and color of each kind of box.
BOXES = {
    "predict": ("Stop and predict", "blue"),
    "watch": ("Watch out", "red"),
    "deeper": ("Look deeper", "gray"),
    "note": ("Remember", "blue"),
}


# ---------------------------------------------------------------------------
# One line
# ---------------------------------------------------------------------------


def quote(text: str) -> str:
    """Put a text into quotes.

    Args:
        text: The text.

    Returns:
        The text as Typst reads it.
    """
    return json.dumps(text, ensure_ascii=False)


def plain(text: str) -> str:
    """Protect the signs that mean something for Typst.

    Args:
        text: Text without marks.

    Returns:
        The protected text.
    """
    text = SIGNS.sub(r"\\\1", text)
    return re.sub(r"^([-+=/])", r"\\\1", text)


def mark(found: re.Match[str]) -> str:
    """Turn one mark into Typst.

    Args:
        found: The mark.

    Returns:
        The same in Typst.
    """
    code, word, bold, _, slanted, kind, key = found.groups()
    if code:
        return f"#raw({quote(code)})"
    if kind:
        return str(pages.number_of(key)) if kind == "n" else f"#{kind}({quote(key)})"
    name = "word" if word else "strong" if bold else "emph"
    return f"#{name}[{inline(word or bold or slanted)}]"


def inline(text: str) -> str:
    """Turn one line into Typst.

    Args:
        text: The line with its marks.

    Returns:
        The same in Typst.
    """
    parts, end = [], 0
    for found in MARK.finditer(text):
        parts += [plain(text[end : found.start()]) if end < found.start() else "", mark(found)]
        end = found.end()
    ready = "".join(parts) + (plain(text[end:]) if end < len(text) else "")
    return re.sub(r"(#(?:raw|ch|Ch)\([^()]*\)|\])(?=[(\[.])", r"\1;", ready)


# ---------------------------------------------------------------------------
# One block
# ---------------------------------------------------------------------------


def make_table(block: Block) -> str:
    """Make a table.

    Args:
        block: The rows. The first one is the headline.

    Returns:
        The same in Typst.
    """
    rows = [pages.cells(row) for row in block.lines]
    widths = ["auto" if max(map(len, column)) <= NARROW else "1fr" for column in zip(*rows)]
    heads = [f"[#strong[{inline(cell)}]]" if cell else "[]" for cell in rows[0]]
    body = [f"[{inline(cell)}]" for row in rows[1:] for cell in row]
    fill = "fill: (x, y) => if y == 0 { pale }"
    return f"#table(columns: ({', '.join(widths)},), {fill},\n  {', '.join([*heads, *body])})"


def make_box(block: Block) -> str:
    """Make a colored box.

    Args:
        block: Its lines and its title.

    Returns:
        The same in Typst.
    """
    kind, _, title = block.title.partition("|")
    name, color = BOXES[kind]
    return f"#box-of({quote(title or name)}, {color})[\n{make_blocks(pages.cut(block.lines))}\n]"


def make_shot(block: Block) -> str:
    """Make a picture.

    Args:
        block: Name of the file, the words below it, and its width.

    Returns:
        The same in Typst.
    """
    name, words, width = block.lines
    return f"#shot({quote(name)}, width: {width}%)[{inline(words)}]"


def make_shots(block: Block) -> str:
    """Make the screenshots of a week.

    Args:
        block: Beginning of the file names, and the words below each one.

    Returns:
        The same in Typst.
    """
    words = ", ".join(f"[{inline(text)}]" for text in block.lines[1:])
    return f"#shots({quote(block.lines[0])}, {words})"


def make_listing(block: Block) -> str:
    """Make a part of a program.

    Args:
        block: Path, first line and last line.

    Returns:
        The same in Typst.
    """
    first, last = pages.listing_range(block.lines)
    return f"#listing({quote(block.lines[0])}, from: {first}, to: {last})"


def make_dots(block: Block) -> str:
    """Make a sprite.

    Args:
        block: The bytes as hex digits.

    Returns:
        The same in Typst.
    """
    return f"#align(center, dots({', '.join(f'0x{byte}' for byte in block.lines[0].split())}))"


def make_items(sign: str) -> Callable[[Block], str]:
    """Make a function for one kind of list.

    Args:
        sign: The sign in front of each point.

    Returns:
        A function that makes such a list.
    """
    return lambda block: "\n".join(f"{sign} {inline(line)}" for line in block.lines)


def make_see(block: Block) -> str:
    """Make the table with the variables at the end of a program.

    Args:
        block: Name of the folder of the program.

    Returns:
        The same in Typst.
    """
    end = marks.session(block.lines[0])["end"]
    rows = "".join(f"  ({place}, {quote(name)}, {value}),\n" for place, name, value in end["rows"])
    return f"#see({project.number_of(block.lines[0])}, {quote(end['wait'])}, (\n{rows}))"


def make_hack(block: Block) -> str:
    """Make the bytes and the command of a hack.

    Args:
        block: Name of the folder of the program, place, old bytes and new bytes.

    Returns:
        The same in Typst.
    """
    found = json.loads((marks.SESSIONS / "hacks.json").read_text(encoding="utf-8"))[" | ".join(block.lines)]
    fields = [found["address"], *(json.dumps(found[key])[1:-1] for key in ("before", "after"))]
    return "#hack({}, ({},), ({},), {})".format(*fields, quote(f"> {marks.hack_command(block, found)}"))


#: How each kind of block is made.
MAKERS: dict[str, Callable[[Block], str]] = {
    "text": lambda block: inline(block.lines[0]),
    "head": lambda block: f"=== {inline(block.lines[0])}",
    "list": make_items("-"),
    "numbers": make_items("+"),
    "term": lambda block: f"#terminal({quote(chr(10).join(block.lines))})",
    "plain": lambda block: f"#plain-text(({', '.join(map(quote, block.lines))},))",
    "solution": lambda block: f"#solution({quote(block.lines[0])})",
    "table": make_table,
    "box": make_box,
    "shot": make_shot,
    "shots": make_shots,
    "listing": make_listing,
    "all": lambda block: f"#whole-code({quote(block.lines[0])})",
    "hack": make_hack,
    "see": make_see,
    "dots": make_dots,
}


def make_block(block: Block) -> str:
    """Make one piece.

    Args:
        block: The piece.

    Returns:
        The same in Typst.
    """
    return MAKERS[block.kind](block)


def make_blocks(blocks: list[Block]) -> str:
    """Make several pieces.

    Args:
        blocks: The pieces.

    Returns:
        The same in Typst.
    """
    made = []
    for block, after in zip(blocks, [*blocks[1:], Block("", [])]):
        text = make_block(block)
        joined = block.kind == "text" and after.kind in ("table", "term", "plain", "dots", "list", "numbers")
        made.append(f"#keep[{text}]" if joined and len(block.lines[0]) < 400 else text)
    return "\n\n".join(made)


# ---------------------------------------------------------------------------
# One chapter
# ---------------------------------------------------------------------------


def make_tasks(blocks: list[Block]) -> str:
    """Make the exercises.

    Args:
        blocks: All pieces below the headline. Each small headline begins an exercise.

    Returns:
        The same in Typst.
    """
    starts = [index for index, block in enumerate(blocks) if block.kind == "head"]
    parts = [blocks[start:end] for start, end in zip(starts, [*starts[1:], len(blocks)])]
    return "\n\n".join(f"#task[{inline(p[0].lines[0])}][\n{make_blocks(p[1:])}\n]" for p in parts)


def make_screens(chapter: Chapter) -> str:
    """Make the large pictures of Stella for the step that runs the program.

    Args:
        chapter: The chapter.

    Returns:
        Its screenshots, or the debugger if the program draws nothing.
    """
    found = next((it for it in chapter.opening if it.kind in ("shot", "shots") and it.lines[0].startswith("ch")), None)
    if found is None:
        return f"#shot({quote(f'end/{chapter.folder.name}.png')}, width: 100%)[{DEBUGGER}]"
    if found.kind == "shot":
        return make_shot(found._replace(lines=[*found.lines[:2], "80"]))
    return make_shots(found).replace("#shots(", "#large-shots(", 1)


def make_run(chapter: Chapter, section: pages.Section) -> str:
    """Make the step that runs the program, with pictures of Stella.

    Args:
        chapter: Its chapter.
        section: The section.

    Returns:
        The same in Typst.
    """
    ready = any(it.kind == "shot" for it in section.blocks)
    parts = [f"== {section.title}", make_blocks(section.blocks), "" if ready else make_screens(chapter)]
    return "\n\n".join(filter(None, parts))


def make_section(chapter: Chapter, section: pages.Section) -> str:
    """Make one section.

    Args:
        chapter: Its chapter.
        section: The section.

    Returns:
        The same in Typst.
    """
    if section.title == "Your turn":
        return f"#your-turn\n\n{make_tasks(section.blocks)}"
    if section.title == RUN:
        return make_run(chapter, section)
    before = f'#every-step("{chapter.folder.name}")\n\n' if section.title == pages.SPECIAL[0] else ""
    return f"{before}== {inline(section.title)}\n\n{make_blocks(section.blocks)}"


def make_chapter(chapter: Chapter) -> str:
    """Make the file of one chapter.

    Args:
        chapter: The chapter.

    Returns:
        The file for Typst.
    """
    goals = "".join(f"  [{inline(goal)}],\n" for goal in chapter.goals)
    head = f'#chapter("{chapter.fields["key"]}", {quote(chapter.fields["line"])}, (\n{goals}))'
    parts = [make_section(chapter, part) for part in chapter.sections if part.title != "Answers"]
    text = "\n\n".join([head, make_blocks(chapter.opening), *parts])
    note = f"// Made by make_text.py from book/chapters. Do not edit.\n#import {quote('style.typ')}: *\n"
    return f'{note}#import "session.typ": {NAMES}\n\n{text}\n'


def make_answers() -> str:
    """Make the answers of all chapters.

    Returns:
        The pieces for ``answers.typ``.
    """
    parts = ["// Made by make_text.py from book/chapters. Do not edit.", *IMPORTS]
    for chapter in pages.chapters():
        parts.append(f"#part-of({quote(chapter.fields['key'])})")
        parts.append(make_blocks(chapter.section("Answers").blocks))
    return "\n\n".join(parts) + "\n"


def make_list() -> str:
    """Make the list of all chapters.

    Returns:
        The file for Typst.
    """
    rows = "".join(f"  ({quote(it.fields['key'])}, {quote(it.fields['title'])}),\n" for it in pages.chapters())
    return f"// Made by make_text.py. Keys and titles of all chapters.\n#let chapters = (\n{rows})\n"


def make_order() -> str:
    """Make the list of all files, with a page in front of every part.

    Returns:
        The file for Typst.
    """
    lines = ["// Made by make_text.py. All parts and chapters in their order.", '#import "style.typ": part-page']
    first = {part.first: f"#part-page({quote(f'Part {part.number}')}, {quote(part.title)})" for part in project.PARTS}
    for it in pages.chapters():
        lines += [first[it.number]] if it.number in first else []
        lines.append(f'#include "{it.number:02}-{it.fields["key"]}.typ"')
    return "\n".join(lines) + "\n"


def make_parts() -> str:
    """Make the list of all parts.

    Returns:
        The file for Typst.
    """
    rows = "".join(f"  ({quote(part.title)}, {part.first}),\n" for part in project.PARTS)
    return f"// Made by make_text.py. Titles of all parts, and their first chapters.\n#let parts = (\n{rows})\n"


def write_all() -> None:
    """Write all files for Typst."""
    files = {f"{it.number:02}-{it.fields['key']}.typ": make_chapter(it) for it in pages.chapters()}
    files |= {"chapters.typ": make_list(), "parts.typ": make_parts()}
    files |= {"order.typ": make_order(), "solutions.typ": make_answers()}
    for name, text in files.items():
        (TEXT / name).write_text(text, encoding="utf-8", newline="\n")
    print(f"Text: {len(files)} files for Typst")


if __name__ == "__main__":
    write_all()
