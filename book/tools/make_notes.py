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
# File:    make_notes.py
# Desc:    Write the second notebook of a week, with every line and every step.
# Created: 2026
"""Write the second notebook of a week, with every line and every step.

The steps come from ``book/sessions``. They are the same as in the book.
"""

from __future__ import annotations

import itertools
import json
from collections.abc import Iterator
from functools import cached_property
from pathlib import Path
from typing import NamedTuple

import marks
import project

#: One recorded step.
Step = dict[str, object]
#: Most letters of a notebook. GitHub does not show much longer ones.
LONGEST = 450000
#: Folder of the recordings.
SESSIONS = project.ROOT / "book" / "sessions"
#: Folder of the texts that every week gets.
PARTS = Path(__file__).parent / "week"
#: Most instructions of one step that are shown.
MAX_ASM = 12
#: Most variables of one step that are named.
MAX_VARS = 8


class Row(NamedTuple):
    """One piece of code with its words."""

    #: Number of its first line.
    first: int
    #: Number of its last line.
    last: int
    #: The code.
    code: str
    #: What it does.
    words: str
    #: Function that it belongs to.
    function: str


class Session:
    """The recording of one program."""

    def __init__(self, name: str) -> None:
        """Read a recording.

        Args:
            name: Name of the folder of the program.
        """
        self.data = json.loads((SESSIONS / f"{name}.json").read_text(encoding="utf-8"))
        self.walks = {file: [Row(*row) for row in rows] for file, rows in self.data["walks"].items()}
        self.fresh = {tuple(it) for it in self.data["fresh"]}

    def row(self, step: Step) -> Row | None:
        """Find the line of a step.

        Args:
            step: The step.

        Returns:
            The line with its words, or nothing.
        """
        return next((it for it in self.walks[step["file"]] if it.first <= step["line"] <= it.last), None)

    def is_new(self, step: Step) -> bool:
        """Check if a step belongs to a function that is new in this chapter, or if nothing is new.

        Args:
            step: The step.

        Returns:
            Whether it is new.
        """
        row = self.row(step) if step["line"] else None
        return bool(row) and (not self.fresh or (step["file"], row.function) in self.fresh)

    @cached_property
    def scenes(self) -> list[dict[str, object]]:
        """Collect all scenes with new steps.

        Returns:
            The scenes, each with its new steps only.
        """
        scenes = [scene | {"steps": list(filter(self.is_new, scene["steps"]))} for scene in self.data["scenes"]]
        return [scene for scene in scenes if scene["steps"]]


# ---------------------------------------------------------------------------
# Steps
# ---------------------------------------------------------------------------


def ram_lines(step: Step) -> list[str]:
    """Show all 128 bytes of the RAM.

    Args:
        step: The step.

    Returns:
        Four lines. A star stands in front of each byte that has changed.
    """
    changed = {it[0] for it in step["vars"]}
    ram = bytes.fromhex(step["ram"])
    cells = [f"{'*' if place + 128 in changed else ' '}{byte:02X}" for place, byte in enumerate(ram)]
    rows = [cells[start : start + 32] for start in range(0, 128, 32)]
    return [f"${128 + n * 32:02X} {'  '.join(map(''.join, itertools.batched(row, 8)))}" for n, row in enumerate(rows)]


def console(step: Step) -> str:
    """Show what the debugger shows after a step.

    Args:
        step: The step.

    Returns:
        The command, the instructions, the registers and the RAM.
    """
    frame, line, cycle = step["beam"]
    asm = step["asm"][:MAX_ASM]
    more = [f"... and {len(step['asm']) - MAX_ASM} more instructions"] if len(step["asm"]) > MAX_ASM else []
    head = f"> stepWhile {step['wait']}      frame {frame}  line {line}  cycle {cycle}"
    registers = "  ".join(f"{name}={value:02X}" for name, value in zip(("A", "X", "Y", "SP"), step["regs"]))
    return marks.fence("text", [head, *asm, *more, f"{registers}  PC={step['next']:04X}", *ram_lines(step)])


def memory_words(step: Step) -> str:
    """Say what changed in the RAM.

    Args:
        step: The step.

    Returns:
        The sentences.
    """
    named = [it for it in step["vars"] if it[1]]
    parts = [f"`{it[1]}` at `${it[0]:02X}` was {it[2]} and is now **{it[3]}**." for it in named[:MAX_VARS]]
    parts += [f"{len(named) - MAX_VARS} more bytes changed."] if len(named) > MAX_VARS else []
    if len(named) < len(step["vars"]):
        parts.append("The other bytes with a star are the stack and the notes of the compiler.")
    return " ".join(parts) or "Nothing in the RAM changes."


def beam_words(step: Step) -> str:
    """Say where the beam is.

    Args:
        step: The step.

    Returns:
        One sentence.
    """
    frame, line, cycle = step["beam"]
    dot = cycle * 3 - 68
    place = "in the dark part at the left" if dot < 0 else f"at pixel {dot}"
    return f"The beam is in line {line} after the vertical sync, {place}." if frame else "There is no frame yet."


def step_text(session: Session, step: Step, number: int, total: int) -> str:
    """Write one step.

    Args:
        session: The recording.
        step: The step.
        number: Its number.
        total: Number of all steps.

    Returns:
        The headline, the screen of the debugger and the words.
    """
    row = session.row(step)
    head = f"#### Step {number} of {total}, `{step['file']}` line {step['line']}: `{row.code}`"
    points = [f"- **What:** {row.words}", f"- **RAM:** {memory_words(step)}"]
    chips = " ".join(f"`{name}` gets `${value:02X}`." for name, value in step["tia"][:10])
    points += [f"- **Chips:** {chips}"] if chips else []
    return "\n\n".join([head, console(step), "\n".join([*points, f"- **Picture:** {beam_words(step)}"])])


def scene_steps(session: Session, scene: dict[str, object], shown: set[str], done: int) -> Iterator[str]:
    """Write all steps of a scene.

    Args:
        session: The recording.
        scene: The scene.
        shown: Functions that have a headline. New ones are added.
        done: Number of steps before this scene.

    Yields:
        A headline for each new function, the ways between the steps, and the steps.
    """
    last, total = None, sum(len(it["steps"]) for it in session.scenes)
    for number, step in enumerate(scene["steps"], done + 1):
        yield from introduce(session, step, shown)
        if last not in (None, step["pc"]):
            yield f"The program runs through lines that you know. Type `stepWhile pc!={step['pc']:04x}` to go on."
        yield step_text(session, step, number, total)
        last = step["next"]


def introduce(session: Session, step: Step, shown: set[str]) -> Iterator[str]:
    """Name a function before its first step.

    Args:
        session: The recording.
        step: The step.
        shown: Functions that have a headline. New ones are added.

    Yields:
        A headline.
    """
    function = session.row(step).function
    if function not in shown:
        shown.add(function)
        yield f"### `{function}` in `{step['file']}`"


def all_scenes(session: Session) -> Iterator[str]:
    """Write all scenes.

    Args:
        session: The recording.

    Yields:
        The pieces of the text.
    """
    shown, done = set(), 0
    for number, scene in enumerate(session.scenes):
        start = "Start the program again, and type:" if number else "Type:"
        lines = [f"> {command}  {meaning}".rstrip() for command, meaning in scene["commands"]]
        yield f"---\n\n**{scene['say']}** {start}\n\n{marks.fence('text', lines)}"
        yield from scene_steps(session, scene, shown, done)
        done += len(scene["steps"])


def missing_text(session: Session) -> Iterator[str]:
    """Name the lines that never ran.

    Args:
        session: The recording.

    Yields:
        The list, if there are such lines.
    """
    lost = session.data["missing"]
    if lost:
        lines = "\n".join(f"- `{file}` line {line}: `{code}`" for file, line, code in lost)
        yield f"### Lines that did not run\n\nThese lines never ran in our recordings:\n\n{lines}"


# ---------------------------------------------------------------------------
# The page
# ---------------------------------------------------------------------------


def opening(week: int, title: str, session: Session) -> str:
    """Write the beginning of the page.

    Args:
        week: Number of the week.
        title: Title of the week.
        session: The recording.

    Returns:
        The headline, the way into the debugger and the variables.
    """
    text = (PARTS / "opening.md").read_text(encoding="utf-8").rstrip()
    names = ", ".join(f"`${place:02X}` `{name}`" for place, name in session.data["names"])
    for key, value in {"@WEEK@": f"{week:02}", "@NUMBER@": str(week), "@TITLE@": title, "@NAMES@": names}.items():
        text = text.replace(key, value)
    return text


def nothing_new() -> str:
    """Write the text for a program without new functions.

    Returns:
        The text.
    """
    return (PARTS / "nothing_new.md").read_text(encoding="utf-8").strip()


def write(folder: Path, week: int, title: str, program: str) -> None:
    """Write the second notebook of a week.

    Args:
        folder: Folder of the week.
        week: Number of the week.
        title: Title of the week.
        program: Name of the folder of the program.
    """
    session = Session(program)
    code = f"## All the code, and every line explained\n\n{marks.whole_program(project.folder_of(program))}"
    note = "" if session.fresh else nothing_new()
    first = f"{opening(week, title, session)}\n\n{code}"
    steps = [f"## Every step in the debugger\n\n{note}".rstrip(), *all_scenes(session), *missing_text(session)]
    save(folder, week, first, "\n\n".join(steps))


def save(folder: Path, week: int, first: str, steps: str) -> None:
    """Save the notebook, or two of them if one would be too long for a web page.

    Args:
        folder: Folder of the week.
        week: Number of the week.
        first: The way into the debugger, and the code.
        steps: All steps.
    """
    name, texts = folder.name, {"a": f"{first}\n\n{steps}"}
    if len(texts["a"]) > LONGEST:
        texts = {"a": f"{first}\n\n## Every step in the debugger\n\nAll steps are in [{name}b.md]({name}b.md)."}
        texts["b"] = f"# Week {week}b: Every Step in Stella\n\nFirst read [{name}a.md]({name}a.md).\n\n{steps}"
    end = f"---\n\n[Back to Week {week}]({name}.md) | [All weeks](../README.md#syllabus)"
    for letter, text in texts.items():
        (folder / f"{name}{letter}.md").write_text(f"{text}\n\n{end}\n", encoding="utf-8", newline="\n")
