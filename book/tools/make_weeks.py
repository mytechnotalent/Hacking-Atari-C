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
# File:    make_weeks.py
# Desc:    Write the notebooks, the programs and the scripts of all weeks.
# Created: 2026
"""Write the notebooks, the programs and the scripts of all weeks.

Every chapter of the book is one week of the course. The texts come from
``book/chapters``, so the book and the weeks always say the same.

    python book/tools/make_weeks.py
    python book/tools/make_weeks.py 5 14
"""

from __future__ import annotations

import re
import shutil
import sys
from collections.abc import Iterator
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import make_notes
import marks
import pages
import project
from pages import Chapter

#: Folder of the files that every week gets.
PARTS = Path(__file__).parent / "week"
#: Address of the repository.
HOME = "https://github.com/mytechnotalent/Hacking-Atari-C"
#: Address of the book.
BOOK = f"{HOME}/blob/main/textbook/Hacking-Atari-C.pdf"
#: One row of the glossary of the book.
WORD = re.compile(r"^  \[\*(.+?)\*\], \[(.+)\], \[([\d, ]+)\]\)?,?$", re.M)
#: Files of a program.
KINDS = (".c", ".h", ".s")
#: Sections with a place of their own in the notebook.
OWN = ("The program", "Break it on purpose", "Hack it", "What you learned", "Your turn", "Review", "Answers")
#: Titles of the steps, for sections with another name in the book.
STEPS = {
    "Run it": "Build and Run the Program",
    "How it works": "Understand How It Works",
    "Break it on purpose": "Make a Mistake, and Look What Happens",
    "Hack it": "Change the Finished Cartridge",
}


# ---------------------------------------------------------------------------
# Parts of the notebook
# ---------------------------------------------------------------------------


def head(chapter: Chapter) -> str:
    """Write the beginning of the notebook.

    Args:
        chapter: The chapter.

    Returns:
        The headline, the disclaimer and the goals.
    """
    goals = "\n".join(f"- {marks.inline(goal[0].upper() + goal[1:])}" for goal in chapter.goals)
    part = project.part_of(chapter.number)
    book = f"[FREE book, Part {part.number}: {part.title}]({BOOK})"
    place = f"This week belongs to **Chapter {chapter.number}: {chapter.fields['title']}** of the {book}."
    title = f"# Week {chapter.number}: {chapter.fields['week']}\n\n"
    learn = f"## What You'll Learn This Week\n\nBy the end of this tutorial, you will be able to:\n\n{goals}\n\n{place}"
    return title + (PARTS / "disclaimer.md").read_text(encoding="utf-8").strip() + "\n\n" + learn


def takeaways(chapter: Chapter) -> list[str]:
    """Collect what one has learned in a chapter.

    Args:
        chapter: The chapter.

    Returns:
        The sentences.
    """
    blocks = chapter.section("What you learned").blocks
    return [marks.inline(line) for block in blocks if block.kind == "list" for line in block.lines]


def last_week(chapter: Chapter) -> Iterator[str]:
    """Write the review of the week before.

    Args:
        chapter: The chapter.

    Yields:
        The review, if there is a week before.
    """
    if chapter.number > 1:
        before = pages.chapters()[chapter.number - 2]
        points = "\n".join(f"- {line}" for line in takeaways(before))
        text = f"Last week was about *{before.fields['week']}*. You should be able to explain these sentences"
        yield f"## Review from Week {before.number}\n\n{text} in your own words:\n\n{points}"


def tasks(blocks: list[pages.Block]) -> list[pages.Block]:
    """Give each exercise its number.

    Args:
        blocks: All pieces below the headline.

    Returns:
        The same with numbers in the small headlines.
    """
    numbers = iter(range(1, len(blocks) + 1))
    heads = {id(it): f"Exercise {next(numbers)}: {it.lines[0]}" for it in blocks if it.kind == "head"}
    return [it._replace(lines=[heads[id(it)]]) if it.kind == "head" else it for it in blocks]


class Notebook:
    """The middle of a notebook: numbered parts, and steps that count on from part to part."""

    def __init__(self, chapter: Chapter, folder: Path) -> None:
        """Begin with no parts.

        Args:
            chapter: The chapter.
            folder: Folder of the week.
        """
        self.chapter = chapter
        self.figures = marks.Figures(folder)
        heads = [it.lines[0] for part in chapter.sections for it in part.blocks if it.kind == "head"]
        self.step = sum(head.startswith("Step ") for head in heads)
        self.made: list[str] = []

    def add(self, title: str, text: str) -> None:
        """Add a part.

        Args:
            title: Its title.
            text: Its text.
        """
        self.made.append(f"---\n\n## Part {len(self.made) + 1}: {marks.inline(title)}\n\n{text}")

    def next_step(self, title: str, text: str) -> str:
        """Write a step.

        Args:
            title: Its title.
            text: Its text.

        Returns:
            The step with its number.
        """
        self.step += 1
        return f"### Step {self.step}: {marks.inline(title)}\n\n{text}"

    def section(self, title: str) -> str:
        """Write a section of the chapter as a step.

        Args:
            title: Its title in the book.

        Returns:
            The step.
        """
        return self.next_step(STEPS.get(title, title), self.figures.blocks(self.chapter.section(title).blocks))

    def ideas(self, titles: list[str]) -> None:
        """Add sections of the chapter as parts of their own.

        Args:
            titles: Their titles.
        """
        for title in titles:
            self.add(title, self.figures.blocks(self.chapter.section(title).blocks))

    def tutorial(self, titles: list[str]) -> None:
        """Add the part with the source code.

        Args:
            titles: Titles of the sections between the program and the first mistake.
        """
        code = self.figures.blocks(self.chapter.section("The program").blocks)
        steps = [self.next_step("Review the Source Code", code)]
        for title in titles:
            steps.append(self.section(title) + (f"\n\n{commands(self.chapter)}" if title == "Run it" else ""))
        steps.append(self.next_step("Watch Every Line in the Debugger", debugger(self.chapter)))
        self.add(f"Hands-On Tutorial - {self.chapter.fields['title']}", "\n\n".join(steps))

    def practice(self) -> None:
        """Add the exercises, the questions, the solutions and the summary."""
        note = f"> The answers are at the end of the [FREE book]({BOOK}). Try each one yourself first."
        exercises = tasks(self.chapter.section("Your turn").blocks)
        self.add("Practice Exercises", f"{note}\n\n{self.figures.blocks(exercises)}")
        self.add("Review Questions", f"{note}\n\n{self.figures.blocks(self.chapter.section('Review').blocks)}")
        if answers := solutions(self.chapter):
            self.add("The Solutions, and Every Line Explained", answers)
        goals = marks.inline("\n".join(f"{n}. {it[0].upper()}{it[1:]}" for n, it in enumerate(self.chapter.goals, 1)))
        self.add("Summary and Review", f"### What We Accomplished\n\nNow you can:\n\n{goals}")

    def book_order(self) -> None:
        """Add all parts in their order: the ideas, the environment, the tutorial, the hack, and the practice."""
        titles = [part.title for part in self.chapter.sections]
        code, mistake = titles.index(OWN[0]), titles.index(OWN[1])
        self.ideas(titles[:code])
        self.add("Setting Up Your Environment", environment(self.chapter))
        self.tutorial(titles[code + 1 : mistake])
        self.hacking()
        self.ideas([title for title in titles[mistake + 1 :] if title not in OWN])
        self.practice()

    def hacking(self) -> None:
        """Add the mistake and the hack."""
        self.add("Breaking It on Purpose", self.section(OWN[1]))
        self.add("Hacking the Cartridge", self.section(OWN[2]))


def parts(chapter: Chapter, folder: Path) -> list[str]:
    """Write the opening and all parts.

    Args:
        chapter: The chapter.
        folder: Folder of the week.

    Returns:
        The opening, and each part with its number.
    """
    book = Notebook(chapter, folder)
    opening = book.figures.blocks(chapter.opening)
    book.book_order()
    return [opening, *book.made]


# ---------------------------------------------------------------------------
# Files and links
# ---------------------------------------------------------------------------


def environment(chapter: Chapter) -> str:
    """Write what one needs, and where everything lies.

    Args:
        chapter: The chapter.

    Returns:
        The list and the tree of the folders.
    """
    needs = (PARTS / "environment.md").read_text(encoding="utf-8").strip().replace("@NAME@", chapter.folder.name)
    names = [path.name for path in sorted(chapter.folder.iterdir()) if path.suffix in KINDS]
    names += ["answers/"] if (chapter.folder / "answers").exists() else []
    inner = [f"|   |   +-- {name}" for name in (*names, "Makefile", "build.ps1", "build.sh")]
    week = f"WEEK{chapter.number:02}"
    tree = ["Hacking-Atari-C/", f"+-- {week}/", f"|   +-- {chapter.folder.name}/", *inner, f"|   +-- {week}.md"]
    tree += ["+-- book/", "|   +-- build_chapter.ps1", "+-- tools/", "    +-- cc65/", "    +-- stella/"]
    return f"{needs}\n\n### Project Structure\n\n{marks.fence('text', tree)}"


def commands(chapter: Chapter) -> str:
    """Write how to build the program in its own folder.

    Args:
        chapter: The chapter.

    Returns:
        The commands for all systems.
    """
    folder = f"WEEK{chapter.number:02}/{chapter.folder.name}"
    text = "Or build it inside of its own folder. On Linux and macOS, type `make run` there."
    lines = [f"PS> cd {folder.replace('/', chr(92))}", "PS> .\\build.ps1 -Run"]
    return f"{text}\n\n{marks.fence('powershell', lines)}"


def debugger(chapter: Chapter) -> str:
    """Write the way into the debugger.

    Args:
        chapter: The chapter.

    Returns:
        The command and the link to the second notebook.
    """
    week = f"WEEK{chapter.number:02}a.md"
    text = "This opens the yellow window of Stella, and the program stops before its first instruction:"
    more = f"[{week}]({week}) goes through the program line by line, with the registers and the whole RAM."
    command = marks.fence("powershell", [f"PS> .\\book\\build_chapter.ps1 {chapter.number} -Step"])
    words = "*The debugger of Stella with this program.*"
    picture = f"![The debugger](img/WEEK{chapter.number:02}-DEBUGGER.png)\n\n{words}"
    return f"{text}\n\n{command}\n\n{picture}\n\n{more}"


def solutions(chapter: Chapter) -> str:
    """Show the solutions of the exercises.

    Args:
        chapter: The chapter.

    Returns:
        The solutions and the command for the first one, or nothing.
    """
    found = marks.all_solutions(chapter.folder)
    if not found:
        return ""
    first = min(path.stem for path in (chapter.folder / "answers").glob("*.c"))
    line = f"PS> .\\book\\build_chapter.ps1 {chapter.number} -Answer {first} -Run"
    text = "Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:"
    return f"{text}\n\n{marks.fence('powershell', [line])}\n\n{found}"


def glossary(chapter: Chapter) -> Iterator[str]:
    """Write the new words of the week.

    Args:
        chapter: The chapter.

    Yields:
        The table, if there are new words.
    """
    text = (project.ROOT / "book" / "text" / "end.typ").read_text(encoding="utf-8")
    rows = [[f"**{word}**", meaning.replace("_", "*")] for word, meaning, where in WORD.findall(text)
            if where.split(", ")[0] == str(chapter.number)]
    if rows:
        yield f"---\n\n## Glossary\n\n{marks.table([['Word', 'Meaning'], *rows])}"


def resources(chapter: Chapter) -> str:
    """Write the links at the end.

    Args:
        chapter: The chapter.

    Returns:
        The links.
    """
    week = f"WEEK{chapter.number:02}"
    lines = [f"- [Slides of this week]({week}-SLIDES.pdf)"]
    lines.append(f"- [Every line and the steps in Stella]({week}a.md)")
    lines.append(f"- [FREE book as a PDF]({BOOK})")
    links = (PARTS / "resources.md").read_text(encoding="utf-8").strip()
    return "---\n\n## Additional Resources\n\n" + "\n".join([*lines, links])


def neighbors(chapter: Chapter) -> str:
    """Write the links to the weeks before and after.

    Args:
        chapter: The chapter.

    Returns:
        One line.
    """
    near = [number for number in (chapter.number - 1, chapter.number + 1) if 1 <= number <= len(pages.chapters())]
    links = [f"[Week {number}](../WEEK{number:02}/WEEK{number:02}.md)" for number in near]
    links.insert(int(chapter.number > 1), "[All weeks](../README.md#syllabus)")
    return "---\n\n" + " | ".join(links)


# ---------------------------------------------------------------------------
# One week
# ---------------------------------------------------------------------------


def notebook(chapter: Chapter, folder: Path) -> str:
    """Write the first notebook of a week.

    Args:
        chapter: The chapter.
        folder: Folder of the week.

    Returns:
        The whole text.
    """
    points = "\n".join(f"{number}. {line}" for number, line in enumerate(takeaways(chapter), 1))
    end = [f"---\n\n## Key Takeaways\n\n{points}", *glossary(chapter), resources(chapter), neighbors(chapter)]
    return "\n\n".join([head(chapter), *last_week(chapter), "---", *parts(chapter, folder), *end]) + "\n"


def write_scripts(chapter: Chapter) -> None:
    """Give the program of a week its scripts.

    Args:
        chapter: The chapter.
    """
    for name in ("Makefile", "build.ps1", "build.sh"):
        text = (PARTS / name).read_text(encoding="utf-8").replace("@NAME@", chapter.folder.name)
        (chapter.folder / name).write_text(text, encoding="utf-8", newline="\n")


def write_week(number: int) -> str:
    """Write one week.

    Args:
        number: Its number.

    Returns:
        The name of its folder.
    """
    chapter = pages.chapters()[number - 1]
    folder = project.ROOT / f"WEEK{number:02}"
    folder.mkdir(exist_ok=True)
    write_scripts(chapter)
    (folder / f"{folder.name}.md").write_text(notebook(chapter, folder), encoding="utf-8", newline="\n")
    write_notes(chapter, folder)
    return folder.name


def write_notes(chapter: Chapter, folder: Path) -> None:
    """Write the second notebook of a week.

    Args:
        chapter: The chapter.
        folder: Folder of the week.
    """
    (folder / "img").mkdir(exist_ok=True)
    source = pages.ART / "debugger" / f"{chapter.folder.name}.png"
    shutil.copyfile(source, folder / "img" / f"{folder.name}-DEBUGGER.png")
    make_notes.write(folder, chapter.number, chapter.fields["week"], chapter.folder.name)


def main() -> None:
    """Write the chosen weeks, or all of them."""
    numbers = [int(word) for word in sys.argv[1:]] or range(1, len(pages.chapters()) + 1)
    with ProcessPoolExecutor(8) as pool:
        print("Weeks:", *pool.map(write_week, numbers))


if __name__ == "__main__":
    main()
