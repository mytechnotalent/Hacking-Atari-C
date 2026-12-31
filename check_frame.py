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
# File:    check_frame.py
# Desc:    Check that an Atari 2600 cartridge draws steady frames.
# Created: 2026
r"""Check that an Atari 2600 cartridge draws steady frames of 262 lines.

The cartridge runs on a simulated 6507 that counts cycles. Only the parts of
the console that decide the length of a frame are simulated: WSYNC, VSYNC and
the timer. The picture itself is not checked, Stella is better for that. Every
direction of the joystick and the button are held in turn, because a picture
often jumps only when some input makes the game slower.

    python check_frame.py asm/build/lampkeeper.bin

See Also:
--------
* ``book/tools/test_code.py`` -- tests every program of the book with this file.
"""

from __future__ import annotations

import sys
from pathlib import Path

from py65.devices.mpu6502 import MPU

# ---------------------------------------------------------------------------
# The console in numbers
# ---------------------------------------------------------------------------

#: Bytes of a cartridge.
ROM_SIZE = 4096
#: Cycles of the 6507 in one line.
LINE_CYCLES = 76
#: Lines in one frame.
FRAME_LINES = 262
#: Fewest lines with vertical sync.
SYNC_LINES = 3
#: Frames for each input.
FRAMES = 120
#: Frames at the start, before the picture is steady.
SETTLE = 3
#: Bytes that the stack may use.
STACK_SIZE = 16
#: Cycles after which a frame counts as lost.
PATIENCE = 4 * LINE_CYCLES * FRAME_LINES
#: Cycles in one tick of each kind of timer.
TICKS = (1, 8, 64, 1024)
#: Bits of the joystick port. A bit is 0 while it is pressed.
DIRECTIONS = {"up": 0x10, "down": 0x20, "left": 0x40, "right": 0x80}
#: Everything that is held in turn.
INPUTS = (
    "nothing",
    "up",
    "down",
    "left",
    "right",
    "up and left",
    "up and right",
    "down and left",
    "down and right",
    "button",
    "up and left and button",
    "down and right and button",
    "reset",
    "reset and up and left and button",
)


# ---------------------------------------------------------------------------
# The console
# ---------------------------------------------------------------------------


class Timer:
    """The timer of the RIOT chip."""

    def __init__(self) -> None:
        """Start with the longest time."""
        self.start, self.value, self.tick = 0, 255, 1024

    def set(self, now: int, value: int, tick: int) -> None:
        """Start the timer.

        Args:
            now: Cycle of the store.
            value: Number of ticks.
            tick: Cycles in one tick.
        """
        self.start, self.value, self.tick = now, value, tick

    def read(self, now: int) -> tuple[int, bool]:
        """Work out the time that is left.

        Args:
            now: Cycle of the load.

        Returns:
            The number in ``INTIM``, and whether the time is over.
        """
        passed = now - self.start
        left = self.value - 1 - passed // self.tick
        if left >= 0:
            return left, False
        return (0xFF - passed + self.value * self.tick) & 0xFF, True


class Console:
    """The memory of the console, as the 6507 sees it."""

    def __init__(self, rom: bytes) -> None:
        """Plug in a cartridge and switch on.

        Args:
            rom: The 4096 bytes of the cartridge.
        """
        self.rom, self.ram, self.timer = rom, bytearray(128), Timer()
        self.joystick, self.button, self.switches = 0xFF, 0x80, 0xFF
        self.waiting = self.sync = False
        self.starts: list[int] = []
        self.syncs: list[int] = []
        self.lowest = 0xFF
        self.cpu = MPU(memory=self)
        self.cpu.pc = rom[0xFFC] | rom[0xFFD] << 8

    def __getitem__(self, address: int) -> int:
        """Read one byte.

        Args:
            address: Address, of which only 13 bits reach the console.

        Returns:
            The byte.
        """
        address &= 0x1FFF
        if address & 0x1000:
            return self.rom[address & 0x0FFF]
        if not address & 0x80:
            return self.button if address & 0x0F == 0x0C else 0
        return self.read_riot(address) if address & 0x200 else self.ram[address & 0x7F]

    def read_riot(self, address: int) -> int:
        """Read the joystick, the switches or the timer.

        Args:
            address: Address in the RIOT chip.

        Returns:
            The byte.
        """
        if not address & 0x04:
            return {0: self.joystick, 2: self.switches}.get(address & 0x03, 0)
        left, over = self.timer.read(self.cpu.processorCycles)
        return 0x80 * over if address & 0x01 else left

    def __setitem__(self, address: int, value: int) -> None:
        """Write one byte.

        Args:
            address: Address, of which only 13 bits reach the console.
            value: The byte.
        """
        address &= 0x1FFF
        if not address & 0x1080:
            self.write_tia(address & 0x3F, value)
        elif not address & 0x1200:
            self.ram[address & 0x7F] = value
        elif address & 0x1014 == 0x14:
            self.timer.set(self.cpu.processorCycles + 4, value or 256, TICKS[address & 0x03])

    def write_tia(self, register: int, value: int) -> None:
        """Watch for sync and for waiting.

        Args:
            register: Number of the TIA register.
            value: The byte.
        """
        self.waiting |= register == 0x02
        if register == 0x00 and self.sync != bool(value & 0x02):
            self.sync = not self.sync
            (self.starts if self.sync else self.syncs).append(self.cpu.processorCycles)

    def step(self) -> None:
        """Run one instruction, and wait for the next line if it asked for that."""
        self.cpu.step()
        if self.waiting:
            self.cpu.processorCycles += -self.cpu.processorCycles % LINE_CYCLES
        self.waiting = False
        if len(self.starts) > SETTLE:
            self.lowest = min(self.lowest, self.cpu.sp)

    def run(self, frames: int) -> list[float]:
        """Run for some frames.

        Args:
            frames: Number of frames.

        Returns:
            The length of each frame in lines.

        Raises:
            RuntimeError: If no new frame begins.
        """
        first, limit = max(len(self.starts) - 1, 0), self.cpu.processorCycles + PATIENCE * frames
        while len(self.starts) <= first + frames:
            self.step()
            if self.cpu.processorCycles > limit:
                raise RuntimeError("The ROM stopped sending VSYNC.")
        return [(b - a) / LINE_CYCLES for a, b in zip(self.starts[first:], self.starts[first + 1 :])]

    def hold(self, keys: str) -> None:
        """Hold some switches and let go of all others.

        Args:
            keys: Names from :data:`INPUTS`.
        """
        names = keys.split(" and ")
        self.joystick = 0xFF - sum(bit for name, bit in DIRECTIONS.items() if name in names)
        self.button = 0x00 if "button" in names else 0x80
        self.switches = 0xFE if "reset" in names else 0xFF


# ---------------------------------------------------------------------------
# The checks
# ---------------------------------------------------------------------------


def check_input(console: Console, keys: str) -> list[str]:
    """Check the frames while some switches are held.

    Args:
        console: The console.
        keys: Names from :data:`INPUTS`.

    Returns:
        A message if frames are wrong.
    """
    console.hold(keys)
    lengths = console.run(FRAMES)
    wrong = [n for n in lengths if round(n, 2) != FRAME_LINES]
    if not wrong:
        return []
    return [f"holding {keys}, {len(wrong)} of {len(lengths)} frames are wrong, such as {wrong[0]:.2f} lines."]


def check_sync(console: Console) -> list[str]:
    """Check the length of every vertical sync.

    Args:
        console: The console after its run.

    Returns:
        A message if one is too short.
    """
    pairs = list(zip(console.starts, console.syncs))[SETTLE:]
    shortest = min(end - start for start, end in pairs) / LINE_CYCLES
    return [f"VSYNC lasts only {shortest:.2f} lines."] if shortest < SYNC_LINES else []


def check_console(console: Console) -> list[str]:
    """Check every input, one after the other.

    Args:
        console: The console, just switched on.

    Returns:
        All messages.
    """
    try:
        console.run(SETTLE)
        return [fault for keys in INPUTS for fault in check_input(console, keys)] + check_sync(console)
    except RuntimeError as error:
        return [str(error)]


def check_rom(rom: bytes) -> tuple[list[str], int]:
    """Check a cartridge.

    Args:
        rom: Contents of the file.

    Returns:
        All messages, and the bytes of the stack that were used.
    """
    if len(rom) != ROM_SIZE:
        return [f"ROM is {len(rom)} bytes, not {ROM_SIZE}."], 0
    console = Console(rom)
    return check_console(console), 0xFF - console.lowest


def has_picture(rom: bytes) -> bool:
    """Check if a cartridge makes frames at all.

    Args:
        rom: Contents of the file.

    Returns:
        Whether it sends a vertical sync soon after it was switched on.
    """
    console = Console(rom)
    while not console.starts and console.cpu.processorCycles < 2 * PATIENCE:
        console.step()
    return bool(console.starts)


def main(argv: list[str] | None = None) -> int:
    """Check the cartridge that is named on the command line.

    Args:
        argv: Arguments, defaulting to :data:`sys.argv` ``[1:]``.

    Returns:
        ``0`` if every frame is right, else ``1``.
    """
    names = sys.argv[1:] if argv is None else argv
    rom = Path(names[0]).read_bytes()
    if len(rom) == ROM_SIZE and not has_picture(rom):
        print("Frame check: this program makes no picture, so there is nothing to count.")
        return 0
    return report(*check_rom(rom))


def report(faults: list[str], stack: int) -> int:
    """Print the result of a check.

    Args:
        faults: One line for each fault.
        stack: Bytes of the stack that were used.

    Returns:
        ``0`` if every frame is right, else ``1``.
    """
    if stack > STACK_SIZE:
        faults.append(f"The stack needs {stack} bytes and has {STACK_SIZE}.")
    for fault in faults or [f"{FRAMES * len(INPUTS)} frames of {FRAME_LINES} lines"]:
        print(f"Frame check: {fault}")
    print(f"Stack: {stack} of {STACK_SIZE} bytes used")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
