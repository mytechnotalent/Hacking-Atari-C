![image](@HOME@/blob/main/Hacking-Atari-C.png?raw=true)

<br>

---
**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:
1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

---

<br>

## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering)

<br>

# Hacking Atari C
A FREE comprehensive step-by-step course that teaches you to write your own games for the Atari 2600 in the language C. It is made for people who have never programmed. A 7th grader can follow it.

**68 weeks, one small idea each week, and four complete games.** You begin with a single number. In the first 27 weeks you learn the language C and how to draw on a TV. Then you build one game after the other, week by week, until it is really finished: with a title, music, sounds, a score, lives and levels.

| Weeks | Game | What it is |
| --- | --- | --- |
| 28 to 34 | **Star Catch** | Hop through seven lanes in the sky, catch the stars, and do not touch a rock |
| 35 to 43 | **Vault Chase** | A maze game: six mazes, coins, two guards, and magic coins that turn the hunt around |
| 44 to 53 | **Sky Swarm** | A space shooter: 18 enemies that march faster and faster, bombs, a saucer, and waves |
| 54 to 67 | **Lampkeeper** | An adventure: eight rooms, gates, a crab, an eel, and a lamp that must burn again |

![The four games](@HOME@/blob/main/book/art/games.png?raw=true)

Each game fits into 4,096 bytes. In week 68 you begin your own. Every line of C is explained in words, and you watch in the debugger of Stella what the compiler makes of it, with the registers and the whole RAM. Each week you also **hack** a finished cartridge: you change a few bytes and see what happens.

**Do you want to play first?** The four finished cartridges are in the folder [games](@HOME@/tree/main/games), and [PLAYTHROUGH.md](@HOME@/blob/main/PLAYTHROUGH.md) tells you how to play them.

Do you want to write Lampkeeper in assembly? That is the course [Hacking Atari](https://github.com/mytechnotalent/Hacking-Atari).

<br>

# FREE Book

The whole course is one book, with 68 chapters, one for each week:

-> Click [HERE](@BOOK@) to read the FREE pdf book.

<br>

# Required Skills

Students need only the following items:

- **Basic Computer Use:** You can open a program, type a text, save a file, and find a folder.
- **Reading and Simple Math:** You can add, subtract, multiply and divide. Everything else is explained when it is needed.
- **Patience:** Type the programs yourself. Mistakes are a part of learning, and the course shows you how to find them.

You do **not** need to know any programming language.

<br>

# Hardware

- A computer with Windows 10 or Windows 11 (64 bit)
- About 1 GB of free space for the tools and this course

You do not need an Atari. The emulator Stella acts like one on your screen.

<br>

# Development Environment Setup

Everything is free. [SETUP.md](@HOME@/blob/main/SETUP.md) explains each step slowly, and so does [Week 1](@HOME@/blob/main/WEEK01/WEEK01.md).

1. Open **Windows PowerShell** from the Start menu, and install PowerShell 7, the editor Vim, clang-format and Python:

```powershell
winget install -e --id Microsoft.PowerShell
winget install -e --id vim.vim
winget install -e --id LLVM.LLVM
winget install -e --id Python.Python.3.14
```

2. Get the course. Press *Code* and *Download ZIP* on this page, unpack it, and give the folder the name `C:\Hacking-Atari-C`. With [Git](https://git-scm.com/download/win) one line does the same:

```powershell
git clone @HOME@.git C:\Hacking-Atari-C
```

3. Open **PowerShell 7** and type these lines. The last one downloads the C compiler cc65 and the emulator Stella:

```powershell
cd C:\Hacking-Atari-C
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
python -m pip install --user py65
.\setup.ps1
```

## Example: Build, Run and Step Through a Program

This line builds the first finished game, the program of week 34, and shows it in Stella:

```powershell
PS> .\book\build_chapter.ps1 34 -Run
```

And this one stops it in the debugger, before the first instruction runs. The notebooks tell you what to type there:

```powershell
PS> .\book\build_chapter.ps1 34 -Step
```

Do you want to play the big adventure first?

```powershell
PS> .\build.ps1 -Run
```

<br>

# How the Repository Is Organized

| Folder or file | What it holds |
| --- | --- |
| `WEEK01` to `WEEK68` | One folder for each week with its notebooks, its slides and its project |
| `WEEKnn/0x...` | The project of the week: the whole source code, the scripts to build it, and the solutions in `answers` |
| `WEEKnn.md` | The notebook of the week, with every source file as a whole: read this first |
| `WEEKnna.md` | The second notebook: source code, every line in words, the way into Stella, and the steps |
| `WEEKnn-SLIDES.pdf` | The slides of the week, also as pictures in `slides` |
| `games` | The four finished cartridges, ready to play |
| `src`, `include`, `rooms.txt`, `build.ps1` | The complete game Lampkeeper in C |
| `check_frame.py`, `pack_rooms.py` | Checks that a picture has 262 lines, and turns `rooms.txt` into tables |
| `book` | What the FREE book, the notebooks and the slides are made from |
| `textbook` | The FREE book as one PDF |
| `WEEK68/0x0044_your-game` | A small game to begin your own |
| `book/build_chapter.ps1` | Builds a program, checks its picture, and opens it in Stella |
| `book/chapters` | The text of the course. The book, the notebooks and the slides are made from it |
| `book/tools` | Builds and tests every program, and checks the style of the code |
| `PLAYTHROUGH.md` | How to play and win all four games |
| `STORY.md`, `MAP.svg` | The story of Lampkeeper, and its map |

<br>

# Syllabus

@SYLLABUS@

<br>

# License

[MIT License](@HOME@/blob/main/LICENSE) for the course, the book and all programs by Kevin Thomas.

cc65 and Stella are free programs by other people. This repository does not hold them: `setup.ps1` downloads them from their own pages. The fonts of the book are Atkinson Hyperlegible, JetBrains Mono and Share Tech Mono, all with the SIL Open Font License.

Atari is a trademark of its owner. This course is not made or approved by them.
