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
# File:    hacks.py
# Desc:    Find the bytes for the hacks of the chapters, and test them.
# Created: 2026
"""Find the bytes for the hacks of the chapters, and test them.

At the end of a chapter, the reader changes a few bytes in the finished
cartridge, without the source code. A line of a chapter says what to change::

    @hack main.c: --g_lives; | C6 ?? | EA EA
    @hack g_art+16 | 42 | FF

The first form looks for bytes among the instructions of one line of C, and
the second one counts from the beginning of a table. This program finds the
address, changes the byte, and checks that the picture still has 262 lines.

    python book/tools/hacks.py
"""

from __future__ import annotations

import functools
import json
import re
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import NamedTuple

import pages
import project
import record
import test_code
from py65.devices.mpu6502 import MPU
from py65.disassembler import Disassembler

#: File with all hacks that were found.
HACKS = project.ROOT / "book" / "sessions" / "hacks.json"
#: Address of the first byte of the cartridge.
START = 0xF000


class Found(NamedTuple):
    """A program that is ready for changes."""

    #: The program with its lines.
    program: record.Program
    #: Name of each address.
    names: dict[int, str]


def pattern(text: str) -> re.Pattern[bytes]:
    """Turn bytes with gaps into something to look for.

    Args:
        text: Bytes as hex digits. ``??`` stands for any byte.

    Returns:
        The pattern.
    """
    parts = [b"." if word == "??" else re.escape(bytes([int(word, 16)])) for word in text.split()]
    return re.compile(b"".join(parts), re.S)


def line_addresses(program: record.Program, place: str) -> list[int]:
    """List the addresses of all instructions of one line.

    Args:
        program: The program.
        place: Name of the file, ``: `` and the first words of the line.

    Returns:
        The addresses in their order.
    """
    name, _, words = place.partition(": ")
    lines = (program.folder / name).read_text(encoding="utf-8").split("\n")
    number = pages.find_line(lines, words) + 1
    return sorted(address for address, it in program.lines.items() if it == record.Place(name, number))


def address_of(program: record.Program, place: str, old: str) -> int:
    """Find the address of the bytes.

    Args:
        program: The program.
        place: A line of code, or a table and a number.
        old: The bytes that stand there.

    Returns:
        The address of the first one.
    """
    if ": " not in place:
        name, _, more = place.partition("+")
        return program.names[name] + int(more or 0)
    wanted = pattern(old)
    starts = [it for it in line_addresses(program, place) if wanted.match(program.rom, it - START)]
    assert starts, f"{program.folder.name}: {old} is not in {place}"
    return starts[0]


@functools.cache
def instruction(rom: bytes, address: int) -> tuple[int, str]:
    """Read one instruction.

    Args:
        rom: Bytes of the cartridge.
        address: Its address.

    Returns:
        Its length and its text.
    """
    cpu = MPU(memory=[0] * START + list(rom))
    return Disassembler(cpu).instruction_at(address)


def show_code(found: Found, rom: bytes, address: int, count: int) -> list[str]:
    """Write some bytes as instructions.

    Args:
        found: The program.
        rom: Bytes of the cartridge, perhaps changed.
        address: Address of the first byte.
        count: Number of the bytes.

    Returns:
        One line for each instruction.
    """
    lines, place = [], address
    while place < address + count:
        size, text = instruction(rom, place)
        shown = rom[place - START : place - START + size].hex(" ").upper()
        lines.append(f"${place:04X}  {shown:<9} {name_it(text.lower(), found.names)}")
        place += size
    return lines


def name_it(text: str, names: dict[int, str]) -> str:
    """Put a name in place of an address.

    Args:
        text: The instruction.
        names: Name of each address.

    Returns:
        The instruction with the name.
    """
    place = re.search(r"\$([0-9a-f]{2,4})", text)
    if not place or "#" in text or place[0].startswith("$00"):
        return text
    number = int(place[1], 16)
    return text.replace(place[0], record.chip_name(number, text) or names.get(number, place[0]))


def change(rom: bytes, address: int, new: str) -> bytes:
    """Change some bytes.

    Args:
        rom: Bytes of the cartridge.
        address: Address of the first one.
        new: The new bytes as hex digits.

    Returns:
        The changed cartridge.
    """
    data = bytes.fromhex(new)
    return rom[: address - START] + data + rom[address - START + len(data) :]


def solve(folder: str, fields: list[str]) -> dict[str, object]:
    """Find everything about one hack.

    Args:
        folder: Name of the folder of the program.
        fields: Place, old bytes and new bytes.

    Returns:
        The address, the bytes, and the text before and after.
    """
    found, (place, old, new) = load(folder), fields
    address, count, rom = address_of(found.program, place, old), len(new.split()), found.program.rom
    real = rom[address - START : address - START + count].hex(" ").upper()
    assert pattern(old).match(rom, address - START), f"{folder}: {place} has {real}, not {old}"
    texts = [show_code(found, it, address, count) if ": " in place else [f"${address:04X}  {bits}"]
             for it, bits in ((rom, real), (change(rom, address, new), new))]
    data = {"address": address, "old": real, "new": new, "before": texts[0], "after": texts[1]}
    return data | check(folder, change(rom, address, new))


def check(folder: str, rom: bytes) -> dict[str, str]:
    """Check that the changed cartridge still makes a good picture.

    Args:
        folder: Name of the folder of the program.
        rom: Bytes of the cartridge.

    Returns:
        The result.
    """
    if project.number_of(folder) < test_code.FIRST_PICTURE:
        return {"check": "ok, no picture"}
    return {"check": test_code.test_rom(rom)}


@functools.cache
def load(folder: str) -> Found:
    """Build a program.

    Args:
        folder: Name of its folder.

    Returns:
        The program, ready for changes.
    """
    with tempfile.TemporaryDirectory() as out:
        program = record.load(project.folder_of(folder), Path(out))
    return Found(program, record.best_names(program))


def wanted() -> list[tuple[str, list[str]]]:
    """Collect the hacks of all chapters.

    Returns:
        The folder of the program and the fields of each hack.
    """
    blocks = ((chapter.folder.name, block) for chapter in pages.chapters() for part in chapter.sections
              for block in part.blocks if block.kind == "hack")
    return [(folder, block.lines[1:]) for folder, block in blocks]


def key_of(folder: str, fields: list[str]) -> str:
    """Name a hack.

    Args:
        folder: Name of the folder of the program.
        fields: Place, old bytes and new bytes.

    Returns:
        The name in the file.
    """
    return " | ".join([folder, *fields])


def main() -> int:
    """Find and test all hacks.

    Returns:
        ``0`` if everything is right, else ``1``.
    """
    test_code.PASSED.mkdir(parents=True, exist_ok=True)
    jobs = wanted()
    with ProcessPoolExecutor(12) as pool:
        solved = list(pool.map(solve, *zip(*jobs)))
    return report({key_of(*job): it for job, it in zip(jobs, solved)})


def report(data: dict[str, dict[str, object]]) -> int:
    """Write the file with all hacks and name the wrong ones.

    Args:
        data: All hacks by their names.

    Returns:
        ``0`` if everything is right, else ``1``.
    """
    HACKS.write_text(json.dumps(data, indent=1), encoding="utf-8", newline="\n")
    wrong = [f"{name}: {it['check']}" for name, it in data.items() if "FAILED" in it["check"]]
    print("\n".join([*wrong, f"Hacks: {len(data)}, wrong: {len(wrong)}"]))
    return int(bool(wrong))


if __name__ == "__main__":
    sys.exit(main())
