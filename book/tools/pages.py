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
# File:    pages.py
# Desc:    Read the text of a chapter and cut it into blocks.
# Created: 2026
"""Read the text of a chapter and cut it into blocks.

Each chapter is one text file in ``book/chapters``. It begins with a few fields
between two lines ``---``. The rest is simple Markdown with some extra lines:

* ``@shot name | words | width`` -- a picture
* ``@shots name | words | words ...`` -- screenshots of Stella, ``name_1.png`` and so on
* ``@list path | first line | last line`` -- a part of a program
* ``@dots 18 3C ...`` -- a sprite
* ``@solution chapter/name`` -- a tested solution
* ``@all`` -- the complete program, with every line in words
* ``@see`` -- the variables at the end of the program, and how to look at them
* ``@hack place | old | new`` -- bytes to change in the finished cartridge
* ``::: watch`` to ``:::`` -- a colored box
* ``> command`` inside of a ``term`` block -- a line for the terminal
* ``[[word]]`` -- a new word for the index
* ``{ch:key}`` -- the number of another chapter
"""

from __future__ import annotations

import functools
import re
from pathlib import Path
from typing import NamedTuple

import project

#: Folder of the texts.
CHAPTERS = project.ROOT / "book" / "chapters"
#: Folder of the pictures.
ART = project.ROOT / "book" / "art"
#: Blocks that belong to the program of their chapter.
OWN = ("all", "hack", "see")
#: Sections that every chapter has, and that need a place of their own.
SPECIAL = ("What you learned", "Your turn", "Review", "Answers")


class Block(NamedTuple):
    """One piece of a text."""

    #: What it is: text, list, numbers, table, plain, term, box, head, or a word behind ``@``.
    kind: str
    #: Its lines, cells or fields.
    lines: list[str]
    #: Title of a box, or name of a kind of code.
    title: str = ""


class Section(NamedTuple):
    """One section with its headline."""

    #: The headline.
    title: str
    #: Everything below it.
    blocks: list[Block]


class Chapter(NamedTuple):
    """One chapter."""

    #: Its number.
    number: int
    #: The fields at the beginning.
    fields: dict[str, str]
    #: What the reader can do at the end.
    goals: list[str]
    #: Pieces in front of the first section.
    opening: list[Block]
    #: All sections.
    sections: list[Section]

    @property
    def folder(self) -> Path:
        """Find the folder of the program.

        Returns:
            The folder.
        """
        return project.program_of(self.number)

    def section(self, title: str) -> Section:
        """Find a section.

        Args:
            title: Its headline.

        Returns:
            The section.
        """
        return next(part for part in self.sections if part.title == title)


# ---------------------------------------------------------------------------
# Cutting
# ---------------------------------------------------------------------------


def take_until(lines: list[str], end: str) -> list[str]:
    """Take lines away until an end line comes.

    Args:
        lines: All lines that are left. The taken ones are removed.
        end: The end line, which is removed, too.

    Returns:
        The lines before the end line.
    """
    place = lines.index(end)
    taken = lines[:place]
    del lines[: place + 1]
    return taken


def take_while(lines: list[str], pattern: str) -> list[str]:
    """Take lines away as long as they fit.

    Args:
        lines: All lines that are left. The taken ones are removed.
        pattern: What the lines begin with.

    Returns:
        The lines without this beginning.
    """
    taken = []
    while lines and re.match(pattern, lines[0]):
        taken.append(re.sub(pattern, "", lines.pop(0), count=1))
    return taken


def take_fenced(lines: list[str]) -> Block:
    """Take a block with fixed letters or a box.

    Args:
        lines: All lines that are left.

    Returns:
        The block.
    """
    head = lines.pop(0)
    if head.startswith("```"):
        return Block("term" if head == "```term" else "plain", take_until(lines, "```"))
    kind, _, title = head.removeprefix("::: ").partition(" ")
    return Block("box", take_until(lines, ":::"), f"{kind}|{title}")


def take_block(lines: list[str]) -> Block:
    """Take the next piece of a text.

    Args:
        lines: All lines that are left. They must not begin with an empty one.

    Returns:
        The piece.
    """
    if lines[0].startswith(("```", ":::")):
        return take_fenced(lines)
    if lines[0].startswith("@"):
        kind, _, rest = lines.pop(0)[1:].partition(" ")
        return Block("listing" if kind == "list" else kind, [field.strip() for field in rest.split(" | ")])
    if lines[0].startswith("### "):
        return Block("head", [lines.pop(0)[4:]])
    return take_plain(lines)


def take_plain(lines: list[str]) -> Block:
    """Take a list, a table or a paragraph.

    Args:
        lines: All lines that are left.

    Returns:
        The piece.
    """
    for kind, pattern in (("list", "- "), ("numbers", r"\d+\. "), ("table", r"\| ")):
        if re.match(pattern, lines[0]):
            return Block(kind, take_while(lines, pattern))
    return Block("text", [" ".join(take_while(lines, r"(?=[^\s])(?!```|:::|@|### )"))])


def cut(lines: list[str]) -> list[Block]:
    """Cut a text into its pieces.

    Args:
        lines: The lines.

    Returns:
        All pieces.
    """
    left, found = list(lines), []
    while left:
        if left[0].strip():
            found.append(take_block(left))
        else:
            left.pop(0)
    return found


def read_fields(head: str) -> tuple[dict[str, str], list[str]]:
    """Read the fields at the beginning of a chapter.

    Args:
        head: The text between the two lines ``---``.

    Returns:
        The fields and the goals.
    """
    lines = head.strip().split("\n")
    goals = [line[2:] for line in lines if line.startswith("- ")]
    pairs = (line.split(": ", 1) for line in lines if ": " in line and not line.startswith("- "))
    return dict(pairs), goals


@functools.cache
def chapters() -> tuple[Chapter, ...]:
    """Read all chapters.

    Returns:
        The chapters in their order.
    """
    return tuple(read_chapter(path) for path in sorted(CHAPTERS.glob("[0-9]*.md")))


def read_chapter(path: Path) -> Chapter:
    """Read one chapter.

    Args:
        path: The text file.

    Returns:
        The chapter.
    """
    _, head, body = path.read_text(encoding="utf-8").split("---\n", 2)
    opening, *parts = re.split(r"^## ", body, flags=re.M)
    sections = [Section(part.split("\n", 1)[0], cut(part.split("\n")[1:])) for part in parts]
    sections = [Section(part.title, own_blocks(path, part.blocks)) for part in sections]
    return Chapter(int(path.name[:2]), *read_fields(head), cut(opening.split("\n")), sections)


def own_blocks(path: Path, blocks: list[Block]) -> list[Block]:
    """Write the name of the program into the blocks that belong to it.

    Args:
        path: The text file of the chapter.
        blocks: Blocks of the chapter.

    Returns:
        The same blocks. The first field of some of them is now the folder of the program.
    """
    name = project.program_of(int(path.name[:2])).name
    return [Block(it.kind, [name, *filter(None, it.lines)]) if it.kind in OWN else it for it in blocks]


def number_of(key: str) -> int:
    """Find the number of a chapter.

    Args:
        key: Its key.

    Returns:
        The number.
    """
    return next(chapter.number for chapter in chapters() if chapter.fields["key"] == key)


# ---------------------------------------------------------------------------
# Parts of programs
# ---------------------------------------------------------------------------


def find_line(lines: list[str], words: str, after: int = 0) -> int:
    """Find the line that begins with some words.

    Args:
        lines: The lines.
        words: The first words of the line.
        after: Where to begin.

    Returns:
        Index of the line.

    Raises:
        ValueError: If there is no such line.
    """
    for index in range(after, len(lines)):
        if re.sub(r"\s+", " ", lines[index].strip()).startswith(words):
            return index
    raise ValueError(f"no line begins with {words}")


def listing_range(fields: list[str]) -> tuple[int, int]:
    """Find the lines that a listing shows.

    Args:
        fields: Path of the file, first words of the first line, and of the last line.

    Returns:
        Numbers of the first and the last line.
    """
    path, begin, end = fields
    lines = (project.folder_of(path)).read_text(encoding="utf-8").split("\n")
    first = find_line(lines, begin)
    last = lines.index(end, first) if end == "}" else find_line(lines, end, first)
    return first + 1, last + 1


def listing_text(fields: list[str]) -> str:
    """Read the lines that a listing shows.

    Args:
        fields: Path of the file, first words of the first line, and of the last line.

    Returns:
        The code.
    """
    first, last = listing_range(fields)
    lines = (project.folder_of(fields[0])).read_text(encoding="utf-8").split("\n")
    return "\n".join(lines[first - 1 : last])


def cells(row: str) -> list[str]:
    """Cut a row of a table.

    Args:
        row: The row without its first line.

    Returns:
        The cells.
    """
    return [cell.strip().replace("\\|", "|") for cell in re.split(r"(?<!\\)\|", row)[:-1]]
