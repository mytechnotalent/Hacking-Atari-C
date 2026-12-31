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
# File:    record.py
# Desc:    Record what every line of a program does, and make the sessions.
# Created: 2026
"""Record what every line of a program does.

The cartridge runs on the simulated console of ``check_frame.py``. The file of
the linker says which bytes belong to which line of C, so each line becomes one
step: which instructions ran, and what they changed. A line is recorded when it
runs for the first time. ``scenes.json`` says what is held and changed, so that
as many lines as possible run. ``stella.py`` compares the steps with Stella, and
adds the place of the beam.

    python book/tools/record.py
"""

from __future__ import annotations

import copy
import functools
import itertools
import json
import re
import sys
import tempfile
from array import array
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import NamedTuple

import news
import project
import walk
import words
from py65.disassembler import Disassembler

sys.path.insert(0, str(project.ROOT))
import check_frame  # noqa: E402

#: Folder for the recordings.
SESSIONS = project.ROOT / "book" / "sessions"
#: Instructions after which a scene ends.
PATIENCE = 4_000_000
#: Lines that run without a new one until a program without a picture ends.
IDLE = 3000
#: Most instructions of a program that comes to an end.
MOST = 30_000
#: Address behind the last variable. The numbers for the way back lie there.
STACK = 0xE8
#: The last week. Its game is another one than the game before.
LAST = 68
#: Consoles that have come to the beginning of a scene, with the commands for Stella.
REACHED: dict[tuple[str, str, str], tuple[Recorder, list[list[str]]]] = {}
#: Names of the chips by their addresses, for writing.
WRITES = (
    "VSYNC VBLANK WSYNC RSYNC NUSIZ0 NUSIZ1 COLUP0 COLUP1 COLUPF COLUBK CTRLPF REFP0 REFP1 PF0 PF1 PF2 "
    "RESP0 RESP1 RESM0 RESM1 RESBL AUDC0 AUDC1 AUDF0 AUDF1 AUDV0 AUDV1 GRP0 GRP1 ENAM0 ENAM1 ENABL HMP0 "
    "HMP1 HMM0 HMM1 HMBL VDELP0 VDELP1 VDELBL RESMP0 RESMP1 HMOVE HMCLR CXCLR"
).split()
#: Names of the chips for things that have touched, for reading.
READS = "CXM0P CXM1P CXP0FB CXP1FB CXM0FB CXM1FB CXBLPF CXPPMM".split()
#: Registers that a condition can ask for, with their places in a step.
WAITS = {"sp": 3, "a": 0, "y": 2, "x": 1}
#: Joystick directions and the button, with their commands in Stella.
KEYS = {"up": "joy0Up", "down": "joy0Down", "left": "joy0Left", "right": "joy0Right", "button": "joy0Fire"}


class Place(NamedTuple):
    """A line of code."""

    #: Name of the file.
    file: str
    #: Number of the line.
    line: int


class Program(NamedTuple):
    """A finished program and everything that is known about it."""

    #: Folder of the source files.
    folder: Path
    #: Bytes of the cartridge.
    rom: bytes
    #: The line for each address.
    lines: dict[int, Place]
    #: Address of each name.
    names: dict[str, int]
    #: The words for each file.
    walks: dict[str, list[words.Line]]


# ---------------------------------------------------------------------------
# Which bytes belong to which line
# ---------------------------------------------------------------------------


def read_debug(path: Path) -> dict[str, dict[int, dict[str, str]]]:
    """Read the file that the linker wrote for debuggers.

    Args:
        path: The file.

    Returns:
        All entries by their kind and number.
    """
    found: dict[str, dict[int, dict[str, str]]] = defaultdict(dict)
    for row in path.read_text(encoding="utf-8").splitlines():
        kind, _, rest = row.partition("\t")
        fields = dict(re.findall(r'(\w+)=("[^"]*"|[^,]*)', rest))
        if "id" in fields:
            found[kind][int(fields["id"])] = fields
    return found


def read_lines(path: Path) -> dict[int, Place]:
    """Find the line of code for every address.

    Args:
        path: The file that the linker wrote for debuggers.

    Returns:
        The line for each address. Lines of C win over lines of assembly.
    """
    data = read_debug(path)
    found: dict[int, Place] = {}
    for entry in sorted(data["line"].values(), key=lambda fields: int(fields.get("type", 0))):
        name = Path(data["file"][int(entry["file"])]["name"].strip('"')).name
        for number in filter(None, entry.get("span", "").split("+")):
            for address in span_addresses(data, int(number)):
                put_line(found, address, Place(name, int(entry["line"])))
    return found


def span_addresses(data: dict[str, dict[int, dict[str, str]]], number: int) -> range:
    """List the addresses of one piece of the cartridge.

    Args:
        data: All entries.
        number: Number of the piece.

    Returns:
        Its addresses.
    """
    span = data["span"][number]
    start = int(data["seg"][int(span["seg"])]["start"], 16) + int(span["start"])
    return range(start, start + int(span["size"]))


def put_line(found: dict[int, Place], address: int, place: Place) -> None:
    """Remember the line of an address, if it is a file of the program.

    Args:
        found: All lines so far.
        address: The address.
        place: The line.
    """
    if place.file.endswith((".c", ".s")):
        found[address] = place


def own_files(folder: Path) -> list[Path]:
    """List the source files and header files of a program.

    Args:
        folder: Folder of the program.

    Returns:
        The files in their order.
    """
    return [path for path in sorted(folder.iterdir()) if path.is_file() and path.suffix in (".c", ".h", ".s")]


def load(folder: Path, out: Path) -> Program:
    """Build a program and read everything about it.

    Args:
        folder: Folder of the program.
        out: Folder for the finished files.

    Returns:
        The program.
    """
    made, faults = project.build(folder, out)
    assert not faults, faults
    known = words.names(folder)
    walks = {path.name: walk.explain(path, known) for path in own_files(folder)}
    lines = {address: place for address, place in read_lines(made.debug).items() if place.file in walks}
    return Program(folder, made.rom.read_bytes(), lines, project.addresses(made.labels), walks)


# ---------------------------------------------------------------------------
# Running
# ---------------------------------------------------------------------------


class Recorder(check_frame.Console):
    """The console, which also remembers what each line stores in the chips."""

    def __init__(self, program: Program) -> None:
        """Switch on.

        Args:
            program: The program.
        """
        self.stores: list[tuple[str, int]] = []
        self.visited: set[int] = set()
        self.passed = array("Q")
        self.touched: dict[str, int] = {}
        self.clears = 0
        self.written: set[int] = set()
        self.program = program
        super().__init__(program.rom)

    def __setitem__(self, address: int, value: int) -> None:
        """Write one byte.

        Args:
            address: The address.
            value: The byte.
        """
        super().__setitem__(address, value)
        low = address & 0x1FFF
        if 0x80 <= low < 0x100:
            self.written.add(low)
        if low < len(WRITES):
            self.store(WRITES[low], value)
        elif low in (0x294, 0x296):
            self.stores.append(("TIM1T" if low == 0x294 else "TIM64T", value))

    def store(self, name: str, value: int) -> None:
        """Remember a store in the TIA. The second picture forgets what has touched, as on a real console.

        Args:
            name: Name of the place in the TIA.
            value: The byte.
        """
        self.stores.append((name, value))
        self.clears += bool(self.touched) and name == "CXCLR"
        if self.clears > 1:
            self.touched = dict.fromkeys(self.touched, 0)

    def __getitem__(self, address: int) -> int:
        """Read one byte.

        Args:
            address: The address.

        Returns:
            The byte. For things that have touched, it is the one of the scene.
        """
        low = address & 0x1FFF
        if self.touched and low < len(READS):
            return self.touched.get(READS[low], 0)
        return super().__getitem__(address)

    def registers(self) -> list[int]:
        """Read the registers.

        Returns:
            The numbers of A, X, Y and SP.
        """
        return [self.cpu.a, self.cpu.x, self.cpu.y, self.cpu.sp]

    def step(self) -> None:
        """Run one instruction, and remember its address and what comes after it."""
        self.visited.add(self.cpu.pc)
        super().step()
        self.passed.append(int.from_bytes([*self.cpu.pc.to_bytes(2), *self.registers()]))

    def read_riot(self, address: int) -> int:
        """Read the joystick, the switches or the timer.

        Args:
            address: Address in the RIOT chip.

        Returns:
            The byte. A load reads the timer in its fourth cycle, not in its first.
        """
        if address & 0x05 != 0x04:
            return super().read_riot(address)
        left, _ = self.timer.read(self.cpu.processorCycles + 3)
        return left

    def go_to(self, address: int) -> None:
        """Run until the program comes to an address.

        Args:
            address: The address.

        Raises:
            RuntimeError: If the program never comes there.
        """
        for _ in range(PATIENCE):
            self.step()
            if self.cpu.pc == address:
                return
        raise RuntimeError(f"{self.program.folder.name} never comes to {address:x}")

    def place(self) -> Place | None:
        """Find the line that runs next.

        Returns:
            The line. All assembly of one file counts as one line.
        """
        found = self.program.lines.get(self.cpu.pc)
        return Place(found.file, 0) if found and found.file.endswith(".s") else found


def chip_name(place: int, text: str) -> str:
    """Name a place of the TIA. Reading and writing have other names.

    Args:
        place: Address in the instruction.
        text: The instruction.

    Returns:
        The name in small letters, or an empty text.
    """
    if text.startswith("st"):
        return WRITES[place].lower() if place < len(WRITES) else ""
    reads = [*READS, *(f"INPT{number}" for number in range(6))]
    return reads[place].lower() if place < len(reads) else ""


def decode(console: Recorder, address: int, names: dict[int, str]) -> str:
    """Write one instruction as text.

    Args:
        console: The console.
        address: Address of the instruction.
        names: Name of each address.

    Returns:
        The instruction, with names in place of addresses.
    """
    text = Disassembler(console.cpu).instruction_at(address)[1].lower()
    found = re.search(r"\$([0-9a-f]{2,4})", text)
    if not found or "#" in text:
        return text
    place = int(found[1], 16)
    inside = re.sub(r"\[(\d+)\]", r"+\1", name_of(place, names)) if 0x80 <= place < 0x100 else ""
    return text.replace(found[0], chip_name(place, text) or inside or names.get(place, found[0]))


def run_line(console: Recorder, names: dict[int, str]) -> list[str]:
    """Run all instructions of one line.

    Args:
        console: The console.
        names: Name of each address.

    Returns:
        The instructions, without repeating the ones of a loop.
    """
    here, ran, last = console.place(), {}, None
    while (console.place() or here) == here and console.cpu.pc != last:
        last = console.cpu.pc
        if last not in ran:
            ran[last] = f"{last:04X}  {decode(console, last, names)}"
        console.step()
    return list(ran.values())


def changes(before: bytes, after: bytes, names: dict[int, str]) -> list[list[object]]:
    """Compare the variables.

    Args:
        before: The RAM before the line.
        after: The RAM after the line.
        names: Name of each address.

    Returns:
        Address, name, old and new number of each changed byte.
    """
    rows = [(place + 0x80, old, new) for place, (old, new) in enumerate(zip(before, after)) if old != new]
    return [[place, name_of(place, names), old, new] for place, old, new in rows]


def name_of(place: int, names: dict[int, str]) -> str:
    """Find the variable that owns a byte.

    Args:
        place: Address of the byte.
        names: Name of each address.

    Returns:
        The name, with a number in brackets inside of a table.
    """
    if place in names:
        return names[place]
    start = max((address for address in names if 0x80 <= address < place), default=0)
    return f"{names[start]}[{place - start}]" if start and names[start].startswith("g_") and place < 0xE8 else ""


def look(console: Recorder, before: bytes, names: dict[int, str]) -> dict[str, object]:
    """Look at everything after a line has run.

    Args:
        console: The console.
        before: The RAM before the line.
        names: Name of each address.

    Returns:
        The registers, the RAM, and what has changed.
    """
    found = {"next": console.cpu.pc, "ram": console.ram.hex(), "regs": console.registers()}
    return found | {"vars": changes(before, console.ram, names), "tia": [*dict(console.stores).items()]}


def record_line(console: Recorder, names: dict[int, str]) -> dict[str, object]:
    """Run one line and remember everything about it.

    Args:
        console: The console.
        names: Name of each address.

    Returns:
        The step.
    """
    place, start, before = console.place(), console.cpu.pc, bytes(console.ram)
    console.stores, begin = [], len(console.passed)
    ran = run_line(console, names)
    step = {"file": place.file, "line": place.line, "pc": start, "span": [begin, len(console.passed)], "asm": ran}
    return step | look(console, before, names)


# ---------------------------------------------------------------------------
# Scenes
# ---------------------------------------------------------------------------


def reach(program: Program, before: str, places: str) -> tuple[Recorder, list[list[str]]]:
    """Switch the console on, and bring it to the beginning of a scene.

    Args:
        program: The program.
        before: What is held on the way there.
        places: The functions to go to, one after the other.

    Returns:
        The console and the commands that do the same in Stella.
    """
    key = (program.folder.name, before, places)
    if key not in REACHED:
        REACHED[key] = go_there(program, before, places)
    console, commands = REACHED[key]
    return copy.deepcopy(console, {id(program): program}), list(commands)


def go_there(program: Program, before: str, places: str) -> tuple[Recorder, list[list[str]]]:
    """Run a program until the beginning of a scene.

    Args:
        program: The program.
        before: What is held on the way there.
        places: The functions to go to, one after the other.

    Returns:
        The console and the commands that do the same in Stella.
    """
    console = Recorder(program)
    commands = press(console, before)
    for name in places.split(" then "):
        console.go_to(program.names[name])
        commands.append([f"stepWhile pc!={program.names[name]:x}", name])
    return console, commands + let_go(console, before)


def prepare(program: Program, scene: dict[str, object]) -> tuple[Recorder, list[list[str]]]:
    """Get the console ready for a scene.

    Args:
        program: The program.
        scene: The scene.

    Returns:
        The console and the commands that do the same in Stella.
    """
    console, commands = reach(program, scene.get("before", ""), scene.get("from", "main"))
    commands += press(console, scene.get("hold", ""))
    commands += change_ram(console, scene.get("set", {}))
    console.touched = scene.get("touch", {})
    return console, commands


def press(console: Recorder, keys: str) -> list[list[str]]:
    """Hold the joystick.

    Args:
        console: The console.
        keys: Names of directions and of the button.

    Returns:
        The commands for Stella.
    """
    console.hold(keys)
    rows = [[f"{KEYS[key]} 0", f"{key} is held"] for key in keys.split(" and ") if key in KEYS]
    return rows + ([["swchb 3e", "the reset switch is held"]] if keys == "reset" else [])


def let_go(console: Recorder, keys: str) -> list[list[str]]:
    """Let the joystick go again.

    Args:
        console: The console.
        keys: Names of directions and of the button that were held.

    Returns:
        The commands for Stella.
    """
    console.hold("")
    return [[f"{KEYS[key]} 1", f"{key} is not held any more"] for key in keys.split(" and ") if key in KEYS]


def change_ram(console: Recorder, values: dict[str, int]) -> list[list[str]]:
    """Put numbers into variables.

    Args:
        console: The console.
        values: The new number of each variable. ``name+1`` is the next byte.

    Returns:
        The commands for Stella.
    """
    rows = []
    for key, value in values.items():
        name, _, more = key.partition("+")
        place = console.program.names[name] + int(more or 0)
        console.ram[place - 0x80] = value
        rows.append([f"ram ${place:x} #{value}", f"{name}{f'[{more}]' if more else ''} = {value}"])
    return rows


def step_once(console: Recorder, known: set[int], names: dict[int, str]) -> dict[str, object] | None:
    """Run one line, and record it if it is new.

    Args:
        console: The console.
        known: Addresses at which a recorded step began. New ones are added.
        names: Name of each address.

    Returns:
        The step, or nothing if the line is known or belongs to no file.
    """
    place = console.cpu.pc
    if place not in known and place not in console.visited and console.place():
        known.add(place)
        return record_line(console, names)
    run_line(console, {})
    return None


def play(program: Program, scene: dict[str, object], known: set[int], names: dict[int, str]) -> dict[str, object]:
    """Record all new lines of a scene.

    Args:
        program: The program.
        scene: The scene.
        known: Addresses at which a recorded step began. New ones are added.
        names: Name of each address.

    Returns:
        The scene with its commands and steps.
    """
    (console, commands), steps = prepare(program, scene), []
    begin = console.cpu.pc
    last, idle = scene.get("frames", 3) + len(console.starts), 0
    while (len(console.starts) < last or not steps and len(console.starts) < last + 3) and idle < IDLE:
        found = step_once(console, known, names)
        steps += [found] if found else []
        idle = 0 if found or console.starts else idle + 1
    return {"say": scene["say"], "commands": commands, "steps": steps, "begin": begin, "passed": console.passed}


def touches(name: str, line: words.Line, places: set[tuple[str, int]]) -> bool:
    """Check if a piece of code is among some places.

    Args:
        name: Name of the file.
        line: The piece of code, which can have several lines.
        places: The places.

    Returns:
        Whether one of its lines is there.
    """
    return any((name, number) in places for number in range(line.first, line.last + 1))


def missing(program: Program, scenes: list[dict[str, object]]) -> list[list[object]]:
    """List the lines of new functions that never ran.

    Args:
        program: The program.
        scenes: All recorded scenes.

    Returns:
        File, number and code of each line.
    """
    ran = {(step["file"], step["line"]) for scene in scenes for step in scene["steps"]}
    has_code = set(program.lines.values())
    rows = [(name, line) for name, lines in program.walks.items() if name.endswith(".c") for line in lines]
    names = {tuple(it) for it in fresh(program)}
    rows = [(name, line) for name, line in rows if (name, line.function) in names]
    lost = [(name, line) for name, line in rows if touches(name, line, has_code) and not touches(name, line, ran)]
    return [[name, line.first, line.code] for name, line in lost]


def best_names(program: Program) -> dict[int, str]:
    """Pick one name for each address.

    Args:
        program: The program.

    Returns:
        The name of each address. Names of the program win over those of the linker.
    """
    good = [name for name in program.names if not re.match(r"_|L[0-9A-F]{4}$|RAM_|ROM_", name)]
    ordered = sorted(good, key=lambda name: (name.startswith("g_"), name))
    return {program.names[name]: name for name in ordered}


def fits(program: Program, scene: dict[str, object]) -> bool:
    """Check if a program can play a scene.

    Args:
        program: The program.
        scene: The scene.

    Returns:
        Whether all its functions and variables exist.
    """
    needed = [*scene.get("from", "main").split(" then "), *scene.get("set", {})]
    return all(key.partition("+")[0] in program.names for key in needed)


def scenes_of(program: Program) -> list[dict[str, object]]:
    """List the scenes of a program: its own ones, then those of the weeks before in the same part.

    Args:
        program: The program.

    Returns:
        All scenes that the program can play.
    """
    scenes = json.loads((Path(__file__).with_name("scenes.json")).read_text(encoding="utf-8"))
    number = project.number_of(program.folder.name)
    first = number if number == LAST else project.part_of(number).first
    names = [name for name in reversed(scenes) if name != "first" and first <= int(name) <= number]
    found = [scene for name in names for scene in scenes[name] if fits(program, scene)]
    return [scenes["first"], *sorted(found, key=lambda scene: scene.get("from") != "StartGame")]


def only_new(program: Program, scenes: list[dict[str, object]]) -> list[dict[str, object]]:
    """Keep only the steps of functions that are new, if there are any.

    Args:
        program: The program.
        scenes: All recorded scenes.

    Returns:
        The scenes with the steps that the book shows.
    """
    names = {tuple(it) for it in fresh(program)}
    if names:
        for scene in scenes:
            scene["steps"] = [it for it in scene["steps"] if (it["file"], function_of(program, it)) in names]
    return [add_way(add_waits(scene)) for scene in scenes if scene["steps"]]


def stop_at(passed: array[int]) -> str:
    """Write the condition that brings the debugger to the end of a step.

    Args:
        passed: Address and registers after each instruction since the step before.

    Returns:
        The condition. If the program comes past the address with other registers before, it also asks for them.
    """
    last, *numbers = passed[-1] >> 32, *(passed[-1] & 0xFFFFFFFF).to_bytes(4)
    early = [(it & 0xFFFFFFFF).to_bytes(4) for it in passed[:-1] if it >> 32 == last and it != passed[-1]]
    choices = (names for size in range(5) for names in itertools.combinations(WAITS, size))
    fits = (it for it in choices if all(any(other[WAITS[n]] != numbers[WAITS[n]] for n in it) for other in early))
    return "||".join([f"pc!={last:04x}", *(f"{name}!=${numbers[WAITS[name]]:02x}" for name in next(fits))])


def add_waits(scene: dict[str, object]) -> dict[str, object]:
    """Say how to come from each step to the next one.

    Args:
        scene: The scene, with everything that its program has passed.

    Returns:
        The scene with the condition for each step.
    """
    passed, begin = scene.pop("passed"), scene["steps"][0]["span"][0]
    for step in scene["steps"]:
        _, end = step.pop("span")
        step["wait"] = stop_at(passed[begin:end])
        begin = end
    return scene


def add_way(scene: dict[str, object]) -> dict[str, object]:
    """Say how to come to the first step of a scene, if the scene does not begin with it.

    Args:
        scene: The scene, and the address at which it begins.

    Returns:
        The scene with one more command for Stella, and without the address.
    """
    first = scene["steps"][0]["pc"]
    if first != scene.pop("begin"):
        scene["commands"].append([f"stepWhile pc!={first:04x}", "here the steps begin"])
    return scene


def function_of(program: Program, step: dict[str, object]) -> str:
    """Find the function of a step.

    Args:
        program: The program.
        step: The step.

    Returns:
        Its name, or nothing for assembly and for lines outside of all functions.
    """
    lines = program.walks[step["file"]]
    return next((it.function for it in lines if it.first <= step["line"] <= it.last), "")


def record(folder: Path) -> str:
    """Record one program and write its session.

    Args:
        folder: Folder of the program.

    Returns:
        A line that says how much was recorded.
    """
    with tempfile.TemporaryDirectory() as out:
        program = load(folder, Path(out))
    data = collect(program)
    text = json.dumps(data, separators=(",", ":"), ensure_ascii=False)
    (SESSIONS / f"{folder.name}.json").write_text(text, encoding="utf-8")
    steps = sum(len(it["steps"]) for it in data["scenes"])
    return f"{folder.name}: {steps} steps, {len(data['missing'])} lines never ran"


def collect(program: Program) -> dict[str, object]:
    """Play all scenes of a program and collect everything about it.

    Args:
        program: The program.

    Returns:
        The whole session.
    """
    names, known = best_names(program), set()
    played = [play(program, scene, known, names) for scene in scenes_of(program)]
    data = {"missing": missing(program, played), "scenes": only_new(program, played)}
    data |= {"names": boxes(program), "walks": program.walks, "fresh": fresh(program)}
    folder = program.folder
    return data | {"end": at_the_end(program), "texts": news.texts(folder)} | news.words_of(folder)


@functools.cache
def function_texts(folder: Path) -> dict[tuple[str, str], str]:
    """Read all functions of a program.

    Args:
        folder: Folder of the program.

    Returns:
        The code of each function by its file and name.
    """
    known = words.names(folder)
    found: dict[tuple[str, str], str] = defaultdict(str)
    for path in project.sources(folder):
        for line in walk.explain(path, known):
            found[path.name, line.function] += line.code + "\n"
    return found


def fresh(program: Program) -> list[list[str]]:
    """List the functions that no chapter before has in the same form.

    Args:
        program: The program.

    Returns:
        File and name of each new function.
    """
    older = [function_texts(path) for path in project.programs() if path.name < program.folder.name]
    own = function_texts(program.folder)
    return [list(key) for key, code in own.items() if key[1] and not any(texts.get(key) == code for texts in older)]


def stands_still(console: Recorder) -> bool:
    """Run one instruction.

    Args:
        console: The console.

    Returns:
        Whether it jumps to itself, so that the program does nothing more.
    """
    place = console.cpu.pc
    console.step()
    return console.cpu.pc == place


def at_the_end(program: Program) -> dict[str, object]:
    """Run a program until it does nothing more, and look at its variables.

    Args:
        program: The program.

    Returns:
        The address of the last instruction, the condition for the debugger, and address, name and number of each
        byte. A program that goes on for ever gives nothing.
    """
    console = Recorder(program)
    console.go_to(program.names["main"])
    console.written.clear()
    for _ in range(MOST):
        if stands_still(console):
            rows = final_rows(program, console)
            return {"pc": console.cpu.pc, "wait": wait_for(program, console.cpu.pc, rows), "rows": rows}
    return {}


def early_visits(program: Program, last: int) -> list[bytes]:
    """Find out if a program comes past its last instruction before its work is done.

    Args:
        program: The program.
        last: Address of the last instruction.

    Returns:
        The RAM at each visit but the last one.
    """
    console, visits = Recorder(program), []
    console.go_to(program.names["main"])
    while not stands_still(console):
        visits += [bytes(console.ram)] if console.cpu.pc == last else []
    return visits[:-1]


def wait_for(program: Program, last: int, rows: list[list[object]]) -> str:
    """Write the condition that brings the debugger to the end of a program.

    Args:
        program: The program.
        last: Address of the last instruction.
        rows: Address, name and number of each byte at the end.

    Returns:
        The condition. If the program comes past the address before, it also asks for a variable.
    """
    visits = early_visits(program, last)
    if not visits:
        return f"pc!={last:04x}"
    late = (row for row in rows if "[" not in row[1] and all(ram[row[0] - 0x80] != row[2] for ram in visits))
    _, name, value = next(late)
    return f"pc!={last:04x}||*{name}!={value:x}"


def final_rows(program: Program, console: Recorder) -> list[list[object]]:
    """List all variables with their numbers.

    Args:
        program: The program.
        console: The console after the program has done its work.

    Returns:
        Address, name and number of each byte.
    """
    names = {place: name for place, name in boxes(program)}
    ends = max([0x7F, *names, *(it for it in console.written if it < STACK)])
    rows = [(place, name_of(place, names)) for place in range(min(names, default=ends + 1), ends + 1)]
    return [[place, name, console.ram[place - 0x80]] for place, name in rows if name]


def boxes(program: Program) -> list[list[object]]:
    """List the variables in the RAM.

    Args:
        program: The program.

    Returns:
        Address and name of each variable.
    """
    found = [[place, name] for name, place in program.names.items() if 0x80 <= place < 0x100 and name.startswith("g_")]
    return sorted(found)


def main() -> int:
    """Record all programs, several at once.

    Returns:
        Always ``0``. A program that cannot be recorded stops everything.
    """
    SESSIONS.mkdir(exist_ok=True)
    chosen = project.chosen(sys.argv[1:])
    with ProcessPoolExecutor(8) as pool:
        for line in pool.map(record, chosen):
            print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
