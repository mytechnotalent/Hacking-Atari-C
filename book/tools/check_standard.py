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
# File:    check_standard.py
# Desc:    Check every source file against the strict Kevin Thomas standard.
# Created: 2026
r"""Check every source file against the strict Kevin Thomas standard.

Python files need the MIT header, docstrings with their sections, full type
annotations, a comment above every global and functions of at most eight lines.
Scripts and Makefiles need the header with FILE, DESCRIPTION and BRIEF, and a
comment above every section. C files need the MIT header, a documented header on
every function and a comment on every global. Assembler files need a header
block, a documented header on every function and a comment on every line.

    python book/tools/check_standard.py

See Also:
--------
* ``format_asm.py`` -- repairs the columns of the assembler files.
"""

from __future__ import annotations

import ast
import re
import sys
from collections.abc import Iterator
from pathlib import Path

from format_asm import COMMENT_WIDTH, format_text, split_comment

# ---------------------------------------------------------------------------
# Rules
# ---------------------------------------------------------------------------

#: Folder of the project.
ROOT = Path(__file__).resolve().parent.parent.parent
#: Most lines that the body of a Python function may have.
MAX_BODY = 8
#: Longest line of a Python file.
MAX_WIDTH = 120
#: Longest line of a script.
MAX_SCRIPT_WIDTH = 132
#: Lines that the header of a Python file must have.
MIT_FIELDS = (
    "#!/usr/bin/env python3\n# MIT License\n",
    "# Copyright (c) 2026 Kevin Thomas\n",
    "# Author:  Kevin Thomas\n",
    "# Email:   kevin@mytechnotalent.com\n",
    "# GitHub:  https://github.com/mytechnotalent\n",
    "# Desc:    ",
    "# Created: 2026\n",
)
#: Fields of the header of a script, in their order.
SCRIPT_FIELDS = (
    "# ====",
    "# FILE: ",
    "# DESCRIPTION:",
    "# BRIEF:",
    "# AUTHOR: Kevin Thomas",
    "# CREATION DATE:",
    "# UPDATE DATE:",
)
#: Fields of the header block of an assembler file.
ASM_FIELDS = ("; FILE: ", "; DESCRIPTION:", "; AUTHOR: Kevin Thomas", "; CREATION DATE:", "; UPDATE DATE:")
#: Fields of the header of an assembler function.
DOC_FIELDS = ("@brief", "@param", "@retval")
#: Words that begin a line of data.
ASM_DATA = (".byte", ".res")
#: Matches a label of an assembler file.
ASM_LABEL = re.compile(r"^(\w+):$")
#: Matches a step of a function, such as ``KernelDraw_Row:``.
ASM_STEP = re.compile(r"^[A-Z][A-Za-z]*_\w+:")
#: A function of a script with the line above it.
SCRIPT_FUNCTION = re.compile(
    r"^(?P<note>.*)\n(?P<name>function [\w-]+|\w+\(\)).* \{\n(?P<body>(?:(?!\}).*\n)*)\}",
    re.M,
)
#: Folders that hold no source files of our own.
SKIPPED = {"tools", "build", "answers", "__pycache__", ".git"}
#: Function node types of Python.
FUNCTIONS = (ast.FunctionDef, ast.AsyncFunctionDef)
#: Node types of Python that make a global.
GLOBALS = (ast.Assign, ast.AnnAssign)
#: First line of something in a C file that needs a comment.
NEEDS_DOC = re.compile(r"^(?:static|const|extern|unsigned|signed|char|int|void|#define \w+ )")
#: Prototype whose comment stands in the header file.
FUNCTION = re.compile(r"^(?:[\w]+ )+(\w+)\([^;]*$")


# ---------------------------------------------------------------------------
# Python
# ---------------------------------------------------------------------------


def body_lines(node: ast.FunctionDef) -> int:
    """Count the lines of a function body without its docstring.

    Args:
        node: The function.

    Returns:
        Number of lines from the first statement to the last.
    """
    body = node.body[1:] if ast.get_docstring(node) else node.body
    return body[-1].end_lineno - body[0].lineno + 1 if body else 0


def argument_names(node: ast.FunctionDef) -> list[str]:
    """List the arguments of a function.

    Args:
        node: The function.

    Returns:
        All names without ``self`` and ``cls``.
    """
    every = [*node.args.args, *node.args.kwonlyargs, *filter(None, (node.args.vararg, node.args.kwarg))]
    return [arg.arg for arg in every if arg.arg not in ("self", "cls")]


def missing_sections(node: ast.FunctionDef) -> list[str]:
    """Compare a docstring with its function.

    Args:
        node: The function.

    Returns:
        Everything that the docstring does not explain.
    """
    text = ast.get_docstring(node) or ""
    gives = ast.unparse(node.returns) if node.returns else "None"
    needed = [f"{name}:" for name in argument_names(node)]
    needed += ["Args:"] if needed else []
    needed += [] if gives == "None" else ["Yields:" if gives.startswith("Iterator") else "Returns:"]
    return [field for field in needed if field not in text]


def check_function(node: ast.FunctionDef) -> Iterator[str]:
    """Check one Python function.

    Args:
        node: The function.

    Yields:
        One message for each fault.
    """
    if body_lines(node) > MAX_BODY:
        yield f"{node.lineno}: {node.name} has {body_lines(node)} lines, limit is {MAX_BODY}"
    if not ast.get_docstring(node):
        yield f"{node.lineno}: {node.name} has no docstring"
    yield from (f"{node.lineno}: {node.name} does not explain {field}" for field in missing_sections(node))
    if node.returns is None or any(a.annotation is None for a in node.args.args if a.arg not in ("self", "cls")):
        yield f"{node.lineno}: {node.name} is not fully annotated"


def check_globals(tree: ast.Module, lines: list[str]) -> Iterator[str]:
    """Check that every global and every field has a comment above it.

    Args:
        tree: The parsed file.
        lines: Lines of the file.

    Yields:
        One message for each global without a comment.
    """
    groups = [tree, *(node for node in ast.walk(tree) if isinstance(node, ast.ClassDef))]
    for node in (node for group in groups for node in group.body if isinstance(node, GLOBALS)):
        if not lines[node.lineno - 2].strip().startswith("#:"):
            yield f"{node.lineno}: no comment above the global"


def check_cramming(tree: ast.Module) -> Iterator[str]:
    """Check that nobody hides two statements in one line.

    Args:
        tree: The parsed file.

    Yields:
        One message for each crammed line.
    """
    for node in ast.walk(tree):
        body = getattr(node, "body", None)
        for first, second in zip(body, body[1:]) if isinstance(body, list) else ():
            if first.end_lineno == second.lineno:
                yield f"{second.lineno}: two statements in one line"


def check_python(text: str) -> Iterator[str]:
    """Check one Python file.

    Args:
        text: Contents of the file.

    Yields:
        One message for each fault.
    """
    tree = ast.parse(text)
    yield from (f"1: header has no {field.strip()}" for field in MIT_FIELDS if field not in text)
    yield from () if ast.get_docstring(tree) else ("1: no module docstring",)
    for node in (node for node in ast.walk(tree) if isinstance(node, (*FUNCTIONS, ast.ClassDef))):
        yield from check_function(node) if isinstance(node, FUNCTIONS) else check_class(node)
    yield from check_globals(tree, text.split("\n"))
    yield from check_cramming(tree)
    yield from check_width(text)


def check_class(node: ast.ClassDef) -> Iterator[str]:
    """Check one Python class.

    Args:
        node: The class.

    Yields:
        One message if there is no docstring.
    """
    if not ast.get_docstring(node):
        yield f"{node.lineno}: {node.name} has no docstring"


def check_width(text: str, limit: int = MAX_WIDTH) -> Iterator[str]:
    """Check that no line is too long.

    Args:
        text: Contents of the file.
        limit: Most characters of one line.

    Yields:
        One message for each long line.
    """
    for number, line in enumerate(text.split("\n"), 1):
        if len(line) > limit:
            yield f"{number}: {len(line)} characters, limit is {limit}"


# ---------------------------------------------------------------------------
# Assembler
# ---------------------------------------------------------------------------


def doc_above(lines: list[str], index: int) -> str:
    """Collect the comment block above a line.

    Args:
        lines: Lines of the file.
        index: Index of the function label.

    Returns:
        The comment block, joined with line ends.
    """
    start = index
    while start and lines[start - 1].startswith(";"):
        start -= 1
    return "\n".join(lines[start:index])


def is_function(lines: list[str], index: int) -> bool:
    """Tell a function from a table or a variable.

    Args:
        lines: Lines of the file.
        index: Index of the label.

    Returns:
        True if there is code behind the label, and it is not a step of a function.
    """
    words = [line.split()[0] for line in lines[index + 1 :] if line.startswith("  ")]
    return bool(words) and words[0] not in ASM_DATA and not ASM_STEP.match(lines[index])


def check_functions(lines: list[str]) -> Iterator[str]:
    """Check the header of every function.

    Args:
        lines: Lines of the file.

    Yields:
        One message for each missing field.
    """
    for index, line in enumerate(lines):
        match = ASM_LABEL.match(split_comment(line)[0])
        if match and is_function(lines, index):
            doc = doc_above(lines, index)
            yield from (f"{index + 1}: {match[1]} has no {f}" for f in DOC_FIELDS if f not in doc)


def check_comments(lines: list[str]) -> Iterator[str]:
    """Check that every instruction and field has a comment.

    Args:
        lines: Lines of the file.

    Yields:
        One message for each line without a comment.
    """
    for index, line in enumerate(lines):
        if line.startswith("  ") and not split_comment(line)[1]:
            yield f"{index + 1}: no comment: {line.strip()}"


def check_columns(lines: list[str]) -> Iterator[str]:
    """Check that no code is so long that it moves its comment.

    Args:
        lines: Lines of the file.

    Yields:
        One message for each line that is too long.
    """
    for index, line in enumerate(lines):
        code, comment = split_comment(line)
        if code and comment and len(code) > COMMENT_WIDTH:
            yield f"{index + 1}: code is too long for the column of comments, use two lines"


def check_asm(text: str) -> Iterator[str]:
    """Check one assembler file.

    Args:
        text: Contents of the file.

    Yields:
        One message for each fault.
    """
    lines = text.split("\n")
    yield from (f"1: header has no {field}" for field in ASM_FIELDS if field not in text)
    yield from check_functions(lines)
    yield from check_comments(lines)
    yield from check_columns(lines)
    if format_text(text) != text:
        yield "1: columns are not lined up, run format_asm.py"


# ---------------------------------------------------------------------------
# Scripts and Makefiles
# ---------------------------------------------------------------------------


def check_script(text: str) -> Iterator[str]:
    """Check one script or Makefile.

    Args:
        text: Contents of the file.

    Yields:
        One message for each fault.
    """
    header, *sections = text.removeprefix("#!/bin/bash\n").rstrip().split("\n\n")
    places = [header.find(field) for field in SCRIPT_FIELDS]
    if places[0] != 0 or -1 in places or places != sorted(places):
        yield "1: header does not follow the standard"
    yield from (f"1: no comment above: {part.splitlines()[0]}" for part in sections if not part.startswith("#"))
    yield from check_script_functions(text)
    yield from check_width(text, MAX_SCRIPT_WIDTH)


def check_script_functions(text: str) -> Iterator[str]:
    """Check the functions of a script.

    Args:
        text: Contents of the file.

    Yields:
        One message for each function that is too long or has no comment.
    """
    for found in SCRIPT_FUNCTION.finditer(text):
        name, size = found["name"], found["body"].count("\n")
        if size > MAX_BODY:
            yield f"1: {name} has {size} lines, limit is {MAX_BODY}"
        if not found["note"].startswith("#"):
            yield f"1: no comment above {name}"


# ---------------------------------------------------------------------------
# C
# ---------------------------------------------------------------------------


def documented_names(folder: Path) -> str:
    """Read the header files next to a C file.

    Args:
        folder: Folder of the C file.

    Returns:
        The text of all header files that can belong to it.
    """
    places = (folder, ROOT / "include") if folder.name == "src" else (folder,)
    return "\n".join(path.read_text(encoding="utf-8") for place in places for path in sorted(place.glob("*.h")))


def check_c(text: str, headers: str) -> Iterator[str]:
    """Check one C file or header file.

    Args:
        text: Contents of the file.
        headers: Text of the header files, which explain the public functions.

    Yields:
        One message for each fault.
    """
    if "MIT License" not in text[:60] or "Copyright (c) 2026 Kevin Thomas" not in text[:120]:
        yield "1: needs the MIT header"
    lines = text.split("\n")
    for number, line in enumerate(lines[1:], 2):
        found = FUNCTION.match(line)
        public = found and re.search(rf"\*/\n[^\n]*\b{found[1]}\(", headers)
        if NEEDS_DOC.match(line) and not lines[number - 2].endswith("*/") and not public:
            yield f"{number}: no comment above: {line}"


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------


def check_file(path: Path) -> list[str]:
    """Check one file with the rules of its language.

    Args:
        path: File to check.

    Returns:
        All messages for the file.
    """
    text = path.read_text(encoding="utf-8")
    if path.suffix in (".c", ".h"):
        return list(check_c(text, documented_names(path.parent)))
    checks = {".py": check_python, ".s": check_asm}
    return list(checks.get(path.suffix, check_script)(text))


def own_files() -> list[Path]:
    """Find all files of the project that must follow the standard.

    Returns:
        The files in their order.
    """
    kinds = (".py", ".ps1", ".sh", ".c", ".h", ".s")
    tools = sorted((ROOT / "book" / "tools").glob("*.py"))
    others = [path for path in ROOT.rglob("*") if path.suffix in kinds or path.name == "Makefile"]
    return tools + sorted(path for path in others if not SKIPPED & set(path.relative_to(ROOT).parts[:-1]))


def main() -> int:
    """Check all files of the project.

    Returns:
        ``0`` if everything follows the standard, else ``1``.
    """
    files = own_files()
    faults = [f"{path.relative_to(ROOT)}:{fault}" for path in files for fault in check_file(path)]
    print("\n".join(faults) or f"Standard: {len(files)} files, no faults")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
