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
# File:    make_games.py
# Desc:    Build the four finished games.
# Created: 2026
"""Build the four finished games and put them into the folder ``games``.

    python book/tools/make_games.py
"""

from __future__ import annotations

import shutil
import tempfile
from pathlib import Path

import project
import test_code

#: Folder of the finished cartridges.
GAMES = project.ROOT / "games"
#: Name of each cartridge, and the week in which the game is finished.
WEEKS = {"star-catch": 34, "vault-chase": 43, "sky-swarm": 53, "lampkeeper": 67}


def make(name: str, week: int) -> str:
    """Build and check one game.

    Args:
        name: Name of the cartridge.
        week: Number of the week.

    Returns:
        The name and the result of the check.
    """
    with tempfile.TemporaryDirectory() as out:
        made, faults = project.build(project.program_of(week), Path(out))
        assert not faults, faults
        shutil.copyfile(made.rom, GAMES / f"{name}.bin")
    return f"{name}: {test_code.test_rom((GAMES / f'{name}.bin').read_bytes())}"


def main() -> None:
    """Build all games."""
    GAMES.mkdir(exist_ok=True)
    for name, week in WEEKS.items():
        print(make(name, week))


if __name__ == "__main__":
    main()
