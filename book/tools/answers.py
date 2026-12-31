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
# File:    answers.py
# Desc:    Put a solution of the book into a copy of its program.
# Created: 2026
r"""Put a solution of the book into a copy of its program.

A solution holds only the parts that change. ``/* FILE: keeper.c */`` says to
which file the next parts belong. A part with a name that the file knows takes
the place of the old one. A new part goes in front of the part that follows it
in the solution. ``/* REMOVE: Shift Test */`` takes out parts that nobody uses
any more, because the compiler does not accept them.

    python answers.py FOLDER SOLUTION
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

#: The line that names a file.
FILE = re.compile(r"^/\* FILE: (\S+) \*/\n", re.M)
#: The line that names parts to take out.
REMOVE = re.compile(r"^/\* REMOVE: ([^*]+) \*/\n", re.M)
#: A comment that belongs to the part below it.
COMMENT = r"(?:/\*\*(?:(?!\*/).)*\*/\n)?"
#: A constant.
CONSTANT = r"#define (?P<constant>\w+)[^\n]*\n"
#: A function with its body.
FUNCTION = r"(?:static |unsigned |void |char |__fastcall__ )+(?P<function>\w+)\([^;{]*\) \{\n.*?\n\}\n"
#: A variable, a table or a prototype.
VARIABLE = (
    r"(?:static |const |extern |unsigned |signed |char |int |void |__fastcall__ )+"
    r"(?P<variable>\w+)(?:\[[^\]]*\])?[^;]*;(?: /\*[^\n]*)?\n"
)
#: Any part of a C file.
PART = re.compile(f"^{COMMENT}(?:{CONSTANT}|{FUNCTION}|{VARIABLE})", re.M | re.S)


def parts(text: str) -> dict[str, str]:
    """Cut a C file into its parts.

    Args:
        text: The C code.

    Returns:
        The text of each part by its name.
    """
    return {next(name for name in found.groups() if name): found.group(0) for found in PART.finditer(text)}


def put_new(text: str, code: str, after: list[str]) -> str:
    """Put a new part in front of the next part that the file knows.

    Args:
        text: The C file.
        code: The new part.
        after: Names of all parts that follow in the solution.

    Returns:
        The changed file.
    """
    known = parts(text)
    place = next((known[name] for name in after if name in known), "")
    if not place:
        return f"{text}\n{code}"
    return text.replace(place, f"{code}{'' if code.startswith('/**') and '{' not in code else chr(10)}{place}", 1)


def change(text: str, solution: str) -> str:
    """Put all parts of a solution into one file.

    Args:
        text: The C file.
        solution: The parts.

    Returns:
        The changed file.
    """
    for name in " ".join(REMOVE.findall(solution)).split():
        text = re.sub(re.escape(parts(text)[name]) + r"\n?", "", text, count=1)
    new = parts(solution)
    for place, (name, code) in enumerate(new.items()):
        old = parts(text).get(name)
        text = text.replace(old, code, 1) if old else put_new(text, code, list(new)[place + 1 :])
    return text


def apply(folder: Path, solution: str) -> None:
    """Put a solution into a folder.

    Args:
        folder: Copy of the program.
        solution: Text of the solution.
    """
    pieces = FILE.split(solution)
    for name, body in zip(pieces[1::2], pieces[2::2]):
        path = folder / name
        old = path.read_text(encoding="utf-8") if path.exists() else None
        new = change(old, body) if old else body.lstrip("\n")
        assert new != old, f"this solution changes nothing in {name}"
        path.write_text(new, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    apply(Path(sys.argv[1]), Path(sys.argv[2]).read_text(encoding="utf-8"))
