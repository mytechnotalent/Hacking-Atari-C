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
# File:    walk.py
# Desc:    Go through a program line by line.
# Created: 2026
"""Go through a program line by line, and collect the words for each line."""

from __future__ import annotations

import re
from collections.abc import Iterator
from pathlib import Path

import assembly
import words

#: A question or a loop without brackets around the next part.
ALONE = re.compile(r"(?:\}? ?else )?(?:if|for|while) \(.*\)$|else$")
#: The first line of a function, and its name.
HEAD = re.compile(r"(?:static )?(?:void|unsigned char)(?: __fastcall__)? (\w+)\(.*\) \{$")


def pieces(lines: list[str]) -> Iterator[tuple[int, int, str]]:
    """Put code that goes over several lines together.

    Args:
        lines: Lines of a C file.

    Yields:
        The first and last number and the code.
    """
    start, code = 0, ""
    for number, line in enumerate(strip_comments(lines), 1):
        start, code = (start, f"{code} {line}") if code else (number, line)
        if code and is_whole(code):
            yield start, number, tidy(code)
            code = ""


def tidy(code: str) -> str:
    """Take away the spaces that come from joining lines.

    Args:
        code: The joined code.

    Returns:
        The same code with single spaces.
    """
    return re.sub(r"(?<=[({]) | (?=[)}];?$)", "", re.sub(r"\s+", " ", code)) if code != "}" else code


def strip_comments(lines: list[str]) -> list[str]:
    """Empty all lines that are only comments.

    Args:
        lines: Lines of a C file.

    Returns:
        As many lines, without comments and spaces at the ends.
    """
    text = re.sub(r"/\*.*?\*/", lambda found: "\n" * found.group(0).count("\n"), "\n".join(lines), flags=re.S)
    return [line.strip() for line in text.split("\n")]


def is_whole(code: str) -> bool:
    """Check if a piece of code is complete.

    Args:
        code: The code so far.

    Returns:
        Whether nothing is missing.
    """
    if code.count("(") != code.count(")") or " = {" in code and code[-1] != ";":
        return False
    return code[-1] in ";{}" or code.startswith("#") or bool(ALONE.match(code))


def part_name(code: str) -> str:
    """Say what begins with an open bracket.

    Args:
        code: The code.

    Returns:
        Words for it.
    """
    if head := HEAD.match(code):
        return f"the function `{head[1]}`"
    return "the loop, back to its beginning" if code.startswith(("for", "while", "do")) else "this part"


def closing(code: str, open_parts: list[str]) -> str:
    """Remember what is open, and say what a bracket closes.

    Args:
        code: The code.
        open_parts: Everything that is open now.

    Returns:
        The part that ends with this code, or nothing.
    """
    ended = open_parts.pop() if code.startswith("}") and open_parts else ""
    if code.endswith("{"):
        open_parts.append(part_name(code))
    return ended


def explain_c(lines: list[str], known: dict[str, str]) -> Iterator[words.Line]:
    """Explain every line of a C file.

    Args:
        lines: The lines.
        known: What the comments say about each name.

    Yields:
        Every piece of code with its words.
    """
    open_parts: list[str] = []
    function = ""
    for first, last, code in pieces(lines):
        head = HEAD.match(code)
        function = head[1] if head else function if open_parts else ""
        ended = closing(code, open_parts)
        yield words.Line(first, last, code, words.say(code, known, ended), function)


def explain(path: Path, known: dict[str, str]) -> list[words.Line]:
    """Explain every line of a file.

    Args:
        path: The file.
        known: What the comments say about each name.

    Returns:
        Every piece of code with its words.
    """
    if path.suffix == ".s":
        return list(assembly.explain(path, known))
    lines = path.read_text(encoding="utf-8").rstrip("\n").split("\n")
    return list(explain_c(lines, known | words.names_of(path)))
