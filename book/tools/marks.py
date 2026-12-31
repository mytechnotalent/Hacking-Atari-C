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
# File:    marks.py
# Desc:    Turn the blocks of a chapter into Markdown for GitHub.
# Created: 2026
"""Turn the blocks of a chapter into Markdown for GitHub."""

from __future__ import annotations

import functools
import json
import re
import shutil
from collections.abc import Callable
from pathlib import Path

import pages
import project
import source
from pages import Block

#: A new word, or the number of a chapter.
MARK = re.compile(r"\[\[([^\]]+)\]\]|\{(ch|Ch|n):([\w-]+)\}")
#: Name of each kind of box.
BOXES = {"predict": "Stop and predict", "watch": "Watch out", "deeper": "Look deeper", "note": "Remember"}
#: Folder of the recordings and of the words for every line.
SESSIONS = project.ROOT / "book" / "sessions"
#: What each file of the programs is for.
FILES = json.loads((Path(__file__).parent / "week" / "files.json").read_text(encoding="utf-8"))
#: Language of each kind of file, for the colors on GitHub.
LANGUAGES = {".c": "c", ".h": "c", ".s": "nasm"}


def mark(found: re.Match[str]) -> str:
    """Turn one mark into Markdown.

    Args:
        found: The mark.

    Returns:
        A bold word, a number or a link to a week.
    """
    word, kind, key = found.groups()
    if word:
        return f"**{word}**"
    number = pages.number_of(key)
    title = {"n": "", "ch": "chapter ", "Ch": "Chapter "}[kind]
    return f"[{title}{number}](../WEEK{number:02}/WEEK{number:02}.md)" if title else str(number)


def inline(text: str) -> str:
    """Turn one line into Markdown.

    Args:
        text: The line with its marks.

    Returns:
        The same for GitHub.
    """
    return MARK.sub(mark, text)


def fence(language: str, lines: list[str]) -> str:
    """Make a block with fixed letters.

    Args:
        language: Name of the language.
        lines: The lines.

    Returns:
        The block.
    """
    return "\n".join([f"```{language}", *lines, "```"])


def table(rows: list[list[str]]) -> str:
    """Make a table with straight columns.

    Args:
        rows: The cells. The first row is the headline.

    Returns:
        The table.
    """
    rows = [[inline(cell).replace("|", "\\|") for cell in row] for row in rows]
    rows[0] = [f"**{cell}**" if cell else "" for cell in rows[0]]
    widths = [max(3, *map(len, column)) for column in zip(*rows)]
    rows.insert(1, ["-" * width for width in widths])
    return "\n".join("| " + " | ".join(map(str.ljust, row, widths)) + " |" for row in rows)


def dots(block: Block) -> str:
    """Draw a sprite with letters.

    Args:
        block: The bytes as hex digits.

    Returns:
        The picture.
    """
    rows = [f"{int(byte, 16):08b}" for byte in block.lines[0].split()]
    return fence("text", [row.replace("0", ". ").replace("1", "# ").rstrip() for row in rows])


def listing(block: Block) -> str:
    """Show a part of a program.

    Args:
        block: Path, first line and last line.

    Returns:
        A link to the file and the code.
    """
    path = Path(block.lines[0])
    code = pages.listing_text(block.lines).split("\n")
    return f"**A look into [`{path.name}`]({path.as_posix()}):**\n\n{fence(LANGUAGES[path.suffix], code)}"


def words_table(rows: list[list[str]]) -> str:
    """Make the table with every line in words. It has no spaces to fill the columns.

    Args:
        rows: Number, code and words of each line.

    Returns:
        The table.
    """
    cells = [[number, f"`{code}`", inline(words)] for number, code, words in rows]
    body = [[cell.replace("|", "\\|") for cell in row] for row in cells]
    lines = [["**Line**", "**Code**", "**What it does**"], ["---"] * 3, *body]
    return "\n".join(f"| {' | '.join(row)} |" for row in lines)


def in_words(path: Path, first: int, last: int, rows: list[list[str]]) -> str:
    """Show code in one block, and below it every line of it in words.

    Args:
        path: The file.
        first: Number of the first line.
        last: Number of the last line.
        rows: Number, code and words of each line.

    Returns:
        The code and the table.
    """
    texts = path.read_text(encoding="utf-8").rstrip("\n").split("\n")
    code = fence(LANGUAGES[path.suffix], texts[first - 1 : last])
    return f"{code}\n\n**Every line in words:**\n\n{words_table(rows)}"


def whole_file(path: Path, pieces: list[dict[str, object]]) -> str:
    """Show a whole file in one block.

    Args:
        path: The file.
        pieces: Its pieces, as ``source.py`` made them.

    Returns:
        The headline, the code and the words for every line.
    """
    rows = [row for piece in pieces for row in piece["rows"]]
    head = f"#### File: [`{path.name}`]({path.parent.name}/{path.name})"
    return f"{head}\n\n{in_words(path, 1, pieces[-1]['last'], rows)}"


def file_table(folder: Path, names: list[str]) -> str:
    """List the files of a program, and say what is new.

    Args:
        folder: Folder of the program.
        names: Names of the files.

    Returns:
        The table.
    """
    changes = session(folder.name)["changes"]
    rows = [[f"[`{it}`]({folder.name}/{it})", FILES[it], changes.get(it, "same as before")] for it in names]
    return table([["File", "What it is", "This week"], *rows])


def whole_program(folder: Path) -> str:
    """Show the complete program of a week, file by file, with every line in words.

    Args:
        folder: Folder of the program.

    Returns:
        All files. The new ones come first, and no line is left out.
    """
    files = source.program(folder)
    lines = sum((folder / name).read_text(encoding="utf-8").count("\n") for name in files)
    names = sorted(files, key=lambda name: name not in session(folder.name)["changes"])
    shown = (whole_file(folder / name, files[name]) for name in names)
    return "\n\n".join([WHOLE.format(lines, folder.name), file_table(folder, names), *shown])


@functools.cache
def session(name: str) -> dict[str, object]:
    """Read the recording of a program.

    Args:
        name: Name of the folder of the program.

    Returns:
        Everything that is known about it.
    """
    return json.loads((SESSIONS / f"{name}.json").read_text(encoding="utf-8"))


def all_code(block: Block) -> str:
    """Show the complete program in the middle of a chapter.

    Args:
        block: Name of the folder of the program.

    Returns:
        All files. No line is left out.
    """
    return whole_program(project.folder_of(block.lines[0]))


def see(block: Block) -> str:
    """Show the variables at the end of a program.

    Args:
        block: Name of the folder of the program.

    Returns:
        The commands and a table with each byte.
    """
    end = session(block.lines[0])["end"]
    lines = [f"PS> .\\book\\build_chapter.ps1 {project.number_of(block.lines[0])} -Step"]
    lines.append(f"> stepWhile {end['wait']}")
    rows = [[f"`${place:02X}`", f"`{name}`", str(value), f"`{value:02X}`"] for place, name, value in end["rows"]]
    words = "The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:"
    return f"{fence('powershell', lines)}\n\n{words}\n\n{table([list(SEE), *rows])}"


def hack(block: Block) -> str:
    """Show which bytes to change in the finished cartridge.

    Args:
        block: Name of the folder of the program, place, old bytes and new bytes.

    Returns:
        The bytes before and after, and the command.
    """
    found = json.loads((SESSIONS / "hacks.json").read_text(encoding="utf-8"))[" | ".join(block.lines)]
    first = found["address"]
    place = f"The address is `${first:04X}`. In the cartridge this is byte `0x{first - 0xF000:03X}`."
    code = fence("text", ["before", *found["before"], "", "after", *found["after"]])
    return f"{place}\n\n{code}\n\n{fence('powershell', [f'PS> {hack_command(block, found)}'])}"


def hack_command(block: Block, found: dict[str, object]) -> str:
    """Write the command for a hack.

    Args:
        block: Name of the folder of the program, place, old bytes and new bytes.
        found: Address and bytes.

    Returns:
        The command.
    """
    place = f"-At 0x{found['address'] - 0xF000:03X} -Old \"{found['old']}\" -New \"{found['new']}\""
    return f".\\book\\build_chapter.ps1 {project.number_of(block.lines[0])} {place} -Run"


def all_solutions(folder: Path) -> str:
    """Show the solutions of the exercises, with every line in words.

    Args:
        folder: Folder of the program.

    Returns:
        All solutions, or nothing if there are none.
    """
    head = "### File: [`answers/{0}`]({1}/answers/{0})\n\n{2}"
    shown = []
    for name, parts in source.solutions(folder).items():
        path = folder / "answers" / f"{name}.c"
        words = "\n\n".join(in_words(path, it["first"], it["last"], it["rows"]) for it in parts)
        shown.append(head.format(path.name, folder.name, words))
    return "\n\n".join(shown)


def box(block: Block) -> str:
    """Make a box.

    Args:
        block: Its lines and its title.

    Returns:
        A quote with a bold title.
    """
    kind, _, title = block.title.partition("|")
    text = "\n\n".join(MAKERS[part.kind](part) for part in pages.cut(block.lines))
    return "\n".join(f"> {line}".rstrip() for line in f"**{title or BOXES[kind]}**\n\n{text}".split("\n"))


def term(block: Block) -> str:
    """Show lines for the terminal.

    Args:
        block: The lines.

    Returns:
        The block with the sign of PowerShell.
    """
    return fence("powershell", [re.sub(r"^> ", "PS> ", line) for line in block.lines])


#: Headline of the table with the variables.
SEE = ("Address", "Variable", "Number", "In the debugger")
#: Words above a complete program.
WHOLE = (
    "Here is the **complete** program: {0} lines, in the folder [`{1}`]({1}). You see every file as a whole, in one"
    " block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them."
)
#: How each kind of block is made. Pictures need a place, so ``Figures`` makes them.
MAKERS: dict[str, Callable[[Block], str]] = {
    "text": lambda block: inline(block.lines[0]),
    "head": lambda block: f"### {inline(block.lines[0])}",
    "list": lambda block: "\n".join(f"- {inline(line)}" for line in block.lines),
    "numbers": lambda block: "\n".join(f"{n}. {inline(line)}" for n, line in enumerate(block.lines, 1)),
    "plain": lambda block: fence("text", block.lines),
    "table": lambda block: table([pages.cells(row) for row in block.lines]),
    "term": term,
    "box": box,
    "dots": dots,
    "listing": listing,
    "all": all_code,
    "hack": hack,
    "see": see,
}


class Figures:
    """Pictures of one week."""

    def __init__(self, folder: Path) -> None:
        """Begin with no pictures.

        Args:
            folder: Folder of the week.
        """
        self.folder = folder
        self.count = 0

    def add(self, block: Block) -> str:
        """Copy a picture into the week.

        Args:
            block: Name of the file, the words below it, and its width.

        Returns:
            The picture and its words.
        """
        return f"![Figure](img/{self.copy(block.lines[0])})\n\n*{inline(block.lines[1])}*"

    def copy(self, name: str) -> str:
        """Copy a file into the week.

        Args:
            name: Name of the file.

        Returns:
            Its new name.
        """
        self.count += 1
        source = pages.ART / name
        path = self.folder / "img" / f"{self.folder.name}-FIG{self.count:02}{source.suffix}"
        path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, path)
        return path.name

    def gallery(self, block: Block) -> str:
        """Show the screenshots of a week, two in a row.

        Args:
            block: Beginning of the file names, and the words below each one.

        Returns:
            A table for each row.
        """
        name, *words = block.lines
        cells = [(f"![Stella](img/{self.copy(f'{name}_{n}.png')})", f"*{inline(it)}*") for n, it in enumerate(words, 1)]
        rows = (cells[place : place + 2] for place in range(0, len(cells), 2))
        return "\n\n".join(self.row(row) for row in rows)

    @staticmethod
    def row(cells: list[tuple[str, str]]) -> str:
        """Put pictures next to each other.

        Args:
            cells: The pictures and their words.

        Returns:
            The table.
        """
        pictures, words = zip(*cells)
        lines = (pictures, (":---:",) * len(cells), words)
        return "\n".join(f"| {' | '.join(line)} |" for line in lines)

    def blocks(self, blocks: list[Block]) -> str:
        """Turn several blocks into Markdown.

        Args:
            blocks: The blocks.

        Returns:
            The text.
        """
        makers = MAKERS | {"shot": self.add, "shots": self.gallery}
        return "\n\n".join(makers[it.kind](it) for it in blocks)
