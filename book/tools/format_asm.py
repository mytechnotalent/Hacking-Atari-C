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
# File:    format_asm.py
# Desc:    Line up every assembler file the same way.
# Created: 2026
r"""Line up every assembler file the same way.

Mnemonics start in column 3, operands in column 13 and comments in column 65.
The name of data stands on its own line, the data follows below it.
The formatter only moves text. It never changes an instruction or a comment.

    python book/tools/format_asm.py                     # everything
    python book/tools/format_asm.py src/kernel.s

See Also:
--------
* ``check_standard.py`` -- reports what the formatter cannot repair.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

# ---------------------------------------------------------------------------
# Layout constants
# ---------------------------------------------------------------------------

#: Folder of the project.
ROOT = Path(__file__).resolve().parent.parent.parent
#: Places of the assembler files.
PLACES = ("src/*.s", "WEEK*/0x*/*.s", "games/*/*.s")
#: Width of the mnemonic field, the length of ``.endmacro``.
MNEMONIC_WIDTH = 9
#: Characters in front of the semicolon of a comment.
COMMENT_WIDTH = 63
#: Width of a constant name in front of ``=``.
CONSTANT_WIDTH = 29
#: Matches a string literal, or the semicolon that opens a comment.
TOKEN = re.compile(r"\"[^\"]*\"|'[^']*'|`[^`]*`|(;)")
#: Matches a name with data behind it such as ``name: .res 1``.
DATA = re.compile(r"([A-Za-z]\w*:)\s*([^\s;].*)")
#: Matches a constant such as ``NAME = 1``.
CONSTANT = re.compile(r"(\w+)\s+=\s+(.*)")


# ---------------------------------------------------------------------------
# Formatting
# ---------------------------------------------------------------------------


def split_comment(line: str) -> tuple[str, str]:
    """Split a line into its code and its comment.

    Args:
        line: One source line.

    Returns:
        The code and the comment text, without the semicolon.
    """
    for match in TOKEN.finditer(line):
        if match.group(1):
            return line[: match.start()].rstrip(), line[match.end() :].strip()
    return line.rstrip(), ""


def format_instruction(code: str) -> str:
    """Line up an instruction or a data line.

    Args:
        code: Code without its comment.

    Returns:
        The lined up code.
    """
    mnemonic, *rest = code.split(None, 1)
    return f"  {mnemonic:<{MNEMONIC_WIDTH}} {''.join(rest)}".rstrip()


def format_code(code: str) -> str:
    """Line up the code of one line.

    Args:
        code: Code without its comment.

    Returns:
        The lined up code.
    """
    if code.endswith(":"):
        return " ".join(code.split())
    if constant := CONSTANT.match(code):
        return f"{constant[1]:<{CONSTANT_WIDTH}} = {constant[2]}"
    return format_instruction(code)


def format_line(line: str) -> str:
    """Line up one source line with its comment.

    Args:
        line: One source line.

    Returns:
        The finished line.
    """
    if data := DATA.fullmatch(line.strip()):
        return f"{data[1]}\n{format_line(data[2])}"
    line = line.strip()
    if not line or line.startswith(";"):
        return line
    code, comment = split_comment(line)
    code = format_code(code)
    return f"{code:<{COMMENT_WIDTH}} ; {comment}" if comment else code


def format_text(text: str) -> str:
    """Line up a whole file.

    Args:
        text: Contents of the file.

    Returns:
        The finished contents, with one line end at the end.
    """
    return "\n".join(map(format_line, text.split("\n"))).rstrip() + "\n"


def main(argv: list[str] | None = None) -> int:
    """Format the given files, or everything in the project.

    Args:
        argv: File names, defaulting to :data:`sys.argv` ``[1:]``.

    Returns:
        ``0`` always.
    """
    names = sys.argv[1:] if argv is None else argv
    files = [Path(name) for name in names] or [p for place in PLACES for p in sorted(ROOT.glob(place))]
    for path in files:
        text = format_text(path.read_text(encoding="utf-8"))
        path.write_text(text, encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
