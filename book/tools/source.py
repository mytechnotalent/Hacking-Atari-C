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
# File:    source.py
# Desc:    Cut a program into pieces, with words for every single line.
# Created: 2026
"""Cut a program into pieces, with words for every single line.

The book and the notebooks show every file of every program. After each piece
of code stands a table with every line of it in words.
"""

from __future__ import annotations

import re
from collections.abc import Iterator
from pathlib import Path

import tables
import walk
import words

#: Files of a program.
KINDS = (".c", ".h", ".s")
#: Words for the comment at the top of every file.
LICENSE = (
    "The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments."
)
#: The first line of a table with numbers.
TABLE = re.compile(r"(?:static )?const .*?\b(g_\w+)\[\w*\] =")
#: What the signs of C mean.
SIGNS = (
    (re.compile(r"&&"), "`&&` means “and”: both sides must be true."),
    (re.compile(r"\|\|"), "`||` means “or”: it is enough if one side is true."),
    (re.compile(r"=="), "`==` asks if both sides are the same."),
    (re.compile(r"!="), "`!=` asks if both sides are different."),
    (re.compile(r"<="), "`<=` means: smaller, or the same."),
    (re.compile(r">="), "`>=` means: bigger, or the same."),
    (re.compile(r"(?<![!=])!(?=[\w(])"), "`!` turns the answer around: 0 becomes 1, and everything else becomes 0."),
    (re.compile(r"(?<!&)& "), "`&` keeps only the bits that are 1 on both sides."),
    (re.compile(r"(?<!\|)\| "), "`|` puts the bits of both sides together."),
    (re.compile(r"\? .*:"), "Before `?` stands a question. If the answer is yes,"
     " the value in front of `:` is taken, else the one behind it."),
)
#: Signs that move bits, and the number of places.
SHIFT = re.compile(r"(<<|>>)=? (\d)")
#: A comment of one line, or the end of a longer one, inside of a function.
REASON = re.compile(r"/\*(?!\*) (.*) \*/$")
#: How a question goes on in the next line.
MORE = {
    "&&": "The question goes on. `&&` means “and”: this part must be true as well.",
    "||": "The question goes on. `||` means “or”: it is enough if one of the parts is true.",
}
#: One line of the source: its number, the code, and the words.
Row = tuple[str, str, str]


def files(folder: Path) -> list[Path]:
    """List all files of a program.

    Args:
        folder: Folder of the program.

    Returns:
        ``main.c`` first, then the others by their names.
    """
    found = [path for path in sorted(folder.iterdir()) if path.suffix in KINDS]
    return sorted(found, key=lambda path: path.name != "main.c")


def join_word(code: str) -> str:
    """Say how a line belongs to the line above.

    Args:
        code: The line.

    Returns:
        A sentence.
    """
    if code.startswith("? "):
        return "This belongs to the line above. If the answer is yes, this is taken."
    if code.startswith(": "):
        return "This belongs to the line above. If the answer is no, this is taken."
    return "This belongs to the line above."


def goes_on(before: str, code: str, known: dict[str, str]) -> str:
    """Explain a line that goes on with the line above.

    Args:
        before: The line above.
        code: The line.
        known: What the comments say about each name.

    Returns:
        The words.
    """
    if found := re.match(r"unsigned char (\w+)\)( \{|;)$", code):
        return f"One more number that the function gets: `{found[1]}`, one byte."
    begin = MORE.get(before[-2:]) or join_word(code)
    return begin + words.about(code, known)


def say_signs(code: str) -> str:
    """Explain the signs of a line.

    Args:
        code: The line.

    Returns:
        One sentence for each kind of sign.
    """
    if code.startswith("#include"):
        return ""
    found = [text for pattern, text in SIGNS if pattern.search(code)]
    for sign, places in SHIFT.findall(code):
        way, does = ("left", "multiplies by") if sign == "<<" else ("right", "divides by")
        found.append(f"`{sign} {places}` moves all bits {places} to the {way}. That {does} {2 ** int(places)}.")
    return "".join(f" {text}" for text in found)


def reason(texts: list[str], number: int) -> str:
    """Read the comment that stands above a line inside of a function.

    Args:
        texts: All lines of the file.
        number: Number of the line.

    Returns:
        A sentence, or nothing.
    """
    above, text = number - 1, ""
    while above and texts[above - 1].startswith(" ") and re.match(r"\s+(/\*|\*|\w).*", texts[above - 1]):
        text = f"{texts[above - 1].strip()} {text}".strip()
        if text.startswith("/*") or texts[above - 1].endswith(";"):
            break
        above -= 1
    found = REASON.match(re.sub(r" \* (?!/)", " ", text))
    return f" The comment above it says why: {found[1].rstrip('.')}." if found else ""


def extra(line: words.Line, texts: list[str]) -> str:
    """Explain the signs of a line, and why it is there.

    Args:
        line: The piece with its words.
        texts: All lines of the file.

    Returns:
        The sentences.
    """
    whole = line.code if line.function or " = " in line.code else ""
    return say_signs(whole) + reason(texts, line.first)


def split(line: words.Line, texts: list[str], known: dict[str, str]) -> Iterator[Row]:
    """Give every line of a piece of code its own words.

    Args:
        line: The piece with its words.
        texts: All lines of the file.
        known: What the comments say about each name.

    Yields:
        One row for each line.
    """
    lines = [text.strip() for text in texts[line.first - 1 : line.last]]
    if found := TABLE.match(lines[0]):
        yield from split_table(line, lines, known, found[1])
        return
    first = line.code if line.first == line.last else lines[0]
    yield str(line.first), first, line.words + extra(line, texts)
    for number, (before, code) in enumerate(zip(lines, lines[1:]), line.first + 1):
        yield str(number), code, goes_on(before, code, known)


def say_comment(code: str) -> str:
    """Say what the comment in a line of a table means.

    Args:
        code: The line.

    Returns:
        A sentence, or nothing if there is no comment.
    """
    found = re.search(r"/\* (.*) \*/", code)
    if not found:
        return ""
    begin = "A comment. The next lines are for" if code.startswith("/*") else " The comment says what it is:"
    return f"{begin} {found[1]}."


def split_table(line: words.Line, lines: list[str], known: dict[str, str], name: str) -> Iterator[Row]:
    """Give every line of a table its own words.

    Args:
        line: The table with its words.
        lines: Its lines.
        known: What the comments say about each name.
        name: Its name.

    Yields:
        One row for each line.
    """
    for number, (code, part) in enumerate(zip(lines, tables.parts(name, lines))):
        text = (tables.say(part, known) if part.values else "") + say_comment(code)
        begin = line.words if number == 0 else ""
        yield str(line.first + number), code, f"{begin} {text}".strip()


def starts(rows: list[words.Line], texts: list[str]) -> list[int]:
    """Find where the pieces of a file begin.

    Args:
        rows: All lines of code with their words.
        texts: All lines of the file.

    Returns:
        The number of the first line of each piece, with the comment above it.
    """
    found = [1]
    for before, row in zip(rows, rows[1:]):
        if before.function != row.function:
            first = row.first
            while first > 1 and texts[first - 2] and first - 1 > before.last:
                first -= 1
            found.append(first)
    return found


def title(rows: list[words.Line], number: int) -> str:
    """Name a piece of a file.

    Args:
        rows: Its lines.
        number: Its place in the file, from 0.

    Returns:
        The name.
    """
    if name := rows[0].function:
        return f"The function `{name}`"
    return "The beginning of the file" if number == 0 else "Between the functions"


def pieces(path: Path, known: dict[str, str]) -> list[dict[str, object]]:
    """Cut one file into pieces.

    Args:
        path: The file.
        known: What the comments say about each name.

    Returns:
        First and last line, title and rows of each piece.
    """
    texts = path.read_text(encoding="utf-8").rstrip("\n").split("\n")
    rows, known = walk.explain(path, known), known | words.names_of(path)
    begins, ends = starts(rows, texts), [*starts(rows, texts)[1:], len(texts) + 1]
    groups = [[row for row in rows if first <= row.first < after] for first, after in zip(begins, ends)]
    made = [[item for row in group for item in split(row, texts, known)] for group in groups]
    made[0][:0] = [("1–5", "MIT License", LICENSE)] if "MIT License" in texts[1] else []
    names = [title(group, number) for number, group in enumerate(groups)]
    return as_pieces(begins, [last_line(texts, after) for after in ends], names, made)


def as_pieces(*columns: list[object]) -> list[dict[str, object]]:
    """Put the parts of all pieces together.

    Args:
        *columns: First lines, last lines, titles and rows.

    Returns:
        One dictionary for each piece.
    """
    return [dict(zip(("first", "last", "title", "rows"), it)) for it in zip(*columns)]


def last_line(texts: list[str], after: int) -> int:
    """Find the last line of a piece that is not empty.

    Args:
        texts: All lines of the file.
        after: Number of the first line of the next piece.

    Returns:
        Its number.
    """
    last = after - 1
    while not texts[last - 1]:
        last -= 1
    return last


def program(folder: Path) -> dict[str, list[dict[str, object]]]:
    """Cut a whole program into pieces.

    Args:
        folder: Folder of the program.

    Returns:
        The pieces of each file.
    """
    known = words.names(folder)
    return {path.name: pieces(path, known) for path in files(folder)}


def solutions(folder: Path) -> dict[str, list[dict[str, object]]]:
    """Cut the solutions of the exercises into pieces.

    Args:
        folder: Folder of the program.

    Returns:
        The pieces of each solution.
    """
    known = words.names(folder)
    return {path.stem: pieces(path, known) for path in sorted((folder / "answers").glob("*.c"))}
