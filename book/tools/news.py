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
# File:    news.py
# Desc:    Find out what is new in a program.
# Created: 2026
"""Find out what is new in a program.

The programs of the course grow from week to week. The book first shows only
the lines that no program before had, and after that the complete program.

    python book/tools/news.py
"""

from __future__ import annotations

import functools
import itertools
import json
import re
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import project
import source
import walk
import words

#: Folder of the recordings. The words are kept there, too.
SESSIONS = project.ROOT / "book" / "sessions"
#: Codes of the lines, by the file and the function that they stand in.
Codes = dict[tuple[str, str], tuple[str, ...]]


@functools.cache
def codes(folder: Path) -> Codes:
    """Read all lines of a program without the comments.

    Args:
        folder: Folder of the program.

    Returns:
        The lines of each function. Lines outside of all functions have an empty name.
    """
    known, found = words.names(folder), {}
    for path in source.files(folder):
        for line in walk.explain(path, known):
            key = (path.name, line.function)
            found[key] = (*found.get(key, ()), line.code)
    return found


def older(folder: Path) -> list[Codes]:
    """Read all programs before this one.

    Args:
        folder: Folder of the program.

    Returns:
        Their lines.
    """
    return [codes(path) for path in project.programs() if path.name < folder.name]


def is_new(line: words.Line, name: str, own: Codes, before: list[Codes]) -> bool:
    """Check if no program before has a line.

    Args:
        line: The line with its words.
        name: Name of its file.
        own: All lines of the program.
        before: All lines of the programs before.

    Returns:
        Whether it is new. A function is new as a whole, if one of its lines is.
    """
    key = (name, line.function)
    if line.function:
        return not any(it.get(key) == own[key] for it in before)
    return not any(line.code in it.get(key, ()) for it in before)


def is_changed(key: tuple[str, str], before: list[Codes]) -> bool:
    """Check if the reader knows another form of a function.

    Args:
        key: File and name of the function.
        before: All lines of the programs before.

    Returns:
        Whether a program before has it.
    """
    return any(key in it for it in before)


def title(line: words.Line, name: str, before: list[Codes]) -> str:
    """Name a new piece.

    Args:
        line: Its first line.
        name: Name of its file.
        before: All lines of the programs before.

    Returns:
        The name.
    """
    if not line.function:
        return "New lines" if any(key[0] == name for it in before for key in it) else "The beginning"
    changed = is_changed((name, line.function), before)
    return f"The function `{line.function}`" + (", changed" if changed else "")


def top(texts: list[str], first: int, last: int) -> int:
    """Find the comment above a line.

    Args:
        texts: All lines of the file.
        first: Number of the line.
        last: Number of the last line of code above it.

    Returns:
        Number of the first line of the comment, or of the line itself.
    """
    while first - 1 > last and texts[first - 2]:
        first -= 1
    return first


def groups(path: Path, folder: Path) -> list[list[words.Line]]:
    """Put new lines together that follow each other.

    Args:
        path: The file.
        folder: Folder of its program.

    Returns:
        The groups. Each one belongs to one function, or to none.
    """
    own, before = codes(folder), older(folder)
    lines = walk.explain(path, words.names(folder))
    marked = [(line.function, is_new(line, path.name, own, before), line) for line in lines]
    found = itertools.groupby(marked, key=lambda it: it[:2])
    return [[line for *_, line in group] for (_, new), group in found if new]


def pieces(path: Path, folder: Path) -> list[dict[str, object]]:
    """Cut the new lines of a file into pieces.

    Args:
        path: The file.
        folder: Folder of its program.

    Returns:
        First and last line, title and rows of each piece.
    """
    texts, before = path.read_text(encoding="utf-8").rstrip("\n").split("\n"), older(folder)
    known = words.names(folder) | words.names_of(path)
    ends = [0, *(line.last for line in walk.explain(path, known))]
    return [{"first": top(texts, group[0].first, max(end for end in ends if end < group[0].first)),
             "last": group[-1].last, "title": title(group[0], path.name, before),
             "rows": [row for line in group for row in source.split(line, texts, known)]}
            for group in groups(path, folder)]


def news(folder: Path) -> dict[str, list[dict[str, object]]]:
    """Collect everything that is new in a program.

    Args:
        folder: Folder of the program.

    Returns:
        The new pieces of each file. Files without new lines are left out.
    """
    found = {path.name: pieces(path, folder) for path in source.files(folder)}
    return {name: parts for name, parts in found.items() if parts}


def gone(folder: Path) -> list[str]:
    """List what the program of the week before had, and this one has not.

    Args:
        folder: Folder of the program.

    Returns:
        The names, or nothing if a new part of the course begins.
    """
    number = project.number_of(folder.name)
    if number == project.part_of(number).first:
        return []
    own, before = codes(folder), codes(project.program_of(number - 1))
    files = {name for name, _ in own}
    lost = [name for name, _ in dict.fromkeys((name, "") for name, _ in before if name not in files)]
    parts = [(name, function) for name, function in before if name in files and (name, function) not in own]
    return lost + [f"{function} in {name}" for name, function in parts]


def change(name: str, folder: Path, parts: list[dict[str, object]]) -> str:
    """Say what is new in a file.

    Args:
        name: Name of the file.
        folder: Folder of the program.
        parts: The new pieces of the file.

    Returns:
        ``new``, or the functions that are new or have changed.
    """
    if not any(key[0] == name for it in older(folder) for key in it):
        return "new"
    found = [match[1] for it in parts if (match := re.search(r"(`\w+`)", it["title"]))]
    return f"new or changed: {', '.join(dict.fromkeys(found)) or 'some lines'}"


def words_of(folder: Path) -> dict[str, object]:
    """Collect all words about a program.

    Args:
        folder: Folder of the program.

    Returns:
        The pieces of the program, of its new lines and of the solutions, and what is gone.
    """
    fresh = news(folder)
    found = {"source": source.program(folder), "solutions": source.solutions(folder), "news": fresh}
    found["answers"] = answers(folder)
    return found | {"gone": gone(folder), "changes": {name: change(name, folder, it) for name, it in fresh.items()}}


def refresh(folder: Path) -> None:
    """Write the words of a program into its recording again.

    Args:
        folder: Folder of the program.
    """
    path = SESSIONS / f"{folder.name}.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    known = words.names(folder)
    data["walks"] = {name: walk.explain(folder / name, known) for name in data["walks"]}
    data |= {"texts": texts(folder)} | words_of(folder)
    path.write_text(json.dumps(data, separators=(",", ":"), ensure_ascii=False), encoding="utf-8", newline="\n")


def answers(folder: Path) -> dict[str, list[str]]:
    """Read all solutions of a program.

    Args:
        folder: Folder of the program.

    Returns:
        The lines of each solution.
    """
    found = sorted((folder / "answers").glob("*.c"))
    return {path.stem: path.read_text(encoding="utf-8").rstrip("\n").split("\n") for path in found}


def texts(folder: Path) -> dict[str, list[str]]:
    """Read all files of a program.

    Args:
        folder: Folder of the program.

    Returns:
        The lines of each file.
    """
    return {path.name: path.read_text(encoding="utf-8").rstrip("\n").split("\n") for path in source.files(folder)}


if __name__ == "__main__":
    with ProcessPoolExecutor(8) as pool:
        print("Words for every line of", len(list(pool.map(refresh, project.programs()))), "programs")
