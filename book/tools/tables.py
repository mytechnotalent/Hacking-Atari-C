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
# File:    tables.py
# Desc:    Say in words what stands in each line of a table.
# Created: 2026
"""Say in words what stands in each line of a table."""

from __future__ import annotations

import itertools
import re
from typing import NamedTuple

#: One number, or a name for it.
ENTRY = re.compile(r"0x[0-9A-Fa-f]+|-?\b\d+\b|\b[A-Z][A-Z_0-9]+\b")
#: The items of the game, by their number.
ITEMS = ["the crank", "the foghorn", "the lens", "the key"]
#: The gates of the game, by their number.
GATES = ["the sluice", "the tower door", "the lair of the eel"]
#: The sounds of the game, by their number.
SOUNDS = ["the blast", "the spit", "a hit eel", "a dying eel", "a hit keeper", "picking up", "dropping", "a gate"]
#: The rooms of the game, by their number.
ROOMS = ["the Rocks", "the Pier", "the Boathouse", "the Tower", "the Sluice", "the Cave", "the Grotto", "the Wreck"]
#: The drawings of rooms: every room, and three of them again with a shut gate.
DRAWINGS = [*ROOMS, "the Rocks with a shut door", "the Sluice with a shut gate", "the Grotto with a shut lair"]
#: The pictures of the second sprite in the game.
PICTURES = [*ITEMS, "the eel", "the eel, second picture", "the crab"]
#: The pictures of the second sprite in the last chapter.
DIGITS = [*(f"the digit {number}" for number in range(10)), "the star"]
#: What the entries of the tables belong to.
SUBJECTS = {
    **dict.fromkeys(("g_colors", "g_start_rooms", "g_start_xs", "g_start_ys"), ITEMS),
    **dict.fromkeys(("g_gate_rooms", "g_openers", "g_touch_rows", "g_shut_firsts"), GATES),
    **dict.fromkeys(("g_types", "g_pitches", "g_slides", "g_lengths"), SOUNDS),
    **dict.fromkeys(("g_star_rooms", "g_star_xs", "g_star_ys"), [f"star {number}" for number in range(1, 10)]),
    **dict.fromkeys(("g_notes", "g_beats"), [f"note {number}" for number in range(1, 16)]),
}
#: The four ways of the joystick in the order of the maze game.
WAYS = ["up", "right", "down", "left"]
#: The four ways in the order of the bits of the joystick.
STICK = ["up", "down", "left", "right"]
#: Which columns of a lane still have an enemy.
COLUMNS = ["no column", "column 0", "column 1", "columns 0 and 1", "column 2", "columns 0 and 2", "columns 1 and 2",
           "all columns"]
#: What the entries belong to in the games before Lampkeeper, by the name of the table and its size.
GAMES = {
    **dict.fromkeys((("g_step_xs", 4), ("g_step_ys", 4), ("g_stick_bits", 4)), WAYS),
    **dict.fromkeys((("g_bits", 4), ("g_sounds", 4), ("g_names", 4)), STICK),
    **dict.fromkeys((("g_kind_arts", 3), ("g_kind_colors", 3)), ["an empty lane", "a star", "a rock"]),
    **dict.fromkeys((("g_firsts", 2), ("g_seconds", 2), ("g_songs", 2)), ["the title", "the end of a game"]),
    **dict.fromkeys((("g_lane_shifts", 8), ("g_lane_sizes", 8), ("g_ends", 8)), COLUMNS),
}
#: One word for each entry of the other tables of these games.
UNITS = {
    ("g_speeds", 7): "lane", ("g_steps", 7): "lane", ("g_steps", 4): "step", ("g_star_sets", 8): "set",
    ("g_rock_sizes", 11): "level", ("g_firsts", 6): "maze", ("g_colors", 6): "maze", ("g_colors", 2): "guard",
    ("g_start_xs", 2): "guard", ("g_hurries", 10): "level", ("g_cell_bits", 10): "cell", ("g_points", 7): "lane",
    ("g_rows_below", 7): "lane", ("g_lane_colors", 7): "lane", ("g_lane_arts", 7): "lane",
    ("g_column_xs", 3): "column", ("g_column_bits", 8): "column", ("g_coins", 5): "level",
}
#: Tables in which each entry is one row of a picture made of walls.
LINES = ("g_pf0", "g_pf1", "g_pf2", "g_maze_pf0", "g_maze_pf1", "g_maze_pf2")
#: Rows in one maze.
MAZE = 11
#: The pictures of each game, by the number of the entries.
ARTS = {
    8: ["the sprite"],
    64: ["the runner", "the runner, second picture", "the caught runner", "the caught runner, second picture",
         "the guard", "the guard, second picture", "the guard in fear", "the guard in fear, second picture"],
    72: ["nothing", "the catcher", "the catcher, second picture", "the catcher that is hit",
         "the catcher that is hit, second picture", "the star", "the star, second picture", "the rock",
         "the rock, second picture"],
    104: ["nothing", "nothing", "the saucer", "the saucer, second picture", "the moth", "the moth, second picture",
          "the beetle", "the beetle, second picture", "the squid", "the squid, second picture", "the ship",
          "the broken ship", "the broken ship, second picture"],
}
#: Tables with 12 bands for each drawing of a room.
WALLS = ("g_room_pf0", "g_room_pf1", "g_room_pf2")
#: Bands in one room.
BANDS = 12
#: Rows in one picture.
ROWS = 8


class Part(NamedTuple):
    """The entries that stand in one line of a table."""

    #: Name of the table.
    table: str
    #: Number of the first entry in this line.
    first: int
    #: The entries as they stand there.
    values: list[str]
    #: Number of all entries of the table.
    total: int


def sound_names(known: dict[str, str]) -> list[str]:
    """Collect the names of the sounds of a game.

    Args:
        known: What the comments say about each name.

    Returns:
        A name for each sound, in the order of their numbers.
    """
    found = [re.match(r"is `(\d+)`: (.*)", text) for name, text in known.items() if name.startswith("SOUND_")]
    ordered = sorted((int(it[1]), it[2]) for it in found if it)
    return [name[0].lower() + name[1:] for _, name in ordered]


def game_subjects(part: Part, known: dict[str, str]) -> tuple[list[str], int, str]:
    """Find what the entries belong to in one of the games before Lampkeeper.

    Args:
        part: The entries.
        known: What the comments say about each name.

    Returns:
        A name for each group, how many entries a group has, and a word for one of them.
    """
    if part.table in LINES:
        return [f"maze {number}" for number in range(6)] if part.total > MAZE else ["the picture"], MAZE, "row"
    if part.table == "g_art":
        return ARTS[part.total], ROWS, "row"
    if part.table in ("g_types", "g_pitches", "g_slides", "g_lengths"):
        return sound_names(known), 1, ""
    return entry_names(part), 1, ""


def entry_names(part: Part) -> list[str]:
    """Name each entry of a table of one of the games before Lampkeeper.

    Args:
        part: The entries.

    Returns:
        The names, or nothing if nobody knows them.
    """
    key = (part.table, part.total)
    if key in GAMES or part.table in ("g_notes", "g_beats"):
        return GAMES.get(key) or [f"note {number}" for number in range(1, part.total + 1)]
    return [f"{UNITS[key]} {number}" for number in range(part.total)] if key in UNITS else []


def subjects(part: Part, known: dict[str, str]) -> tuple[list[str], int, str]:
    """Find what the entries belong to.

    Args:
        part: The entries.
        known: What the comments say about each name.

    Returns:
        A name for each group, how many entries a group has, and a word for one of them.
    """
    if "g_room" not in known:
        return game_subjects(part, known)
    if part.table in WALLS:
        return (DRAWINGS if part.total > BANDS else ["the room"]), BANDS, "band"
    if part.table in ("g_item_art", "g_keeper_art", "g_art"):
        names = DIGITS if part.total == len(DIGITS) * ROWS else PICTURES
        return (names if part.table == "g_item_art" else ["the keeper"]), ROWS, "row"
    return SUBJECTS.get(part.table, ROOMS if part.table.startswith("g_room_") else []), 1, ""


def say_value(value: str, known: dict[str, str]) -> str:
    """Say one entry.

    Args:
        value: The entry.
        known: What the comments say about each name.

    Returns:
        The entry, with its number if it is a name.
    """
    found = re.match(r"is `(\w+)`", known.get(value, ""))
    return f"`{value}` ({found[1]})" if found else f"`{value}`"


def say_group(name: str, rows: list[int], unit: str) -> str:
    """Say which rows of a picture or a room stand in a line.

    Args:
        name: What it is.
        rows: Numbers of the rows.
        unit: A word for one of them.

    Returns:
        The words.
    """
    if len(rows) == 1:
        return f"{unit} {rows[0]} of {name}"
    return f"{unit}s {rows[0]} {'and' if len(rows) == 2 else 'to'} {rows[-1]} of {name}"


def dots(value: str) -> str:
    """Draw one row of a picture.

    Args:
        value: The byte.

    Returns:
        Eight signs, ``#`` for each 1.
    """
    return f"{int(value, 16):08b}".replace("0", ".").replace("1", "#")


def say(part: Part, known: dict[str, str]) -> str:
    """Say what stands in one line of a table.

    Args:
        part: The entries of this line.
        known: What the comments say about each name.

    Returns:
        A sentence.
    """
    names, size, unit = subjects(part, known)
    places = range(part.first, part.first + len(part.values))
    if size > 1:
        return say_rows(part, names, size, unit)
    names = names or [f"entry {place}" for place in range(part.total)]
    pairs = (f"{names[place]}: {say_value(value, known)}" for place, value in zip(places, part.values))
    begin = "This is the number for" if len(part.values) == 1 else "The numbers in this line are for"
    return f"{begin} {', '.join(pairs)}." if part.total > 1 else ""


def say_rows(part: Part, names: list[str], size: int, unit: str) -> str:
    """Say what stands in one line of a table with pictures or walls.

    Args:
        part: The entries of this line.
        names: A name for each picture or room.
        size: Rows of one of them.
        unit: A word for one row.

    Returns:
        A sentence, and the picture if there is only one.
    """
    places = range(part.first, part.first + len(part.values))
    groups = itertools.groupby(places, lambda place: place // size)
    words = [say_group(names[number], [place % size for place in rows], unit) for number, rows in groups]
    drawn = f" As a picture: {', '.join(f'`{dots(value)}`' for value in part.values)}." if len(names) == 1 else ""
    return f"This line has {' and '.join(words)}.{drawn if unit == 'row' else ''}"


def parts(table: str, lines: list[str]) -> list[Part]:
    """Cut a table into its lines.

    Args:
        table: Its name.
        lines: The lines from its name to its end.

    Returns:
        The entries of each line.
    """
    lines = [re.sub(r"/\*.*?\*/", "", line) for line in lines]
    texts = [line.partition(" =")[2] if "[" in line else line for line in lines]
    values = [ENTRY.findall(text) for text in texts]
    starts = itertools.accumulate(map(len, values), initial=0)
    total = sum(map(len, values))
    return [Part(table, first, found, total) for first, found in zip(starts, values)]
