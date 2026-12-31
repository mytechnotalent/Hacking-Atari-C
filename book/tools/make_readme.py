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
# File:    make_readme.py
# Desc:    Write the README with the syllabus of all weeks.
# Created: 2026
"""Write the README with the syllabus of all weeks.

The text around the syllabus is in ``book/tools/week/readme.md``.
"""

from __future__ import annotations

from pathlib import Path

import pages
import project
from make_weeks import BOOK, HOME
from pages import Chapter

#: Text with a place for the syllabus.
FRAME = Path(__file__).parent / "week" / "readme.md"


def notebooks(chapter: Chapter) -> list[str]:
    """Write the links to the slides and the notebooks of a week.

    Args:
        chapter: The chapter.

    Returns:
        Three small headlines.
    """
    number = chapter.number
    week = f"{HOME}/blob/main/WEEK{number:02}/WEEK{number:02}"
    second = f"### Week {number}a Notebook [HERE]({week}a.md)"
    slides = f"### Week {number} Slides [HERE]({week}-SLIDES.pdf)"
    return [slides, f"### Week {number} Notebook [HERE]({week}.md)", second]


def week(chapter: Chapter) -> str:
    """Write the syllabus of one week.

    Args:
        chapter: The chapter.

    Returns:
        The text.
    """
    fields, code = chapter.fields, f"{HOME}/tree/main/WEEK{chapter.number:02}/{chapter.folder.name}"
    title = [f"### Chapter {chapter.number}: {fields['title']}", f"This chapter covers {fields['covers']}."]
    book = f"-> Click [HERE]({BOOK}) to read the FREE pdf book."
    parts = [f"## Week {chapter.number}", fields["week"], *notebooks(chapter), *title, book]
    return "\n\n".join([*parts, f"-> Click [HERE]({code}) for the source code."])


def part(one: project.Part) -> str:
    """Write the syllabus of one part.

    Args:
        one: The part.

    Returns:
        Its headline and all its weeks.
    """
    weeks = [it for it in pages.chapters() if project.part_of(it.number) == one]
    head = f"# Part {one.number}: {one.title}"
    return "\n\n".join([head, f"Weeks {weeks[0].number} to {weeks[-1].number}.", *map(week, weeks)])


def main() -> None:
    """Write the README."""
    text = FRAME.read_text(encoding="utf-8").replace("@HOME@", HOME).replace("@BOOK@", BOOK)
    text = text.replace("@SYLLABUS@", "\n\n<br>\n\n".join(map(part, project.PARTS)))
    (project.ROOT / "README.md").write_text(text, encoding="utf-8", newline="\n")
    print(f"README: {len(pages.chapters())} weeks")


if __name__ == "__main__":
    main()
