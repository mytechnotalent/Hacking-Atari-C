# Setup (New Windows Machine)

This guide sets up everything needed for the book **Hacking Atari C**
and its four games. The biggest one, *Lampkeeper*, is an original
adventure for the Atari 2600, written in C.

## What you need

- **Windows 10/11** (64-bit)
- **PowerShell 7** - runs the scripts
- **Vim** - editor
- **clang-format** - formats the C code
- **Python 3.11+** and **py65** - check the frame timing
- **cc65** - C compiler for the 6502 CPU
- **Stella** - Atari 2600 emulator with a debugger

`setup.ps1` puts cc65 and Stella in the `tools` folder. The rest are
normal Windows installs.

---

## 1) Install the Windows programs

Open **Windows PowerShell** from the Start menu and run:

```powershell
winget install -e --id Microsoft.PowerShell
winget install -e --id vim.vim
winget install -e --id LLVM.LLVM
winget install -e --id Python.Python.3.14
```

Close the window, then open **PowerShell 7** from the Start menu. Use
PowerShell 7 for everything below.

If you already have clang-format from MSYS2, skip LLVM.

### Verify

```powershell
vim --version | Select-Object -First 1
clang-format --version
python --version
```

If a command is not found, see "Common Problems".

---

## 2) Install py65

```powershell
python -m pip install --user py65
```

### Verify

```powershell
python -c "import py65; print('py65 is ready')"
```

---

## 3) Allow local scripts

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

---

## 4) Install cc65 and Stella

Go to the project folder and run the installer:

```powershell
cd C:\Hacking-Atari-C
.\setup.ps1
```

It downloads about 50 MB and ends with `Tools are ready`. It does not
change the PATH. If your folder is somewhere else, change the first line.

### Installing by hand

If the script cannot download them:

1. Download `cc65-snapshot-win64.zip` from
   https://sourceforge.net/projects/cc65/files/
2. Extract it into `tools\cc65`
3. Download `Stella-7.0c-windows.zip` from
   https://github.com/stella-emu/stella/releases/tag/7.0
4. Extract it, then copy what is inside its `Stella-7.0c` folder into
   `tools\stella`

You should have:

```text
tools\cc65\bin\cl65.exe
tools\stella\Stella.exe
```

---

## 5) Build and run Lampkeeper

```powershell
.\build.ps1 -Run
```

Expected output, before Stella opens:

```text
Packed 8 rooms
ROM: 3618 of 4096 bytes
RAM: 93 of 112 bytes, plus 16 for the stack
Frame check: 1680 frames of 262 lines
Stack: 12 of 16 bytes used
```

Expected result in Stella:

- A gray room of rocks in a dark blue sea
- The keeper, in yellow, who walks with the arrow keys and stops at
  the rocks
- Openings at the edges that lead to seven more rooms
- Space picks up an item the keeper touches, or drops it
- The carried item, also shown in black in the floor at the lower left
- Sounds, if your speakers are on
- `262 / 60.0Hz => NTSC` at the top left

If you see that, everything works. The numbers change as the game
grows, but every frame must have 262 lines.

### Map

```text
              Tower
                |
Boathouse --- Rocks --- Pier
                         |
                       Sluice
                         |
                        Cave --- Grotto
                                   |
                                 Wreck
```

### How to win

1. Take the crank from the Boathouse to the gate in the Sluice. Dodge
   the crab on the Pier.
2. Take the foghorn from the Cave to the Grotto. While the eel is
   alive, Space blows the horn at it. Three hits kill the eel. Rocks
   stop its spit, but not your blasts.
3. Take the key from the Grotto to the door at the top of Rocks.
4. Take the lens from the Wreck to the lamp in the Tower.

If the eel or the crab gets you, you go back to Rocks, and the eel
heals. You keep what you carry. F2 starts a new game.

---

## 6) The course and the book

Begin with `WEEK01\WEEK01.md`. Each week has its program and three
ways to build it, which all do the same:

```powershell
.\WEEK05\0x0005_math\build.ps1 -Run
```

```bash
./WEEK05/0x0005_math/build.sh run
make -C WEEK05/0x0005_math run
```

The first one is for Windows. The others are for Linux and macOS, with
`cl65`, `stella` and `python3` from your system.

The book is `textbook\Hacking-Atari-C.pdf`. Each program lies in its
week, such as `WEEK05\0x0005_math`. This builds one by its number and
runs it:

```powershell
.\book\build_chapter.ps1 5 -Run
```

This one stops it in the debugger of Stella:

```powershell
.\book\build_chapter.ps1 5 -Step
```

This builds and checks every program and every solution of the book,
and takes a few minutes:

```powershell
python .\book\tools\test_code.py
```

This checks how all code is written:

```powershell
python .\book\tools\check_standard.py
```

After a change of a text in `book\chapters`, this makes the book, the
notebooks and the slides again. It needs Typst:

```powershell
winget install -e --id Typst.Typst
.\book\build.ps1
```

---

## 7) Edit with Vim

Start Vim from the project folder with this project's settings:

```powershell
vim -u .vimrc src\main.c
```

- `:w` formats C files with `.clang-format`
- `:make` builds the ROM
- `:cn` and `:cp` jump between the errors

To change a room, edit `rooms.txt` and build. The top of that file
explains how to draw one. Do not edit `room_data.c` or `room_data.h`,
because the build overwrites them.

---

## Stella keys

| Key | Action |
| --- | --- |
| Arrow keys | Joystick |
| Space or Left Ctrl | Joystick button |
| F1 | Game Select switch |
| F2 | Game Reset switch |
| Backquote | Open or close the debugger |
| Tab | Options |

---

## Common Problems

### `vim` or `clang-format` is not recognized

Their installers may not add them to the PATH. Add their folders, then
open a new PowerShell window:

```powershell
$Add = "$env:LOCALAPPDATA\Programs\Vim", "$env:ProgramFiles\LLVM\bin"
$Old = [Environment]::GetEnvironmentVariable("Path", "User")
$New = (@($Old) + $Add) -join ";"
[Environment]::SetEnvironmentVariable("Path", $New, "User")
```

If Vim was installed for all users, its folder is under
`C:\Program Files\Vim` instead.

### `python` opens the Microsoft Store

Turn off both Python entries in Settings, Apps, Advanced app settings,
App execution aliases.

### `running scripts is disabled`

Do step 3, or run a script once with:

```powershell
pwsh -ExecutionPolicy Bypass -File .\build.ps1
```

### `No module named 'py65'`

Do step 2 with the same Python that `build.ps1` uses. To pick another:
`.\build.ps1 -Python "C:\path\to\python.exe"`

### `Format differs from .clang-format`

Open the file in Vim with this project's `.vimrc` and save it.

### The frame check fails

The picture would roll on a real TV. The message says which input
causes it. See "Rolling" in [RESEARCH.md](RESEARCH.md).
