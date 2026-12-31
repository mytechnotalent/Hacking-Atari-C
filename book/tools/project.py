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
# File:    project.py
# Desc:    Find, compile and link the programs of the book.
# Created: 2026
"""Find, compile and link the programs of the book.

Every program lies in a folder of its own in its week, such as ``WEEK45/0x002d_shot``. The finished
game lies in ``src`` and ``include``. Both are built with the same options.
"""

from __future__ import annotations

import re
import subprocess
from pathlib import Path
from typing import NamedTuple

#: Folder of the project.
ROOT = Path(__file__).resolve().parent.parent.parent
#: The compiler, which also links.
CL65 = ROOT / "tools" / "cc65" / "bin" / "cl65.exe"
#: Options for every C file, the same as in ``build.ps1``.
OPTIONS = ("-Oirs", "-Cl", "-Wc", "-W,error")
#: One name and its address in the label file.
LABEL = re.compile(r"^al 00(\w{4}) \.(\w+)$", re.M)


class Build(NamedTuple):
    """Files that the linker made."""

    #: The cartridge.
    rom: Path
    #: Which line of code became which bytes.
    debug: Path
    #: All names with their addresses.
    labels: Path


class Part(NamedTuple):
    """One part of the course."""

    #: Its number.
    number: int
    #: Number of its first week.
    first: int
    #: Its title.
    title: str


#: All parts in their order.
PARTS = (
    Part(1, 1, "The language C"),
    Part(2, 15, "Drawing on a TV"),
    Part(3, 28, "Game 1: Star Catch"),
    Part(4, 35, "Game 2: Vault Chase"),
    Part(5, 44, "Game 3: Sky Swarm"),
    Part(6, 54, "Game 4: Lampkeeper"),
)


def part_of(number: int) -> Part:
    """Find the part of a week.

    Args:
        number: Number of the week.

    Returns:
        The part.
    """
    return [part for part in PARTS if part.first <= number][-1]


def run(*words: object) -> str:
    """Run the compiler.

    Args:
        words: Options and files.

    Returns:
        Its messages, empty if everything is right.
    """
    command = [str(CL65), "-t", "atari2600", "-g", *map(str, words)]
    result = subprocess.run(command, capture_output=True, text=True, check=False)
    return (result.stdout + result.stderr).strip()


def compile_file(source: Path, include: Path, out: Path) -> tuple[Path, str]:
    """Compile one file.

    Args:
        source: The C or assembly file.
        include: Folder of the header files.
        out: Folder for the object file.

    Returns:
        The object file and all messages.
    """
    target = out / f"{source.name}.o"
    options = [*OPTIONS, "-I", include] if source.suffix == ".c" else []
    return target, run("-c", "-o", target, *options, source)


def sources(folder: Path) -> list[Path]:
    """List the files that are compiled, in the order of the linker.

    Args:
        folder: Folder of the program.

    Returns:
        The C files, then the assembly files.
    """
    return [*sorted(folder.glob("*.c")), *sorted(folder.glob("*.s"))]


def build(folder: Path, out: Path, include: Path | None = None) -> tuple[Build, str]:
    """Build a program.

    Args:
        folder: Folder of the program.
        out: Folder for everything that is made.
        include: Folder of the header files, if it is another one.

    Returns:
        The finished files and all messages.
    """
    made = Build(out / "main.bin", out / "main.dbg", out / "main.lbl")
    parts = [compile_file(path, include or folder, out) for path in sources(folder)]
    faults = "\n".join(text for _, text in parts if text)
    link = ("-o", made.rom, "-Ln", made.labels, "-Wl", f"--dbgfile,{made.debug}")
    return made, faults or run(*link, *(path for path, _ in parts))


def addresses(labels: Path) -> dict[str, int]:
    """Read all names of a program.

    Args:
        labels: The label file.

    Returns:
        The address of each name, without the line in front of it.
    """
    found = LABEL.findall(labels.read_text(encoding="utf-8"))
    return {name.removeprefix("_"): int(place, 16) for place, name in found}


def number_of(name: str) -> int:
    """Read the number of a program.

    Args:
        name: Name of its folder. It begins with the number in hex, such as ``0x002d``.

    Returns:
        The number of its week.
    """
    return int(name[:6], 16)


def folder_of(name: str) -> Path:
    """Find the folder of a program, or a file in it.

    Args:
        name: Name of the folder. The name of a file may follow.

    Returns:
        The path.
    """
    return ROOT / f"WEEK{number_of(name):02}" / name


def program_of(number: int) -> Path:
    """Find the program of a week.

    Args:
        number: Number of the week.

    Returns:
        Its folder.
    """
    return next((ROOT / f"WEEK{number:02}").glob("0x*"))


def programs() -> list[Path]:
    """List the folders of all chapters.

    Returns:
        The folders in their order.
    """
    return sorted(ROOT.glob("WEEK*/0x*"))


def chosen(words: list[str]) -> list[Path]:
    """List the programs that somebody asks for.

    Args:
        words: Numbers of weeks, or nothing for all of them.

    Returns:
        Their folders.
    """
    numbers = {int(word) for word in words}
    return [path for path in programs() if not numbers or number_of(path.name) in numbers]
