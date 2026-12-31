// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("hello", "A small machine, a small language, and your first cartridge", (
  [say what a computer does, in one sentence],
  [name the three chips of the Atari 2600 and their jobs],
  [install all tools],
  [build a cartridge, start it, and change it],
))

#shot("games.png", width: 90%)[You will write all four games, line by line: #emph[Star Catch], #emph[Vault Chase], #emph[Sky Swarm] and #emph[Lampkeeper];.]

== What does a computer do?

A computer follows a list of steps. That is all. It reads one step, does it, and reads the next one. It is not smart. It is only very fast, and it never gets bored.

A list of steps for a computer is called a #word[program];. Somebody has to write it. In this book that is you.

Imagine a robot that knows only three steps: #emph[go forward], #emph[turn left] and #emph[open door];. You can send it anywhere in your home, but you must tell it everything. If you forget #emph[open door], it walks into the door. The robot is not wrong. The list is wrong.

A mistake in a program is called a #word[bug];. Everybody makes them, every day. A good programmer is not a person without bugs. A good programmer is a person who finds them.

== The machine

#keep[The Atari 2600 came out in 1977. Millions of children played on it. It has three important chips:]

#table(columns: (auto, 1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Chip]], [#strong[Job]], [#strong[Compare it with]], [#strong[6507]], [Follows the steps of the program], [The person who does the work], [#strong[TIA]], [Makes the picture and the sound], [The painter and the musician], [#strong[RIOT]], [Has the memory, a timer and the wires to the joystick], [The notepad, the clock and the ears])

The 6507 is the #word[CPU], the chip that runs programs. The memory in the RIOT is called #word[RAM];. A program can write numbers there and change them. It has room for 128 numbers. Not 128 thousand: 128!

The program itself is on the cartridge. This kind of memory is called #word[ROM];. It can only be read. Our cartridges have room for 4,096 numbers, and a whole game must fit in: code, pictures and music.

== Why C?

#keep[The 6507 understands only numbers. Nobody wants to write a game with numbers alone. So people made languages:]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Language]], [#strong[One line looks like this]], [#strong[What it means]], [#strong[Assembly]], [#raw("lda #5")], [One line is one step of the chip], [#strong[C]], [#raw("g_lives = 5;")], [One line says what you want. A tool finds the steps])

C was made in 1972, five years before the Atari. It is still one of the most used languages of the world. The tool that turns C into steps for the chip is called a #word[compiler];. Ours has the name #strong[cc65], and it is free.

== Set up the tools

#keep[You need these tools. All of them are free:]

#table(columns: (1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Tool]], [#strong[What it does]], [#strong[cc65]], [Turns C into a cartridge], [#strong[Stella]], [Acts like an Atari on your screen. Such a program is an #word[emulator]], [#strong[Python] with #strong[py65]], [Checks that your program makes a steady picture], [#strong[PowerShell]], [The window in which you type commands], [#strong[Vim], or any other editor], [You write your programs in it])

=== Step 1: Install the programs

#keep[Open #strong[Windows PowerShell] from the Start menu. Type these lines, one after the other, and press Enter after each:]

#terminal("> winget install -e --id Microsoft.PowerShell\n> winget install -e --id vim.vim\n> winget install -e --id LLVM.LLVM\n> winget install -e --id Python.Python.3.14")

=== Step 2: Get the course

Close the window. Get the course from its page: press #emph[Code] and #emph[Download ZIP], unpack it, and give the folder the name #raw("C:\\Hacking-Atari-C");.

=== Step 3: Get cc65 and Stella

#keep[Now open #strong[PowerShell 7], the new one, and use it from now on:]

#terminal("> cd C:\\Hacking-Atari-C\n> Set-ExecutionPolicy -Scope CurrentUser RemoteSigned\n> python -m pip install --user py65\n> .\\setup.ps1")

The last line downloads cc65 and Stella into the folder #raw("tools");. At the end you read #raw("Tools are ready");. Something went wrong? #raw("SETUP.md") has a list of common problems, and what to do.

== The program

This is a complete C program for the Atari. It paints the whole screen blue. You do not have to understand all of it today. Read it slowly. Below it, you find every line in words.

#whole-code("0x0001_hello")

== Run it

#terminal("> .\\book\\build_chapter.ps1 1 -Run")

#shot("ch01.png", width: 60%)[Your first cartridge.]

What has just happened? The script gave #raw("main.c") to the compiler. The compiler turned the C code into steps for the 6507 and wrote them into the file #raw("WEEK01\\0x0001_hello\\build\\main.bin");. This file has 4,096 bytes. It is the cartridge. Then Stella opened it.

#keep[Now change something. Open the program with your editor:]

#terminal("> vim WEEK01\\0x0001_hello\\main.c")

Write #raw("0x42") in place of #raw("0x92"), save the file, and run it again. The screen is red. The first sign after #raw("0x") picks the color, and the second one says how bright it is.

== Break it on purpose

#keep[Remove the #raw(";") behind #raw("TIA.colubk = MY_COLOR") and build it again:]

#plain-text(("main.c:18: Error: ';' expected",))

=== What happened

The compiler tells you the file, the line and the problem. But look closely: the message says line 18, and the #raw(";") is missing in line 17. The compiler only noticed it when it read the next line.

#box-of("Remember", blue)[
If you find nothing wrong in the line of a message, look at the line above it.
]

== Hack it

A finished cartridge is only a row of numbers. You can change it #strong[without the source code], and that is hacking in its first and best meaning. The color is one of these numbers:

#hack(61466, ("$F01A  A9 92     lda #$92",), ("$F01A  A9 C4     lda #$c4",), "> .\\book\\build_chapter.ps1 1 -At 0x01A -Old \"A9 92\" -New \"A9 C4\" -Run")

The screen is green now, and the C file still says blue. #raw("A9") is the step #emph[put a number into the register A], and the byte behind it is the number. In every week you will hack the cartridge that you have built.

== Four games

#keep[This course has six parts. In the first two you learn the language C and how the Atari draws. In each of the other four you build a complete game, a small piece every week. All of them are finished in the folder already. Play them now:]

#table(columns: (1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Command]], [#strong[Game]], [#raw(".\\book\\build_chapter.ps1 34 -Run")], [#emph[Star Catch]: hop between the lanes, catch stars, and keep away from the rocks], [#raw(".\\book\\build_chapter.ps1 43 -Run")], [#emph[Vault Chase]: a maze, two guards, and a coin that turns them around], [#raw(".\\book\\build_chapter.ps1 53 -Run")], [#emph[Sky Swarm]: a space shooter with waves, bombs and a saucer], [#raw(".\\book\\build_chapter.ps1 67 -Run")], [#emph[Lampkeeper]: an adventure with eight rooms, a crab and an eel])

The arrow keys are the joystick, and the space bar is the button. The key F2 starts again.

#box-of("Watch out", red)[
Do not only read this book. Type the programs, run them, and break them. You cannot learn to ride a bicycle from a book, and programming is the same.
]

#every-step("0x0001_hello")

== What you learned

- A computer follows a list of steps. The list is a program.
- The 6507 runs the program, the TIA makes picture and sound, and the RIOT has the memory and the wires to the joystick.
- RAM can change. ROM cannot.
- The compiler cc65 turns C into a cartridge with 4,096 bytes.
- Stella acts like an Atari and starts your cartridge.

#your-turn

#task[Who does it?][
TIA, 6507 or RIOT? Which chip draws a red rock, adds two numbers, remembers your points, plays a tone, and knows that the joystick is pushed?
]

#task[RAM or ROM?][
Where would you put these: the picture of a ship, the column of the ship, the notes of a song, the lives that are left?
]

#task[A bright one][
Paint the screen in the brightest blue that there is. The second sign can be 0 to 9 and A to F.
]

== Review

+ What is a bug?
+ What does a compiler do?
+ How many numbers fit into the RAM of the Atari?
+ The compiler complains about line 30, but line 30 is fine. Where do you look?
