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
# File:    assembly.py
# Desc:    Say in words what each line of an assembly file does.
# Created: 2026
"""Say in words what each line of an assembly file does.

The words are made from the code, from its comments and from the comments of
the C files. ``assembly.json`` adds why a line is there, where the code alone
does not show it.
"""

from __future__ import annotations

import json
import re
from collections.abc import Iterator
from pathlib import Path

import words

#: Why some lines are there: for Lampkeeper by the number of the line, for all other games by the code.
REASONS = json.loads(Path(__file__).with_suffix(".json").read_text(encoding="utf-8"))
#: What the registers of the TIA do.
CHIPS = {
    "WSYNC": "the program sleeps until the beam begins the next scanline. Only the writing counts, not the number",
    "VBLANK": "it makes the screen dark (2) or bright (0)",
    "COLUBK": "it is the color of the background",
    "COLUPF": "it is the color of the walls",
    "COLUP0": "it is the color of the first sprite and its shot",
    "COLUP1": "it is the color of the second sprite",
    "PF0": "it holds the walls in columns 0 to 3",
    "PF1": "it holds the walls in columns 4 to 11",
    "PF2": "it holds the walls in columns 12 to 19",
    "GRP0": "it holds the picture of the first sprite, 8 dots for this line",
    "GRP1": "it holds the picture of the second sprite, 8 dots for this line",
    "ENAM0": "it shows (2) or hides (0) the first shot",
    "ENAM1": "it shows (2) or hides (0) the second shot",
    "RESP0": "the object gets the place where the beam is at this moment",
    "RESP1": "the second sprite gets the place where the beam is at this moment",
    "HMP0": "it holds the fine move of the object, from -8 to +7 pixels",
    "RESBL": "the ball gets the place where the beam is at this moment",
    "HMP1": "it holds the fine move of the second sprite, from -8 to +7 pixels",
    "HMCLR": "all fine moves become 0",
    "CXCLR": "it forgets everything that has touched",
    "ENABL": "it shows (2) or hides (0) the ball",
    "VDELP0": "with 1, a new picture for the first sprite waits until the second one gets its own",
    "VDELP1": "with 1, a new picture for the second sprite waits until the first one gets its own",
    "REFP0": "it mirrors the first sprite (8) or not (0)",
    "NUSIZ0": "it is the size of the first sprite and its shot, and the number of copies",
    "HMOVE": "all objects make their fine moves now",
    "REFP1": "it mirrors the second sprite (8) or not (0)",
    "NUSIZ1": "it is the size of the second sprite and its shot",
}
#: What each instruction does.
STEPS = {
    "lda": "Loads {} into A.",
    "ldx": "Loads {} into X.",
    "ldy": "Loads {} into Y.",
    "sta": "Stores A in {}. A keeps its number.",
    "stx": "Stores X in {}. X keeps its number.",
    "sty": "Stores Y in {}. Y keeps its number.",
    "tay": "Copies A to Y, because Y can count through a table and A cannot.",
    "tax": "Copies A to X. A keeps its number.",
    "tya": "Copies Y to A, because only A can calculate. Y keeps its number.",
    "txa": "Copies X to A, because only A can calculate. X keeps its number.",
    "inx": "Adds 1 to X.",
    "iny": "Adds 1 to Y.",
    "dex": "Takes 1 away from X. The chip remembers whether the result is 0.",
    "dey": "Takes 1 away from Y. The chip remembers whether the result is 0 or below 0.",
    "dec": "Takes 1 away from {}. The chip remembers whether the result is 0 or below 0.",
    "sed": "From here on, `adc` adds decimal digits.",
    "cld": "From here on, `adc` adds normal numbers again.",
    "clc": "Sets the carry to 0. `adc` needs this, or its result could be 1 too big.",
    "adc": "Adds {} to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1.",
    "inc": "Adds 1 to {}.",
    "sec": "Sets the carry to 1. `sbc` needs this, or its result would be 1 too small.",
    "sbc": "Subtracts {} from A. The carry becomes 0 if the result is below 0.",
    "cmp": "Compares A with {}. A does not change. The carry becomes 1 if A is at least as big.",
    "cpx": "Compares X with {}. X does not change. The chip remembers whether both are the same.",
    "cpy": "Compares Y with {}. Y does not change. The chip remembers whether both are the same.",
    "and": "Keeps only those bits of A that are 1 in {}. All others become 0.",
    "ora": "Turns on those bits of A that are 1 in {}. The others stay as they are.",
    "eor": "Switches those bits of A that are 1 in {}: 0 becomes 1, and 1 becomes 0.",
    "asl": "Moves all bits of A one place to the left, so A doubles.",
    "lsr": "Moves all bits of A one place to the right, so A halves.",
    "bit": "Reads {}, but does nothing with it.",
    "bne": "If the last result was not 0, or the last two numbers were different, the program jumps to {}.",
    "beq": "If the last result was 0, or the last two numbers were the same, the program jumps to {}.",
    "bpl": "If the last result was not below 0, the program jumps to {}.",
    "bcc": "If the carry is 0, the program jumps to {}.",
    "bcs": "If the carry is 1, the program jumps to {}.",
    "jsr": "Calls {}. After that, the program goes on in the next line.",
    "jmp": "The program jumps to {}, always.",
    "rts": "Goes back to the place that has called this function.",
    "nop": "Does nothing for 2 cycles.",
}
#: Instructions that jump if something is true.
BRANCHES = ("bne", "beq", "bcs", "bcc", "bpl")
#: Instructions that jump to a name.
JUMPS = (*BRANCHES, "jmp")
#: What each part of the cartridge is for.
SEGMENTS = {
    "ZEROPAGE": "The next names are variables. They lie in the RAM.",
    "CODE": "Now the program itself begins. It lies in the ROM.",
    "STARTUP": "The next part comes first in the ROM. So its addresses never change, and no loop moves across a page.",
    "RODATA": "The next lines are tables with numbers that never change. They lie in the ROM.",
}
#: What the lines for the assembler mean.
ORDERS = {
    ".include": "Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65.",
    ".res": "Keeps {0} byte{1} of the RAM free for it.",
    ".endmacro": "The end of the macro.",
    ".local": "Makes the names `{0}` new each time the macro is used. Else they would be there twice.",
    ".byte": "These numbers go straight into the ROM: `{0}`.",
    ".assert": "Stops the build if the loop lies on the edge of a page of the memory. There, each jump"
    " would take 1 cycle more, and all sprites would stand at the wrong place.",
}
#: First words of comments that only repeat the instruction.
EMPTY = re.compile(
    r"(?:add|apply|branch|call|clear|compare|decrement|draw|increment|jump|keep|load|move|multiply|place|return|set"
    r"|shift|show what|store|stop|subtract|turn|use|wait|work|begin|end|new name)\b"
)
#: Cycle at the end of a comment, such as ``(cycle 22, before 28)``.
CYCLE = re.compile(r" ?\(cycle (\d+)(?: at most)?(?:, before (\d+))?\)$")


def label_of(code: str) -> str:
    """Find the name at the beginning of a line.

    Args:
        code: The line without its comment.

    Returns:
        The name, or nothing.
    """
    found = re.match(r"(\w+):", code)
    return found[1] if found else ""


class File:
    """One assembly file, and everything that is known about its names."""

    def __init__(self, path: Path, known: dict[str, str]) -> None:
        """Read a file.

        Args:
            path: The file.
            known: What the comments of the C files say about each name.
        """
        self.lines = path.read_text(encoding="utf-8").rstrip("\n").split("\n")
        self.codes = [" ".join(line.partition(";")[0].split()) for line in self.lines]
        self.known = known | {f"_{name}": text for name, text in known.items()} | self.own_names()
        self.known |= {name.removeprefix("_"): text for name, text in self.own_names().items()}
        self.labels = self.places()
        self.is_lampkeeper = "_g_keeper_x" in "".join(self.codes) and path.name == "kernel.s"
        self.is_font = path.name == "font.s"

    def scope(self, number: int) -> int:
        """Find the function or the macro around a line.

        Args:
            number: Number of the line.

        Returns:
            Number of its first line, or 0 outside of all functions.
        """
        starts = (n for n in range(number, 0, -1) if self.begins(n) or self.codes[n - 1].startswith(".end"))
        found = next(starts, 0)
        return 0 if found and self.codes[found - 1].startswith(".end") else found

    def begins(self, number: int) -> bool:
        """Check if a function or a macro begins in a line.

        Args:
            number: Number of the line.

        Returns:
            Whether there is a comment with ``@brief`` above it.
        """
        return self.codes[number - 1].startswith(".macro") or bool(self.brief(number - 1))

    def places(self) -> dict[tuple[int, str], int]:
        """Find all names of places.

        Returns:
            The number of the line for each function and name.
        """
        named = ((number, label_of(code)) for number, code in enumerate(self.codes, 1))
        return {(0 if self.begins(number) else self.scope(number), name): number for number, name in named if name}

    def jump_words(self, name: str, value: str, number: int) -> str:
        """Say where a jump goes.

        Args:
            name: The instruction.
            value: Name of the place.
            number: Number of the line with the jump.

        Returns:
            One or two sentences.
        """
        line = self.labels.get((self.scope(number), value)) or self.labels.get((0, value))
        place = f" That is line {line}." if line else f" It is in another file.{self.meaning(value)}"
        back = " Its `rts` goes back for this function, too." if name == "jmp" and self.is_function(value) else ""
        return place + (" If not, it goes on below." if name in BRANCHES else back)

    def is_function(self, name: str) -> bool:
        """Check if a name belongs to a function.

        Args:
            name: The name.

        Returns:
            Whether it is not only a place inside of this function.
        """
        return (0, name) in self.labels or not any(name == label for _, label in self.labels)

    def own_names(self) -> dict[str, str]:
        """Collect what the comments of this file say about its names.

        Returns:
            A text for each name.
        """
        found = {}
        for number, code in enumerate(self.codes):
            name = re.match(r"(?:\.macro )?(\w+)(?=:$| =|$| )", code)
            text = (self.brief(number) or self.comment_behind(number)) if name else ""
            if text:
                found[name[1]] = text[0].upper() + text[1:]
        return found

    def brief(self, place: int) -> str:
        """Read what the comment above a function says about it.

        Args:
            place: Place of the line in the file.

        Returns:
            The sentence without its full stop, or nothing.
        """
        first = place
        while first and self.lines[first - 1].startswith(";"):
            first -= 1
        found = re.search(r"@brief +(.*?)\.(?: |$)", " ".join(line.lstrip("; ") for line in self.lines[first:place]))
        return found[1] if found else ""

    def comment_behind(self, place: int) -> str:
        """Read the comment behind a constant, or behind the data below a name.

        Args:
            place: Place of the line in the file.

        Returns:
            The comment, or nothing.
        """
        code = self.codes[place]
        below = code.endswith(":") and self.codes[place + 1].startswith(".res")
        is_table = code.endswith(":") and self.codes[place + 1].startswith(".byte")
        if is_table:
            return "Pictures of all signs"
        return self.lines[place + below].partition(";")[2].strip() if below or " = " in code else ""

    def meaning(self, name: str) -> str:
        """Say what a name stands for.

        Args:
            name: The name.

        Returns:
            A sentence with a space in front of it, or nothing.
        """
        text = self.known.get(name, "")
        return words.say_name(name.removeprefix("_"), text) if text else ""

    def operand(self, value: str) -> str:
        """Say what an instruction works with.

        Args:
            value: The part behind the name of the instruction.

        Returns:
            The words.
        """
        if value.startswith("#"):
            return self.number(value[1:])
        if found := re.match(r"\((\w+)(?:\+(\d+))?\),y", value):
            return self.pointer(found[1].removeprefix("_"), found[2])
        name, _, index = value.removeprefix("a:").partition(",")
        if index and name not in CHIPS:
            return f"entry number {index.upper()} of the table `{name.removeprefix('_')}`"
        return f"`{value.removeprefix('a:').removeprefix('_')}`"

    def pointer(self, name: str, more: str | None) -> str:
        """Say what an instruction reads through an address in the RAM.

        Args:
            name: Name of the two bytes with the address.
            more: How many bytes further the address stands, or nothing.

        Returns:
            The words.
        """
        place = f"`{name}`, {more} bytes further," if more else f"`{name}`"
        return f"the byte number Y behind the address that stands in {place}"

    def number(self, text: str) -> str:
        """Say a number that stands in the program itself.

        Args:
            text: The number, or a name for it.

        Returns:
            The words, for hex digits also with the bits.
        """
        if text[0] in "<>":
            half = "low" if text[0] == "<" else "high"
            return f"the {half} byte of the address of `{text[1:].removeprefix('_')}`"
        if text.startswith("$"):
            return f"the number `{text}`, in bits `{int(text[1:], 16):08b}`,"
        return f"the number `{text}`"

    def about(self, name: str, value: str, number: int) -> str:
        """Explain the name that an instruction works with.

        Args:
            name: The instruction.
            value: The part behind it.
            number: Number of the line.

        Returns:
            One sentence, or nothing.
        """
        base = re.split(r"[,+)-]", value.removeprefix("a:").lstrip("#<>("))[0]
        if name in ("sta", "stx", "sty") and base in CHIPS:
            return f" `{base}` belongs to the TIA: {CHIPS[base]}."
        if name in JUMPS:
            return self.jump_words(name, value, number)
        return self.meaning(base)

    def say_step(self, rest: str, number: int) -> str:
        """Explain an instruction.

        Args:
            rest: The line without its label and its comment.
            number: Number of the line.

        Returns:
            The words.
        """
        name, _, value = rest.partition(" ")
        value = "" if value == "a" else value
        text = STEPS[name].format(self.operand(value)).replace(",.", ".")
        return text + (self.about(name, value, number) if value else "")

    def say_names(self, rest: str) -> str:
        """Explain a line that shares names with other files.

        Args:
            rest: The line.

        Returns:
            The words.
        """
        order, _, names = rest.partition(" ")
        begin = "Lets the other files use" if order == ".export" else "Uses names that are made in other files"
        far = ": abs" in names
        names = names.replace(": abs", "")
        shown = "`, `".join(name.removeprefix("_") for name in names.split(", "))
        note = " The compiler puts `_` in front of every name of C." if "_" in names else ""
        note += " `abs` means: the C files use an address of two bytes for it, as for every variable." if far else ""
        return f"{begin}: `{shown}`.{note}{''.join(self.meaning(name) for name in names.split(', '))}"

    def say_order(self, rest: str) -> str:
        """Explain a line for the assembler.

        Args:
            rest: The line without its label and its comment.

        Returns:
            The words.
        """
        order, _, value = rest.partition(" ")
        if order in (".import", ".export"):
            return self.say_names(rest)
        if order == ".assert" and "font" in value:
            return "Stops the build if the table does not begin on a page. Else the text would be drawn too slowly."
        if order in ORDERS:
            return ORDERS[order].format(value, "" if value == "1" else "s")
        return SEGMENTS[value.strip('"')] if order == ".segment" else self.say_name_line(order, value)

    def say_name_line(self, order: str, value: str) -> str:
        """Explain the beginning of a function, or a name for a number.

        Args:
            order: The first word of the line.
            value: The rest.

        Returns:
            The words.
        """
        if f".macro {order}" in " ".join(self.codes) + " ":
            return self.say_macro(order, value)
        if order == ".macro":
            return self.say_macro_begin(*value.partition(" ")[::2])
        number = value.lstrip("= ")
        return f"From now on, `{order}` means `{number}`. {self.known[order]}. It needs no memory."

    def say_macro_begin(self, name: str, inputs: str) -> str:
        """Explain the beginning of a macro.

        Args:
            name: Its name.
            inputs: What it gets.

        Returns:
            The words.
        """
        gets = f" It gets: `{inputs}`." if inputs else ""
        return f"A macro with the name `{name}` begins here. {self.known[name]}.{gets}"

    def say_macro(self, name: str, value: str) -> str:
        """Explain a line that uses a macro.

        Args:
            name: Name of the macro.
            value: What it gets.

        Returns:
            The words.
        """
        gets = f" It gets `{value.replace(', ', '` and `').replace('_', '')}`." if value else ""
        begin = f"Puts all lines of the macro `{name}` here, as if they stood in this place."
        return f"{begin}{gets} {self.known[name]}."

    def jumps_to(self, name: str, number: int) -> list[int]:
        """Find all jumps to a place.

        Args:
            name: Name of the place.
            number: Number of its line.

        Returns:
            Numbers of the lines with these jumps.
        """
        pattern, scope = re.compile(rf"\b(?:{'|'.join(JUMPS)}) {name}$"), self.scope(number)
        return [n for n, code in enumerate(self.codes, 1) if pattern.search(code) and self.scope(n) == scope]

    def say_label(self, name: str, number: int) -> str:
        """Explain a name for a place.

        Args:
            name: The name.
            number: Number of its line.

        Returns:
            The words, with the lines that jump to it.
        """
        if self.begins(number):
            return f"The function `{name.removeprefix('_')}` begins here. {self.known[name]}."
        sources = self.jumps_to(name, number)
        if not sources:
            return f"`{name.removeprefix('_')}` is the name of this place in the memory. {self.known[name]}. "
        lines = f"line{'s' if len(sources) > 1 else ''} {' and '.join(map(str, sources))}"
        return f"`{name}` is a name for this place. The program jumps here from {lines}. "

    def say(self, number: int) -> str:
        """Explain a line.

        Args:
            number: Its number.

        Returns:
            All words for it.
        """
        code = self.codes[number - 1]
        label = label_of(code)
        rest = code.partition(":")[2].strip() if label else code
        step = self.say_step(rest, number) if rest.split(" ")[0] in STEPS else self.say_order(rest) if rest else ""
        note = self.note(self.lines[number - 1].partition(";")[2].strip(), rest)
        parts = [self.say_label(label, number).strip() if label else "", step, note, self.reason(code, number)]
        return " ".join(part for part in parts if part)


    def note(self, note: str, rest: str) -> str:
        """Explain the comment behind a line.

        Args:
            note: The comment.
            rest: The line without its label and its comment.

        Returns:
            A sentence, or nothing.
        """
        if self.is_font and rest.startswith(".byte"):
            return f"This is the picture of the sign: {note}. The bottom row comes first."
        return "" if rest.startswith(".") or " = " in rest else say_note(note)

    def reason(self, code: str, number: int) -> str:
        """Say why a line is there.

        Args:
            code: The line without its comment.
            number: Its number.

        Returns:
            The reason, or nothing if the code alone shows it.
        """
        return REASONS["lampkeeper"].get(str(number), "") if self.is_lampkeeper else REASONS["lines"].get(code, "")


def say_note(note: str) -> str:
    """Explain a comment behind a line of assembly.

    Args:
        note: The comment, which often ends with a cycle.

    Returns:
        The comment as a sentence.
    """
    found, text = CYCLE.search(note), CYCLE.sub("", note)
    text = text.partition(", ")[2] if EMPTY.match(text) else text
    short = f"In short: {text}." if text else ""
    if not found:
        return short
    limit = f", and it must be done before cycle {found[2]}" if found[2] else ""
    return f"It is done at cycle {found[1]} of the scanline{limit}. {short}".strip()


def explain(path: Path, known: dict[str, str]) -> Iterator[words.Line]:
    """Explain every line of an assembly file.

    Args:
        path: The file.
        known: What the comments of the C files say about each name.

    Yields:
        Every line with its words.
    """
    file, function = File(path, known), ""
    for number, code in enumerate(file.codes, 1):
        found = re.match(r"(?:\.macro +)?_?(\w+)", code) if file.begins(number) else None
        function = found[1] if found else "" if code.startswith(".segment") else function
        if code:
            yield words.Line(number, number, code, file.say(number), function)
        function = "" if code == ".endmacro" else function
