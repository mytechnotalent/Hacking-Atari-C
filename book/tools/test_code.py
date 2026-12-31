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
# File:    test_code.py
# Desc:    Build and check every program of the book and every solution.
# Created: 2026
"""Build and check every program of the book and every solution.

Each program is compiled in a copy, several at once. Then ``check_frame.py``
plays it with all buttons and directions, and proves that every frame has 262
lines. A cartridge that passed once is not played again, until its bytes or the
checker change. The programs of the first weeks make no picture. Chapter 67
must hold the finished game Lampkeeper.

    python book/tools/test_code.py
    python book/tools/test_code.py 14 15
"""

from __future__ import annotations

import hashlib
import shutil
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import answers
import project

sys.path.insert(0, str(project.ROOT))
import check_frame  # noqa: E402

#: Chapter that holds the finished game Lampkeeper.
FULL_GAME = project.program_of(67)
#: First chapter whose program makes a whole picture.
FIRST_PICTURE = 15
#: One note for each cartridge that passed. The same bytes always pass again.
PASSED = project.ROOT / "build" / "passed"
#: The checker itself. When it changes, the old notes do not count.
CHECKER = (project.ROOT / "check_frame.py").read_bytes()


def test_program(folder: Path, solution: Path | None) -> str:
    """Build and check one program.

    Args:
        folder: Folder of the program.
        solution: A solution to put into it first, or nothing.

    Returns:
        One line with the result. It begins with ``ok`` or ``FAILED``.
    """
    name = f"{folder.name}/{solution.stem}" if solution else folder.name
    with tempfile.TemporaryDirectory() as temp:
        copy = Path(shutil.copytree(folder, Path(temp) / "code", ignore=shutil.ignore_patterns("build", "answers")))
        if solution:
            answers.apply(copy, solution.read_text(encoding="utf-8"))
        return f"{name}: {test_copy(copy, project.number_of(folder.name) >= FIRST_PICTURE)}"


def test_copy(folder: Path, has_picture: bool) -> str:
    """Build a program and check its frames.

    Args:
        folder: Folder that may be changed.
        has_picture: Whether the program makes a whole picture.

    Returns:
        The result.
    """
    made, faults = project.build(folder, folder)
    if faults or not has_picture:
        return f"FAILED to build\n{faults}" if faults else "ok, no picture"
    return test_rom(made.rom.read_bytes())


def test_rom(rom: bytes) -> str:
    """Check the frames of a cartridge, if it did not pass before.

    Args:
        rom: Its bytes.

    Returns:
        The result.
    """
    note = PASSED / hashlib.sha256(CHECKER + rom).hexdigest()
    if note.exists():
        return note.read_text(encoding="utf-8")
    faults, stack = check_frame.check_rom(rom)
    if not faults:
        note.write_text(f"ok, {stack} bytes of stack", encoding="utf-8")
    return f"FAILED {faults[0]}" if faults else f"ok, {stack} bytes of stack"


def same_as_game() -> str:
    """Compare the program of the chapter with the finished game.

    Returns:
        The result.
    """
    files = [*(project.ROOT / "src").iterdir(), *(project.ROOT / "include").iterdir()]
    others = [path.name for path in files if path.read_bytes() != (FULL_GAME / path.name).read_bytes()]
    return f"FAILED {others} differ from the game" if others else f"ok, {len(files)} files are the same as in the game"


def main() -> int:
    """Test everything, or only some chapters.

    Returns:
        ``0`` if everything is right, else ``1``.
    """
    PASSED.mkdir(parents=True, exist_ok=True)
    folders = project.chosen(sys.argv[1:])
    jobs = [(folder, solution) for folder in folders for solution in [None, *sorted(folder.glob("answers/*.c"))]]
    with ProcessPoolExecutor(12) as pool:
        lines = list(pool.map(test_program, *zip(*jobs)))
    lines.append(f"the finished game: {same_as_game()}")
    print("\n".join(lines))
    return int(any("FAILED" in line for line in lines))


if __name__ == "__main__":
    sys.exit(main())
