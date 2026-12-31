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
# File:    words.py
# Desc:    Say in words what a line of a C program does.
# Created: 2026
"""Say in words what a line of a C program does.

The words are made from the code itself and from its comments, so they always
fit to the program. A line that nothing here understands stops the build.
"""

from __future__ import annotations

import re
from pathlib import Path
from typing import NamedTuple

#: A comment and the name that stands below it.
NAMED = re.compile(
    r"/\*\*((?:(?!\*/).)*)\*/\n"
    r"(?:#define (\w+)(?: ([^\n]*))?|[\w ]*?\b(\w+)(?:\[[^\]]*\])?(?:\(| =|;))",
    re.S,
)
#: Any name in a line of code.
NAME = re.compile(r"\b(?:TIA|RIOT)\.\w+|\b[A-Za-z_]\w+\b")
#: What the registers of the chips do.
CHIPS = {
    "TIA.wsync": "stops the 6507 until the next scanline begins",
    "TIA.vsync": "turns the signal for a new frame on or off",
    "TIA.vblank": "makes the screen dark or bright",
    "TIA.colubk": "is the color of the background",
    "TIA.colupf": "is the color of the walls",
    "TIA.colup0": "is the color of the first sprite and its shot",
    "TIA.colup1": "is the color of the second sprite and its shot",
    "TIA.nusiz0": "is the size of the first sprite and its shot",
    "TIA.nusiz1": "is the size of the second sprite and its shot",
    "TIA.refp0": "mirrors the first sprite",
    "TIA.refp1": "mirrors the second sprite",
    "TIA.ctrlpf": "says how the walls are drawn",
    "TIA.pf0": "holds the walls in columns 0 to 3",
    "TIA.pf1": "holds the walls in columns 4 to 11",
    "TIA.pf2": "holds the walls in columns 12 to 19",
    "TIA.enabl": "shows or hides the ball",
    "TIA.vdelp1": "makes the second sprite wait for the first",
    "TIA.vdelp0": "makes the first sprite wait for the second",
    "TIA.grp0": "holds the picture of the first sprite, 8 dots for this line",
    "TIA.resp0": "puts the first sprite where the beam is at this moment",
    "TIA.cxm0p": "remembers what the shot of the first sprite has touched",
    "TIA.cxp0fb": "remembers if the first sprite has touched the walls or the ball",
    "TIA.cxppmm": "has bit 7 on if both sprites have touched",
    "TIA.audc0": "is the type of the first voice",
    "TIA.audf0": "is the pitch of the first voice",
    "TIA.audv0": "is the volume of the first voice",
    "TIA.audc1": "is the type of the second voice",
    "TIA.audf1": "is the pitch of the second voice",
    "TIA.audv1": "is the volume of the second voice",
    "TIA.inpt4": "has the button of the joystick in bit 7, 0 while pressed",
    "RIOT.swcha": "has the four directions of the joystick, 0 while pressed",
    "RIOT.swchb": "has the switches of the console, 0 while pressed",
    "RIOT.tim1t": "starts the timer, 1 cycle for each tick",
    "RIOT.tim64t": "starts the timer, 64 cycles for each tick",
    "RIOT.intim": "has the time that is left",
    "RIOT.timint": "has bit 7 on when the time is over",
}
#: How each sign that changes a variable is said.
CHANGES = {
    "+=": "adds {1} to {0}",
    "-=": "takes {1} away from {0}",
    "*=": "multiplies {0} by {1}",
    "/=": "divides {0} by {1}",
    "&=": "keeps only those bits of {0} that are 1 in {1}",
    "|=": "turns on those bits of {0} that are 1 in {1}",
    "^=": "switches those bits of {0} that are 1 in {1}",
    "<<=": "moves all bits of {0} to the left, {1} places",
    ">>=": "moves all bits of {0} to the right, {1} places",
}
#: Lines that leave a part of the program.
EXITS = {
    "return;": "Leaves the function now.",
    "continue;": "Skips the rest of this round and goes on with the next one.",
    "break;": "Leaves the loop now.",
}
#: Matches a loop with a start, a question and a step.
FOR = re.compile(r"for \((.*); (.*); (.*)\)(?: \{)?$")
#: Matches a loop with a question only.
WHILE = re.compile(r"while \((.*)\)(?: \{)?$")
#: Matches a question.
IF = re.compile(r"(\}? ?else )?if \((.*)\)(?: \{)?$")
#: Matches a line that adds 1 or takes 1 away.
COUNT = re.compile(r"(\+\+|--)(.*);$")
#: What a line that counts says.
COUNTS = {"++": "Adds 1 to `{}`.", "--": "Takes 1 away from `{}`."}
#: What a line says that puts something into a box.
PUTS = "Puts `{}` into `{}`."
#: A small variable that gets its first number at once.
MAKE = re.compile(r"unsigned char (\w+) = (.*);$")
#: What such a line says.
MADE = "Makes a small variable `{}` for this function only, and puts `{}` into it."
#: Matches a line that works with a variable and keeps the result in it.
CHANGE = re.compile(r"(\S+) ([-+*/&|^]=|<<=|>>=) (.*);$")
#: Matches a line that puts something into a variable.
PUT = re.compile(r"(?:unsigned char )?([\w.]+(?:\[[^\]]*\])?) = (.*);$")
#: Matches a call of a function.
CALL = re.compile(r"(\w+)\((.*)\);$")


class Line(NamedTuple):
    """One piece of code with its words."""

    #: Number of its first line.
    first: int
    #: Number of its last line.
    last: int
    #: The code on one line.
    code: str
    #: What it does.
    words: str
    #: Function that it belongs to, or nothing.
    function: str


def first_sentence(comment: str) -> str:
    """Take the first sentence of a comment.

    Args:
        comment: Text between the signs of a comment.

    Returns:
        The sentence without its full stop.
    """
    text = " ".join(line.strip().lstrip("*").strip() for line in comment.strip().split("\n"))
    text = re.split(r" @(?:param|return)|(?<=\.) ", text.replace("@brief ", "").strip())[0]
    return text.strip().rstrip(".")


def names(folder: Path, include: Path | None = None) -> dict[str, str]:
    """Collect what the comments of a program say about its names.

    Args:
        folder: Folder of the program.
        include: Folder of the header files, if it is another one.

    Returns:
        A short text for each name.
    """
    paths = [*sorted(folder.glob("*.c")), *sorted((include or folder).glob("*.h"))]
    return {name: text for path in paths for name, text in names_of(path).items()}


def names_of(path: Path) -> dict[str, str]:
    """Collect what the comments of one file say about its names.

    Args:
        path: The C file or header file.

    Returns:
        A short text for each name.
    """
    found: dict[str, str] = {}
    for comment, constant, value, other in NAMED.findall(path.read_text(encoding="utf-8")):
        meaning = first_sentence(comment)
        found[constant or other] = f"is `{value}`: {meaning}" if constant and value else meaning
        found |= {f"{constant or other} {key}": text for key, text in tags(comment)}
    return found


def tags(comment: str) -> list[tuple[str, str]]:
    """Read what a comment says about the numbers that go in and out of a function.

    Args:
        comment: Text between the signs of a comment.

    Returns:
        Each name, or ``return``, with its text.
    """
    text = " ".join(line.strip().lstrip("*").strip() for line in comment.strip().split("\n"))
    found = re.findall(r"@(?:param (\w+)|(return)) (.*?)(?= @|$)", text)
    return [(name or back, words.strip().rstrip(".")) for name, back, words in found]


def say_name(name: str, text: str) -> str:
    """Put a name and its text into a sentence.

    Args:
        name: The name.
        text: What its comment says.

    Returns:
        The sentence, with a space in front of it.
    """
    return f" `{name}` {text}." if text.startswith("is `") else f" `{name}`: {text}."


def about(code: str, known: dict[str, str], skip: str = "") -> str:
    """Explain the names of a line.

    Args:
        code: The line.
        known: Text for each name.
        skip: A name that needs no text.

    Returns:
        One short sentence for each name.
    """
    order = [name for name in dict.fromkeys(NAME.findall(code)) if name != skip]
    chips = [f" `{name}` {CHIPS[name]}." for name in order if name in CHIPS]
    own = [say_name(name, known[name]) for name in order if known.get(name)]
    return "".join(chips + own)


def say_start(code: str) -> str | None:
    """Explain a line for the compiler.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if code.startswith("#include <"):
        return "Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65."
    if found := re.match(r'#include "(.*)"', code):
        return f"Brings in `{found[1]}`, as if its text stood here. Now this file knows the names in it."
    if found := re.match(r"#ifndef (\w+)", code):
        return f"Reads the rest of the file only if `{found[1]}` is not known yet. So nothing is read twice."
    return "The end of `#ifndef`." if code == "#endif" else None


def say_constant(code: str, known: dict[str, str]) -> str | None:
    """Explain a name for a number.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    found = re.match(r"#define (\w+)(?: (.*))?$", code)
    if not found:
        return None
    if not found[2]:
        return f"Remembers that this file was read. From now on, `{found[1]}` is known."
    meaning = known.get(found[1], "").split(": ", 1)[-1]
    return f"From now on, `{found[1]}` means `{found[2]}`. {meaning}. It needs no memory."


def say_place(extern: str | None, const: str | None) -> str:
    """Say where a variable lies.

    Args:
        extern: The word ``extern``, or nothing.
        const: The word ``const``, or nothing.

    Returns:
        The place in words.
    """
    if extern:
        return "is made in another file. This line only says that it exists"
    return "never changes, so it lies in the ROM" if const else "lies in the RAM"


def say_table(code: str, known: dict[str, str]) -> str | None:
    """Explain a table or a variable at the start of a file.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    found = re.match(r"(extern )?(static )?(const )?((?:un)?signed (?:char|int)) (\w+)(\[.*?\])?( = .*)?;$", code)
    if not found or not found[5].startswith("g_"):
        return None
    kind = "The table" if found[6] else "The variable"
    only = " Only this file can use it." if found[2] else ""
    return f"{kind} `{found[5]}`: {known.get(found[5], '')}. It {say_place(found[1], found[3])}.{only}"


def say_head(name: str, end: str) -> str:
    """Say if a function begins, or is only made known.

    Args:
        name: Name of the function.
        end: The last sign of the line.

    Returns:
        One or two sentences.
    """
    if end == ";":
        return f"Says that there is a function `{name}`. Its code is in another file."
    return f"The function `{name}` begins here."


def say_function(code: str, known: dict[str, str]) -> str | None:
    """Explain the first line of a function, or its line in a header.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    found = re.match(r"(?:static )?(?:void|unsigned char)(?: __fastcall__)? (\w+)\((.*)\)( \{|;)$", code)
    if not found:
        return None
    meaning = known.get(found[1], "")
    names = re.findall(r"(\w+)(?:,|$)", found[2]) if found[2] != "void" else []
    gets = "".join(f" It gets the number `{name}`: {known.get(f'{found[1]} {name}', 'one byte')}." for name in names)
    back = f" It gives back: {known.get(f'{found[1]} return', 'one byte')}." if "char" in code.split("(")[0] else ""
    return f"{say_head(found[1], found[3])} {meaning}.{gets}{back}"


def say_do(code: str) -> str | None:
    """Explain a loop that asks its question at the end.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if code == "do {":
        return "Begins a loop. Its question stands at the end, so the next part always runs at least once."
    found = re.match(r"\} while \((.*)\);$", code)
    return f"The end of the loop. While `{found[1]}` is true, it goes back to `do`." if found else None


def say_loop(code: str) -> str | None:
    """Explain a loop.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if code in ("for (;;)", "for (;;) {"):
        return "Repeats the next part forever. A console never ends its program."
    if found := FOR.match(code):
        start, question, step = found.groups()
        begin = f"A loop. It begins with `{start}`. It goes on while `{question}` is true"
        return f"{begin}, and does `{step}` after each round."
    found = WHILE.match(code)
    return f"Repeats the next part while `{found[1]}` is true, so not 0." if found else say_do(code)


def say_question(code: str) -> str | None:
    """Explain a question.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if found := IF.match(code):
        begin = "If not, one more question: is" if found[1] else "Is"
        return f"{begin} `{found[2]}` true? Then the next part runs."
    return "If not, the next part runs." if code in ("else", "} else {") else None


def say_way(code: str, known: dict[str, str]) -> str | None:
    """Explain a line that goes to another place.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if code in EXITS:
        return EXITS[code]
    if found := re.match(r"return (.*);$", code):
        return f"Leaves the function and gives back `{found[1]}`.{about(found[1], known)}"
    return say_call(code, known)


def say_call(code: str, known: dict[str, str]) -> str | None:
    """Explain a call of a function.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    found = CALL.match(code)
    if not found:
        return None
    gives = f" It gets `{found[2]}`." if found[2] else ""
    begin = f"Calls the function `{found[1]}`: {known.get(found[1], '')}.{gives}"
    return f"{begin} After that, the program goes on here.{about(found[2], known)}"


def say_change(code: str) -> str | None:
    """Explain a line that changes a variable or a chip.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if found := COUNT.match(code):
        return COUNTS[found[1]].format(found[2])
    if found := CHANGE.match(code):
        text = CHANGES[found[2]].format(f"`{found[1]}`", f"`{found[3]}`")
        return f"{text[0].upper()}{text[1:]}."
    if found := MAKE.match(code):
        return MADE.format(*found.groups())
    return PUTS.format(*found.groups()[::-1]) if (found := PUT.match(code)) else None


def say_local(code: str) -> str | None:
    """Explain a variable that is made inside of a function.

    Args:
        code: The line.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    if found := re.match(r"const unsigned char\* (\w+) = (.*);$", code):
        return f"Makes a pointer `{found[1]}` for this function only. It holds the address of a table: `{found[2]}`."
    found = re.match(r"unsigned char (\w+);$", code)
    return f"Makes a small variable `{found[1]}` for this function only." if found else None


def say_with_names(code: str, known: dict[str, str]) -> str | None:
    """Explain a line, and then the names in it.

    Args:
        code: The line.
        known: Text for each name.

    Returns:
        The words, or nothing if it is another kind of line.
    """
    found = say_loop(code) or say_question(code) or say_change(code)
    return f"{found}{about(code, known)}" if found else say_local(code)


def say(code: str, known: dict[str, str], closes: str) -> str:
    """Explain any line.

    Args:
        code: The line.
        known: Text for each name.
        closes: What a closing bracket ends.

    Returns:
        The words.

    Raises:
        ValueError: If nothing understands the line.
    """
    if code == "}":
        return f"The end of {closes}."
    found = say_start(code) or say_constant(code, known) or say_table(code, known)
    found = found or say_function(code, known) or say_way(code, known) or say_with_names(code, known)
    if found is None:
        raise ValueError(f"nobody explains: {code}")
    return found
