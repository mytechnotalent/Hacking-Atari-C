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
# File:    pack_rooms.py
# Desc:    Turn rooms.txt into tables for the C version of the game.
# Created: 2026
r"""Turn rooms.txt into tables for the C version of the game.

Every room is checked first, because a bad one is hard to notice in the game: a
wall that is too thin can be walked through, and an exit without an opening on
the other side traps the keeper in a wall. The rooms must also fit together as
a flat map, so that going back always leads back.

    python pack_rooms.py

See Also:
--------
* ``build.ps1`` -- runs this file before it compiles the game.
"""

from __future__ import annotations

import sys
from collections.abc import Iterator
from pathlib import Path
from typing import NamedTuple

# ---------------------------------------------------------------------------
# The rooms in numbers
# ---------------------------------------------------------------------------

#: Folder of the project.
ROOT = Path(__file__).resolve().parent
#: Lines of a drawing.
BANDS = 12
#: Characters of a line. The other half of a room is a mirror.
HALF_COLUMNS = 20
#: Most drawings. The kernel finds the walls with one index of 8 bits.
MAX_DRAWINGS = 256 // BANDS
#: Column and row step of each exit on the map.
STEPS = {"up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0)}
#: The exit that leads back.
BACK = {"up": "down", "down": "up", "left": "right", "right": "left"}
#: Column of the wall that closes the left side. The TIA draws it one pixel to the left.
BLOCK_LEFT = 1
#: Column of the wall that closes the right side.
BLOCK_RIGHT = 153
#: First lines of both files.
LICENSE = """/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/* Made by pack_rooms.py from rooms.txt. Do not edit. */
"""
#: Name of each table and its comment.
TABLES = (
    ("pf0", "Walls in columns 0 to 3 of each band."),
    ("pf1", "Walls in columns 4 to 11 of each band."),
    ("pf2", "Walls in columns 12 to 19 of each band."),
    ("firsts", "First wall table entry of each room."),
    ("blocks", "Column of the wall that closes one side, or 0."),
    ("ground", "Ground color of each room."),
    ("walls", "Wall color of each room."),
    ("up", "Room above each room."),
    ("down", "Room below each room."),
    ("left", "Room to the left of each room."),
    ("right", "Room to the right of each room."),
)


class Room(NamedTuple):
    """One room of the file."""

    #: Lines of the drawing.
    art: list[str]
    #: Lines of the drawing with its gate closed, or nothing.
    shut: list[str]
    #: Name of the room behind each exit.
    exits: dict[str, str]
    #: Colors of the ground and of the walls.
    colors: dict[str, int]


# ---------------------------------------------------------------------------
# Reading
# ---------------------------------------------------------------------------


def require(good: bool, message: str) -> None:
    """Stop if something is wrong.

    Args:
        good: What must be true.
        message: What to say if it is not.

    Raises:
        ValueError: If it is not true.
    """
    if not good:
        raise ValueError(message)


def read_word(room: Room, words: list[str]) -> bool:
    """Read a line with a color or an exit.

    Args:
        room: The room. It is changed.
        words: Words of the line.

    Returns:
        False if the line has another meaning.
    """
    if len(words) != 2:
        return False
    if words[0] in ("ground", "walls"):
        room.colors[words[0]] = int(words[1], 16)
    elif words[0] in BACK:
        room.exits[words[0]] = words[1]
    return words[0] in ("ground", "walls") or words[0] in BACK


def read_room(lines: list[tuple[int, str]]) -> Room:
    """Read the lines of one room.

    Args:
        lines: Number and text of each line behind the name.

    Returns:
        The room.
    """
    room = Room([], [], {}, {})
    for number, line in lines:
        if set(line) <= {"#", "."}:
            (room.shut if "shut" in [text for i, text in lines if i < number] else room.art).append(line)
        elif line != "shut":
            require(read_word(room, line.split()), f"line {number}: cannot read '{line}'")
    return room


def read_rooms(text: str) -> dict[str, Room]:
    """Read the file of rooms.

    Args:
        text: Contents of the file.

    Returns:
        The rooms by name, in the order of the file.
    """
    lines = [(i, line.strip()) for i, line in enumerate(text.splitlines(), 1)]
    lines = [(i, line) for i, line in lines if line and not line.startswith(";")]
    starts = [i for i, (_, line) in enumerate(lines) if line.split()[0] == "room" and len(line.split()) == 2]
    require(starts[:1] == [0], "line 1: expected a room first")
    names = [lines[i][1].split()[1] for i in starts]
    require(len(set(names)) == len(names), "a name of a room is used twice")
    return {name: read_room(lines[i + 1 : end]) for name, i, end in zip(names, starts, [*starts[1:], len(lines)])}


# ---------------------------------------------------------------------------
# Checking
# ---------------------------------------------------------------------------


def edge(room: Room, side: str) -> str:
    """Get the walls along one edge of a room.

    Args:
        room: The room.
        side: ``up``, ``down``, ``left`` or ``right``.

    Returns:
        The characters along that edge.
    """
    if side in ("up", "down"):
        return room.art[0 if side == "up" else -1]
    return "".join(line[0] for line in room.art)


def check_size(name: str, art: list[str], what: str = "") -> None:
    """Check the size of a drawing.

    Args:
        name: Name of the room.
        art: Lines of the drawing.
        what: Name of the drawing, if it is not the first one.
    """
    right = len(art) == BANDS and all(len(line) == HALF_COLUMNS for line in art)
    require(right, f"{name}: {what}needs {BANDS} lines of {HALF_COLUMNS}")


def check_walls(name: str, room: Room) -> None:
    """Check the drawing and the colors of a room.

    Args:
        name: Name of the room.
        room: The room.
    """
    check_size(name, room.art)
    require(len(room.colors) == 2, f"{name}: needs ground and walls colors")
    for band, line in enumerate(room.art, 1):
        runs = (line + line[::-1]).replace(".", " ").split()
        require(all(len(run) > 1 for run in runs), f"{name}: wall too thin on line {band}")


def check_exit(name: str, side: str, rooms: dict[str, Room]) -> None:
    """Check one side of a room.

    Args:
        name: Name of the room.
        side: The side.
        rooms: All rooms.
    """
    room, back, other = rooms[name], BACK[side], rooms[name].exits.get(side)
    if other is None:
        sideways = side in ("left", "right") and back in room.exits
        return require("." not in edge(room, side) or sideways, f"{name}: open {side} edge, no exit")
    require(other in rooms, f"{name}: no room called {other}")
    require(rooms[other].exits.get(back) == name, f"{name}: {other} does not lead back {back}")
    require("." in edge(room, side), f"{name}: {side} exit has no opening")
    return require(edge(room, side) == edge(rooms[other], back), f"{name}: {side} opening differs in {other}")


def check_shut(name: str, room: Room) -> None:
    """Check the drawing of a room with its gate closed.

    The keeper can't get below a gate in the middle of a room, so what hangs
    below its solid line may be thin.

    Args:
        name: Name of the room.
        room: The room.
    """
    check_size(name, room.shut, "shut ")
    solid = "#" * HALF_COLUMNS
    require(solid in room.shut, f"{name}: shut gate leaves a way past")
    for band, (line, shut) in enumerate(zip(room.art, room.shut)):
        require(("#", ".") not in zip(line, shut), f"{name}: shut opens line {band + 1}")
        require(band >= room.shut.index(solid) or line == shut, f"{name}: shut differs above the gate")


def neighbors(name: str, place: tuple[int, int], rooms: dict[str, Room]) -> Iterator[tuple[str, tuple[int, int]]]:
    """List the rooms next to a room.

    Args:
        name: Name of the room.
        place: Column and row of the room on the map.
        rooms: All rooms.

    Yields:
        Name and place of each room behind an exit.
    """
    for side, other in rooms[name].exits.items():
        yield other, (place[0] + STEPS[side][0], place[1] + STEPS[side][1])


def check_map(rooms: dict[str, Room]) -> None:
    """Check that the rooms fit together as a flat map.

    Args:
        rooms: All rooms, with exits that are already checked.
    """
    todo = [next(iter(rooms))]
    places = {todo[0]: (0, 0)}
    for name in todo:
        for other, place in neighbors(name, places[name], rooms):
            todo += [other] * (other not in places)
            require(places.setdefault(other, place) == place, f"{name}: the exit to {other} bends the map")
    require(len(set(places.values())) == len(places), "two rooms are in the same place on the map")
    require(len(places) == len(rooms), "there is a room without a way to get there")


def check_rooms(rooms: dict[str, Room]) -> None:
    """Check everything.

    Args:
        rooms: All rooms.
    """
    drawings = sum(1 + bool(room.shut) for room in rooms.values())
    require(drawings <= MAX_DRAWINGS, f"needs 1 to {MAX_DRAWINGS} drawings")
    for name, room in rooms.items():
        check_walls(name, room)
    for name, room in rooms.items():
        _ = [check_exit(name, side, rooms) for side in BACK]
        _ = room.shut and check_shut(name, room)
    check_map(rooms)


# ---------------------------------------------------------------------------
# Tables
# ---------------------------------------------------------------------------


def find_block(room: Room) -> int:
    """Find out which side of a room must be walled off.

    Args:
        room: The room.

    Returns:
        Column of the wall, or 0 if both sides are the same.
    """
    left, right = "left" in room.exits, "right" in room.exits
    return 0 if left == right else BLOCK_RIGHT if left else BLOCK_LEFT


def pack_walls(line: str) -> tuple[int, int, int]:
    """Pack one line of a drawing into playfield bytes.

    Args:
        line: The 20 characters.

    Returns:
        The values of PF0, PF1 and PF2.
    """
    bits = [char == "#" for char in line]
    pf0 = sum(bit << (4 + i) for i, bit in enumerate(bits[:4]))
    pf1 = sum(bit << (7 - i) for i, bit in enumerate(bits[4:12]))
    return pf0, pf1, sum(bit << i for i, bit in enumerate(bits[12:]))


def make_tables(rooms: dict[str, Room]) -> dict[str, list[int]]:
    """Work out the values of every table.

    Args:
        rooms: All rooms, already checked.

    Returns:
        The values by name of the table.
    """
    names, all_rooms = list(rooms), list(rooms.values())
    lines = [line for room in all_rooms for line in room.art] + [line for room in all_rooms for line in room.shut]
    tables = dict(zip(("pf0", "pf1", "pf2"), map(list, zip(*map(pack_walls, lines)))))
    tables["firsts"] = [i * BANDS for i in range(len(names))]
    tables["blocks"] = [find_block(room) for room in all_rooms]
    tables |= {name: [room.colors[name] for room in all_rooms] for name in ("ground", "walls")}
    return tables | {side: [names.index(room.exits.get(side, names[0])) for room in all_rooms] for side in BACK}


# ---------------------------------------------------------------------------
# Writing
# ---------------------------------------------------------------------------


def make_names(rooms: dict[str, Room]) -> Iterator[str]:
    """Write the numbers of the rooms.

    Args:
        rooms: All rooms.

    Yields:
        Lines of C.
    """
    for index, name in enumerate(rooms):
        yield f"/** Number of the {name} room. */\n#define ROOM_{name.upper()} {index}\n"
    for index, name in enumerate((name for name, room in rooms.items() if room.shut), len(rooms)):
        yield f"/** First wall entry of {name}, gate shut. */\n#define FIRST_{name.upper()}_SHUT {index * BANDS}\n"


def write_files(rooms: dict[str, Room]) -> None:
    """Write both C files.

    Args:
        rooms: All rooms, already checked.
    """
    tables = make_tables(rooms)
    names = "".join(f"/** {text} */\nextern const unsigned char g_room_{name}[];\n" for name, text in TABLES)
    rows = {name: ", ".join(f"0x{value:02X}" for value in tables[name]) for name, _ in TABLES}
    data = "".join(f"/** {text} */\nconst unsigned char g_room_{name}[] = {{{rows[name]}}};\n" for name, text in TABLES)
    guard = f"\n#ifndef ROOM_DATA_H\n#define ROOM_DATA_H\n\n{''.join(make_names(rooms))}\n{names}\n#endif\n"
    (ROOT / "include" / "room_data.h").write_text(LICENSE + guard, newline="\n")
    (ROOT / "src" / "room_data.c").write_text(f'{LICENSE}\n#include "room_data.h"\n\n{data}', newline="\n")


def main() -> int:
    """Pack all rooms.

    Returns:
        ``0`` if every room is good, else ``1``.
    """
    try:
        rooms = read_rooms((ROOT / "rooms.txt").read_text(encoding="utf-8"))
        check_rooms(rooms)
    except ValueError as error:
        return print(f"rooms.txt: {error}") or 1
    write_files(rooms)
    print(f"Packed {len(rooms)} rooms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
