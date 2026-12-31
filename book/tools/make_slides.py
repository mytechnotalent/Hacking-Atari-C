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
# File:    make_slides.py
# Desc:    Draw the slides of all weeks.
# Created: 2026
"""Draw the slides of all weeks.

Each slide is one SVG file in the folder ``slides`` of its week. Typst binds
them into one PDF.

    python book/tools/make_slides.py
    python book/tools/make_slides.py 5 14
"""

from __future__ import annotations

import json
import os
import base64
import re
import shutil
import subprocess
import sys
import textwrap
from collections.abc import Iterator
from concurrent.futures import ProcessPoolExecutor
from html import escape
from pathlib import Path
from typing import NamedTuple

import make_notes
import make_weeks
import pages
import project
from pages import Block, Chapter

#: Most lines of code on a slide.
MOST_LINES = 22
#: Typst, from the system or from its own installer.
TYPST = shutil.which("typst") or str(Path(os.environ.get("LOCALAPPDATA", "")) / "Programs" / "Typst" / "typst.exe")
#: Attribute for the letters of all slides.
FONT = "font-family=\"'Courier New',monospace\""
#: Width of a letter as a part of its size.
LETTER = 0.601
#: Colors of the numbers, in turns.
COLORS = ("#00ff41", "#00d4ff", "#ffaa00")
#: Lowest place on a slide, above the last line.
BOTTOM = 745
#: Words of C that get a color.
WORDS = re.compile(r"\b(void|unsigned|signed|char|int|static|const|if|else|for|while|return|break|continue)\b")
#: First lines of an SVG file.
HEAD = (
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 800" width="1200" height="800">\n'
    '<rect width="1200" height="800" fill="#0a0a0f"/>'
)


class Slide(NamedTuple):
    """One slide."""

    #: Its headline.
    title: str
    #: Gray line below the headline.
    subtitle: str
    #: Short texts, each in a card of its own.
    cards: list[str]
    #: Lines with fixed letters.
    code: list[str]
    #: Color of the frame around these lines.
    color: str = COLORS[1]
    #: Screenshots: the file, and the words below it.
    pictures: list[tuple[Path, str]] = []


# ---------------------------------------------------------------------------
# Drawing
# ---------------------------------------------------------------------------


def letters(x: int, y: int, size: float, color: str, text: str, more: str = "") -> str:
    """Draw one line of text.

    Args:
        x: Column of its beginning.
        y: Row of its bottom.
        size: Size of the letters.
        color: Their color.
        text: The text, ready for SVG.
        more: Other attributes.

    Returns:
        The SVG element.
    """
    place = f'x="{x}" y="{y:g}" {FONT} font-size="{size:g}"'
    return f'<text {place} fill="{color}" xml:space="preserve"{more}>{text}</text>'


def centered(y: int, size: int, color: str, text: str, bold: bool = True) -> str:
    """Draw a line in the middle.

    Args:
        y: Row of its bottom.
        size: Size of the letters.
        color: Their color.
        text: The text.
        bold: Whether the letters are thick.

    Returns:
        The SVG element.
    """
    fit = min(size, 1120 / (LETTER * max(1, len(text))))
    return letters(600, y, fit, color, escape(text), ' text-anchor="middle"' + ' font-weight="bold"' * bold)


def panel(y: int, height: int, color: str, width: float) -> str:
    """Draw a dark box.

    Args:
        y: Row of its top.
        height: Its height.
        color: Color of its line.
        width: Width of its line.

    Returns:
        The SVG element.
    """
    place = f'x="40" y="{y}" width="1120" height="{height}" rx="8"'
    return f'<rect {place} fill="#0f0f16" stroke="{color}" stroke-width="{width}"/>'


def wrapped(cards: list[str], size: int) -> list[list[str]]:
    """Break the texts into lines.

    Args:
        cards: The texts.
        size: Size of the letters.

    Returns:
        The lines of each text.
    """
    return [textwrap.wrap(card, int(1035 / (size * LETTER))) for card in cards]


def card_size(cards: list[str], room: int) -> int:
    """Find the biggest letters that fit.

    Args:
        cards: The texts.
        room: Height that they may use.

    Returns:
        The size.
    """
    sizes = range(32, 13, -2)
    needed = {size: sum(len(it) * size * 1.3 + size * 0.75 + 12 for it in wrapped(cards, size)) for size in sizes}
    return next((size for size in sizes if needed[size] <= room), sizes[-1])


def draw_cards(cards: list[str], top: int, size: int) -> tuple[list[str], int]:
    """Draw the texts.

    Args:
        cards: The texts.
        top: Row of the first one.
        size: Size of the letters.

    Returns:
        The SVG elements and the row below them.
    """
    made = []
    for number, lines in enumerate(wrapped(cards, size)):
        height = round(len(lines) * size * 1.3 + size * 0.75)
        rows = [top + size * (1.25 + 1.3 * line) for line in range(len(lines))]
        made += [panel(top, height, "#1a1a2e", 1), letters(60, rows[0], size, COLORS[number % 3], str(number + 1))]
        made += [letters(105, row, size, "#c0c0c0", escape(line)) for row, line in zip(rows, lines)]
        top += height + 12
    return made, top


def paint(line: str) -> str:
    """Give the words of a line their colors.

    Args:
        line: The line.

    Returns:
        The line for SVG.
    """
    if line.startswith(("PS> ", "> ")):
        sign, _, rest = line.partition("> ")
        return f'<tspan fill="{COLORS[0]}" font-weight="bold">{sign}&gt;</tspan> {escape(rest)}'
    if line.strip().startswith(("/*", "*", ";")):
        return f'<tspan fill="#666">{escape(line)}</tspan>'
    return WORDS.sub(rf'<tspan fill="{COLORS[1]}">\1</tspan>', escape(line))


def draw_code(code: list[str], top: int, color: str) -> list[str]:
    """Draw lines with fixed letters in a box.

    Args:
        code: The lines.
        top: Row of the box.
        color: Color of the box.

    Returns:
        The SVG elements.
    """
    longest = max(map(len, code))
    size = min(26, 1080 / (longest * LETTER), (BOTTOM - top - 24) / (len(code) * 1.3))
    made = [panel(top, round(len(code) * size * 1.3 + 24), color, 2)]
    rows = [top + 12 + size * (1.3 * number + 1) for number in range(len(code))]
    return made + [letters(60, row, size, "#c0c0c0", paint(line)) for row, line in zip(rows, code)]


def draw_picture(place: int, count: int, path: Path, words: str) -> str:
    """Draw a screenshot with its words.

    Args:
        place: Its number, from 0.
        count: Number of all screenshots of the slide.
        path: The file.
        words: The words below it.

    Returns:
        The SVG elements.
    """
    wide = 560 if count < 3 else 356
    left = 600 - wide - 15 + place % 2 * (wide + 30) if place != count - 1 or place % 2 else 600 - wide // 2
    top = 112 + place // 2 * 326 + (90 if count < 3 else 0)
    data = base64.b64encode(path.read_bytes()).decode()
    image = f'<image x="{left}" y="{top}" width="{wide}" height="{wide * 3 // 4}" href="data:image/png;base64,{data}"/>'
    return image + picture_words(left + wide // 2, top + wide * 3 // 4 + 22, words, wide)


def picture_words(middle: int, top: int, words: str, wide: int) -> str:
    """Write the words below a screenshot.

    Args:
        middle: Column of their middle.
        top: Row of the first line.
        words: The words.
        wide: Width of the picture.

    Returns:
        The SVG elements.
    """
    lines = textwrap.wrap(words, int(wide * 1.04 / (15 * LETTER)))
    end = ' text-anchor="middle"'
    return "".join(letters(middle, top + 18 * n, 15, "#c0c0c0", escape(it), end) for n, it in enumerate(lines))


def draw_body(slide: Slide) -> list[str]:
    """Draw everything between the headline and the last line.

    Args:
        slide: The slide.

    Returns:
        The SVG elements.
    """
    room = BOTTOM - 130 - (min(330, 60 + 28 * len(slide.code)) if slide.code else 0)
    made, top = draw_cards(slide.cards, 130, card_size(slide.cards, room))
    made += draw_code(slide.code, top, slide.color) if slide.code else []
    return made + [draw_picture(place, len(slide.pictures), *it) for place, it in enumerate(slide.pictures)]


def draw(slide: Slide, week: int, number: int) -> str:
    """Draw one slide.

    Args:
        slide: The slide.
        week: Number of the week.
        number: Number of the slide.

    Returns:
        The SVG file.
    """
    made = draw_body(slide)
    head = [HEAD, centered(54, 42, COLORS[0], slide.title), centered(90, 20, "#888", slide.subtitle, False)]
    line = f'<rect x="40" y="762" width="1120" height="1" fill="{COLORS[0]}" opacity="0.3"/>'
    foot = [line, letters(40, 786, 16, "#888", f"HACKING ATARI C // WEEK {week:02}")]
    end = letters(1160, 786, 16, "#888", f"{number:02}", ' text-anchor="end"')
    return "\n".join([*head, *made, *foot, end, "</svg>\n"])


# ---------------------------------------------------------------------------
# Words for the slides
# ---------------------------------------------------------------------------


def bare(text: str) -> str:
    """Remove all marks from a text.

    Args:
        text: The text.

    Returns:
        Only the words.
    """
    text = re.sub(r"\{(ch|Ch|n):([\w-]+)\}", lambda it: chapter_words(it[1], it[2]), text)
    return re.sub(r"\[\[|\]\]|`|\*\*|(?<!\w)[_*](?=\S)|(?<=\S)[_*](?!\w)", "", text)


def chapter_words(kind: str, key: str) -> str:
    """Name another chapter.

    Args:
        kind: The kind of the mark.
        key: Key of the chapter.

    Returns:
        The words.
    """
    return {"ch": "chapter ", "Ch": "Chapter ", "n": ""}[kind] + str(pages.number_of(key))


def short(text: str, limit: int = 170) -> str:
    """Take as many whole sentences as fit on a card.

    Args:
        text: The text with its marks.
        limit: Most letters.

    Returns:
        The first sentences.
    """
    sentences = re.split(r"(?<=[.!?]) (?=[A-Z])", bare(text))
    taken = sentences[0]
    for sentence in sentences[1:]:
        if len(taken) + len(sentence) >= limit:
            break
        taken += f" {sentence}"
    return taken


def listing_lines(block: Block) -> list[str]:
    """Read the lines of a listing.

    Args:
        block: File, and the first and the last line.

    Returns:
        The lines.
    """
    return pages.listing_text(block.lines).split("\n")


def dots_lines(block: Block) -> list[str]:
    """Draw a sprite with letters.

    Args:
        block: The bytes of the sprite.

    Returns:
        One line for each byte.
    """
    return [f"{int(it, 16):08b}".replace("0", ". ").replace("1", "# ") for it in block.lines[0].split()]


def program_lines(block: Block) -> list[str]:
    """Pick the biggest new function of a program that fits on a slide.

    Args:
        block: Name of the folder of the program.

    Returns:
        Its lines, or nothing if the program has no new function.
    """
    news = json.loads((project.ROOT / "book" / "sessions" / f"{block.lines[0]}.json").read_text(encoding="utf-8"))
    found = [(name, it) for name, parts in news["news"].items() for it in parts if "function" in it["title"]]
    texts = [new_lines(project.folder_of(block.lines[0]) / name, it) for name, it in found if name.endswith(".c")]
    return max((text for text in texts if len(text) <= MOST_LINES), key=len, default=[])


def new_lines(path: Path, part: dict[str, object]) -> list[str]:
    """Read a new function without the comment above it.

    Args:
        path: The file.
        part: First and last line.

    Returns:
        The lines.
    """
    lines = path.read_text(encoding="utf-8").split("\n")[part["first"] - 1 : part["last"]]
    return lines[lines.index(" */") + 1 :] if " */" in lines else lines


def hack_lines(block: Block) -> list[str]:
    """Show the bytes of a hack.

    Args:
        block: Name of the folder of the program, place, old bytes and new bytes.

    Returns:
        The lines before and after.
    """
    found = json.loads((project.ROOT / "book" / "sessions" / "hacks.json").read_text(encoding="utf-8"))
    both = found[" | ".join(block.lines)]
    return ["before", *both["before"], "", "after", *both["after"]]


#: How to turn special blocks into lines.
BLOCKS = {"listing": listing_lines, "dots": dots_lines, "all": program_lines, "hack": hack_lines}


def code_of(block: Block) -> list[str]:
    """Turn a block into lines with fixed letters.

    Args:
        block: A listing, a table, a sprite or lines for the terminal.

    Returns:
        The lines, or nothing for other blocks.
    """
    if block.kind == "table":
        return table_lines([[bare(cell) for cell in pages.cells(row)] for row in block.lines])
    if block.kind in BLOCKS:
        return BLOCKS[block.kind](block)
    return [re.sub("^> ", "PS> ", it) for it in block.lines] if block.kind in ("term", "plain") else []


def table_lines(rows: list[list[str]]) -> list[str]:
    """Write a table with fixed letters.

    Args:
        rows: The cells.

    Returns:
        One line for each row.
    """
    widths = [max(map(len, column)) for column in zip(*rows)]
    return ["  ".join(map(str.ljust, row, widths)).rstrip() for row in rows]


def cards_of(blocks: list[Block]) -> list[str]:
    """Pick the texts of a section.

    Args:
        blocks: Its blocks.

    Returns:
        At most three short texts, or up to six points of a list.
    """
    points = next((it.lines for it in blocks if it.kind in ("list", "numbers")), [])
    texts = [it.lines[0] for it in blocks if it.kind == "text"]
    whole = [text for text in texts if len(text) > 30 and not text.endswith(":")]
    texts = whole or [re.sub(":$", ".", text) for text in texts if len(text) > 30]
    return [short(text) for text in (texts[:3] if len(texts) >= 2 or not points else [*texts, *points][:6])]


def section_slide(chapter: Chapter, part: pages.Section) -> Slide:
    """Make the slide of one section.

    Args:
        chapter: The chapter.
        part: The section.

    Returns:
        The slide.
    """
    found = (code_of(block) for block in part.blocks)
    code = next((lines for lines in found if 0 < len(lines) <= MOST_LINES), [])
    kinds = [block.kind for block in part.blocks if code_of(block) == code]
    color = COLORS[0] if {"listing", "all"} & set(kinds) else COLORS[1]
    subtitle = f"Week {chapter.number}: {chapter.fields['week']}"
    return Slide(bare(part.title), subtitle, cards_of(part.blocks), code, color)


# ---------------------------------------------------------------------------
# All slides of a week
# ---------------------------------------------------------------------------


def main_slide(chapter: Chapter) -> Slide:
    """Show the main function of the program.

    Args:
        chapter: The chapter.

    Returns:
        The slide.
    """
    path = chapter.folder / "main.c"
    lines = path.read_text(encoding="utf-8").rstrip().split("\n")
    code = lines[lines.index("void main(void) {") :]
    return Slide("The Code: main.c", f"WEEK{chapter.number:02}/{path.parent.name}/main.c", [], code, COLORS[0])


def debugger_slide(chapter: Chapter) -> Slide:
    """Show the first new step of the program that changes a variable.

    Args:
        chapter: The chapter.

    Returns:
        The slide.
    """
    session = make_notes.Session(chapter.folder.name)
    steps = [step for scene in session.scenes for step in scene["steps"]]
    known = [it for it in steps if it["line"]]
    step = next((it for it in known if any(name for _, name, *_ in it["vars"])), known[0])
    screen = make_notes.console(step).split("\n")[1:-1]
    words = [session.row(step).words, make_notes.memory_words(step), make_notes.beam_words(step)]
    code = [f"PS> .\\book\\build_chapter.ps1 {chapter.number} -Step", "", *screen]
    return Slide("Watch It in Stella", f"One step: {session.row(step).code}", [short(it) for it in words], code)


def slides_of(chapter: Chapter) -> Iterator[Slide]:
    """Make all slides after the first one.

    Args:
        chapter: The chapter.

    Yields:
        The slides in their order.
    """
    goals = [bare(goal[0].upper() + goal[1:]) for goal in chapter.goals]
    yield Slide("What You'll Learn This Week", chapter.fields["week"], goals, [])
    yield from screen_slides(chapter)
    slides = (section_slide(chapter, part) for part in chapter.sections if part.title not in pages.SPECIAL)
    yield from (it for it in slides if it.cards or it.code)
    yield main_slide(chapter)
    yield debugger_slide(chapter)
    yield from last_slides(chapter)


def screen_slides(chapter: Chapter) -> Iterator[Slide]:
    """Show the screenshots of Stella.

    Args:
        chapter: The chapter.

    Yields:
        The slide, if the week has a picture.
    """
    names = {"shots": lambda it: [f"{it[0]}_{n}.png" for n in range(1, len(it))], "shot": lambda it: it[:1]}
    found = next((it for it in chapter.opening if it.kind in names and it.lines[0].startswith(("ch", "games"))), None)
    if found:
        words = found.lines[1:] if found.kind == "shots" else found.lines[1:2]
        files = [pages.ART / name for name in names[found.kind](found.lines)]
        yield Slide("In Stella", chapter.fields["week"], [], [], pictures=list(zip(files, map(bare, words))))


def last_slides(chapter: Chapter) -> Iterator[Slide]:
    """Make the slides with the exercises and the takeaways.

    Args:
        chapter: The chapter.

    Yields:
        The two slides.
    """
    tasks = [bare(it.lines[0]) for it in chapter.section("Your turn").blocks if it.kind == "head"]
    yield Slide("Your Turn", "Try each exercise first. The answers are at the end of the FREE book.", tasks, [])
    points = [bare(it) for block in chapter.section("What you learned").blocks for it in block.lines]
    yield Slide("Key Takeaways", f"Week {chapter.number}", points, [])


def title_slide(chapter: Chapter) -> str:
    """Draw the first slide.

    Args:
        chapter: The chapter.

    Returns:
        The SVG file.
    """
    text = (Path(__file__).parent / "week" / "title.svg").read_text(encoding="utf-8")
    title = chapter.fields["week"]
    size = min(28, 1080 / (LETTER * len(title)))
    values = {"@WEEK@": f"{chapter.number:02}", "@TITLE@": escape(title), "@SIZE@": f"{size:g}"}
    return re.sub("|".join(values), lambda found: values[found[0]], text)


def bind(folder: Path, count: int) -> None:
    """Bind the slides of a week into one PDF.

    Args:
        folder: Folder of the week.
        count: Number of the slides.
    """
    names = [f"slides/{folder.name}-IMG{number:02}.svg" for number in range(count)]
    images = "\n".join(f'#page(image("{name}", width: 100%))' for name in names)
    title = f'#set document(title: "Hacking Atari C, Week {folder.name[4:]}", author: "Kevin Thomas")'
    text = f"{title}\n#set page(width: 1200pt, height: 800pt, margin: 0pt)\n{images}\n"
    source = folder / "slides.typ"
    source.write_text(text, encoding="utf-8")
    subprocess.run([TYPST, "compile", source, folder / f"{folder.name}-SLIDES.pdf"], check=True)
    source.unlink()


def save(folder: Path, slides: list[str]) -> None:
    """Save the slides, in place of the ones from before.

    Args:
        folder: Folder of the week.
        slides: The SVG files.
    """
    shutil.rmtree(folder / "slides", ignore_errors=True)
    (folder / "slides").mkdir(parents=True)
    for place, text in enumerate(slides):
        path = folder / "slides" / f"{folder.name}-IMG{place:02}.svg"
        path.write_text(text, encoding="utf-8", newline="\n")


def write_slides(number: int) -> int:
    """Write the slides of one week.

    Args:
        number: Number of the week.

    Returns:
        Number of its slides.
    """
    chapter = pages.chapters()[number - 1]
    folder = project.ROOT / f"WEEK{number:02}"
    slides = [title_slide(chapter), *(draw(it, number, n) for n, it in enumerate(slides_of(chapter), 1))]
    save(folder, slides)
    bind(folder, len(slides))
    return len(slides)


def main() -> None:
    """Write the slides of the chosen weeks, or of all of them."""
    numbers = [int(word) for word in sys.argv[1:]] or range(1, len(pages.chapters()) + 1)
    with ProcessPoolExecutor(8) as pool:
        print(f"Slides: {sum(pool.map(write_slides, numbers))}")


if __name__ == "__main__":
    main()
