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
# File:    stella.py
# Desc:    Type the commands of the book into Stella, and compare every step.
# Created: 2026
"""Type the commands of the book into Stella, and compare every step.

``record.py`` runs the programs on a simulated console. The reader has Stella.
This tool gives Stella the same commands, without a window. The registers and
the RAM must be the same after each step. The place of the beam is taken from
Stella, so the book shows the numbers that stand in the yellow window.

    python book/tools/stella.py
    python book/tools/stella.py 34
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from collections.abc import Iterator
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import project
from record import SESSIONS

#: The emulator.
STELLA = project.ROOT / "tools" / "stella" / "Stella.exe"
#: Settings that make every start the same. ``build_chapter.ps1`` uses them, too.
FIXED = (
    "-dev.settings 1 -dev.stats 1 -dev.tv.jitter 0 -dev.ramrandom 0 -dev.tiarandom 0 -dev.tiadriven 0"
    " -dev.hsrandom 0 -dev.bankrandom 0"
).split()
#: Settings for a run without a window and without sound.
HIDDEN = "-loglevel 2 -logtoconsole 1 -video software -audio.enabled 0 -turbo 1".split()
#: Seconds until a run counts as lost.
LIMIT = 400
#: One line of the trace: frame, line, cycle, registers and address in front of an instruction.
TRACE = re.compile(r"^trace\s+(\d+)\s+(\d+)\s+(\d+)\s+-?\d+ \| \S+ (\w\w) (\w\w) (\w\w) (\w\w) \| (\w{4}) ", re.M)
#: One byte in a file of the debugger.
BYTE = re.compile(r"\b[0-9a-f]{2}\b")

# ---------------------------------------------------------------------------
# One run of Stella
# ---------------------------------------------------------------------------


def script(scene: dict[str, object]) -> list[str]:
    """Write the commands for one scene.

    Args:
        scene: The scene.

    Returns:
        The commands. After each step the debugger writes the registers and the RAM into a file.
    """
    rows = [words[0] for words in scene["commands"]] + ["logTrace"]
    for number, step in enumerate(scene["steps"]):
        rows += [f"stepWhile {step['wait']}", f"exec look s{number}"]
    return [*rows, "step", "exitRom", ""]


def prepare(folder: Path, rom: bytes, scene: dict[str, object]) -> Path:
    """Put everything that Stella needs into a folder.

    Args:
        folder: The empty folder.
        rom: The cartridge.
        scene: The scene.

    Returns:
        The same folder.
    """
    (folder / "base").mkdir()
    (folder / "rom.bin").write_bytes(rom)
    (folder / "look.script").write_text("dump 80 ff 7\n", encoding="utf-8")
    (folder / "rom.script").write_text("\n".join(script(scene)), encoding="utf-8")
    return folder


def start(folder: Path) -> str:
    """Start Stella without a window.

    Args:
        folder: Folder with the cartridge and the commands. The settings go there, too.

    Returns:
        Everything that Stella has printed.
    """
    command = [STELLA, "-basedir", folder / "base", *HIDDEN, *FIXED, "-dev.cpurandom", "", "-userdir", folder]
    quiet = os.environ | {"SDL_VIDEODRIVER": "dummy", "SDL_AUDIODRIVER": "dummy"}
    with (folder / "log").open("wb") as log:
        options = {"cwd": folder, "env": quiet, "stdout": log, "stderr": subprocess.STDOUT, "timeout": LIMIT}
        subprocess.run([*command, "-debug", folder / "rom.bin"], stdin=subprocess.DEVNULL, check=False, **options)
    return (folder / "log").read_text(encoding="utf-8", errors="replace")


def read_file(path: Path) -> dict[str, object]:
    """Read what the debugger wrote after a step.

    Args:
        path: The file.

    Returns:
        The RAM, the address of the next instruction, and A, X, Y and SP.
    """
    lines = path.read_text(encoding="utf-8").splitlines()
    ram = "".join("".join(BYTE.findall(line[3:])) for line in lines if re.match(r"[89a-f]0:", line))
    low, high, stack, *more = BYTE.findall(next(line for line in lines if line.startswith("XC"))[3:])
    return {"ram": ram, "next": int(high + low, 16), "regs": [*(int(it, 16) for it in more[:3]), int(stack, 16)]}


def run(rom: bytes, scene: dict[str, object]) -> tuple[list[tuple[str, ...]], list[dict[str, object]]]:
    """Play one scene in Stella.

    Args:
        rom: The cartridge.
        scene: The scene.

    Returns:
        The trace, and what the debugger shows after each step.
    """
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as name:
        folder = prepare(Path(name), rom, scene)
        trace = TRACE.findall(start(folder))
        files = {int(path.stem.rpartition("_s")[2]): path for path in folder.glob("*_s*.dump")}
        return trace, [read_file(files[number]) for number in sorted(files)]


# ---------------------------------------------------------------------------
# Compare
# ---------------------------------------------------------------------------


def beams(trace: list[tuple[str, ...]], steps: list[dict[str, object]]) -> Iterator[list[int]]:
    """Find the place of the beam after each step.

    Args:
        trace: The trace, one row in front of each instruction.
        steps: What the debugger shows after each step.

    Yields:
        Number of the frame, line and cycle.
    """
    place = 0
    for step in steps:
        goal = (*(f"{value:02x}" for value in step["regs"]), f"{step['next']:04x}")
        place += 1
        while trace[place][3:] != goal:
            place += 1
        yield [int(number) for number in trace[place][:3]]


def differences(step: dict[str, object], seen: dict[str, object]) -> list[str]:
    """Compare one step with Stella.

    Args:
        step: The recorded step.
        seen: What the debugger shows.

    Returns:
        A text for each difference.
    """
    return [f"{key}: {step[key]} here, {seen[key]} in Stella" for key in seen if step[key] != seen[key]]


def compare(name: str, rom: bytes, scene: dict[str, object]) -> list[str]:
    """Compare one scene with Stella, and take over the place of the beam.

    Args:
        name: Name of the program.
        rom: Its cartridge.
        scene: The scene.

    Returns:
        A text for each fault.
    """
    trace, seen = run(rom, scene)
    if len(seen) != len(scene["steps"]):
        return [f"{name}: Stella made {len(seen)} of {len(scene['steps'])} steps"]
    pairs = enumerate(zip(scene["steps"], seen), 1)
    faults = [f"{name} step {number}: {text}" for number, pair in pairs for text in differences(*pair)]
    for step, beam in zip(scene["steps"], [] if faults else beams(trace, seen)):
        step["beam"] = beam
    return faults


def check(folder: Path, pool: ThreadPoolExecutor) -> list[str]:
    """Compare all scenes of a program with Stella, and write the recording again.

    Args:
        folder: Folder of the program.
        pool: Runs several scenes at once.

    Returns:
        A text for each fault.
    """
    path = SESSIONS / f"{folder.name}.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    with tempfile.TemporaryDirectory() as out:
        rom = project.build(folder, Path(out))[0].rom.read_bytes()
    faults = [it for found in pool.map(lambda scene: compare(folder.name, rom, scene), data["scenes"]) for it in found]
    path.write_text(json.dumps(data, separators=(",", ":"), ensure_ascii=False), encoding="utf-8")
    return faults


def main() -> int:
    """Compare all programs with Stella.

    Returns:
        ``0`` if every step is the same, else ``1``.
    """
    folders = project.chosen(sys.argv[1:])
    with ThreadPoolExecutor(8) as scenes, ThreadPoolExecutor(4) as programs:
        faults = [it for found in programs.map(lambda folder: check(folder, scenes), folders) for it in found]
    print("\n".join(faults) or f"Stella: {len(folders)} programs, every step is the same")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
