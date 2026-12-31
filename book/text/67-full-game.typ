// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("full-game", "Every byte has a home", (
  [say what each file of the game does],
  [read how much ROM and RAM the game needs],
  [find the place of a variable in the RAM],
  [change a finished program without fear],
))

#shots("ch67", [The start of the adventure, on the Rocks.], [The crank in the Boathouse, the first thing that you need.], [The fight with the eel in the Grotto.], [The lamp is lit. You have won the game!])

== You are done

The code of this week is the same as last week, and it is the same as in the folders #raw("src") and #raw("include") at the top of the project. A test compares them byte by byte. #strong[This is the finished game, and you know every line of it.]

Now we look at it from above, as an architect looks at a house.

== The rooms of the house

#table(columns: (auto, 1fr, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[File]], [#strong[Its job]], [#strong[Week]], [#raw("main.c")], [The plan of each frame], [56], [#raw("frame.c")], [Sync and timer, 262 lines], [15], [#raw("room.c"), #raw("room_data.c")], [Walls and the map], [54], [#raw("kernel.s")], [Draws the picture], [55], [#raw("keeper.c")], [Walking], [56], [#raw("item.c")], [Items, button, the shared sprite], [59], [#raw("sound.c")], [Effects and the song], [61], [#raw("gate.c")], [Three gates], [62], [#raw("crab.c")], [The crab], [63], [#raw("eel.c")], [The eel], [64], [#raw("shot.c")], [Blast and spit], [65], [#raw("lamp.c")], [The victory], [66])

Each file has a header that says what it offers. No file knows more than it needs. If you want to change the sound of the gate, you know where to look. This order is worth more than any clever trick.

== One frame of the game

#listing("0x0043_full-game/main.c", from: 57, to: 72)

#keep[Between #raw("FrameBegin") and #raw("FrameWaitVisible") the game prepares the picture. After #raw("FrameBeginOverscan") it moves everybody. This order is not by chance:]

- Shots fly before the sprites are placed, so you see them at the right place.
- Gates are set before the items, and both before the picture.
- Everything that can need much time is in one of the two dark parts.

== 4,096 bytes

#keep[#raw(".\\build.ps1") tells you how much of the cartridge is full. This is where the bytes of our game are:]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Part]], [#strong[Bytes]], [#strong[What it is]], [Code], [2,954], [All functions, and the helpers of cc65], [Tables], [632], [Walls, pictures, notes, places], [Start], [26], [Startup code of cc65], [Vectors], [6], [Tells the chip where to begin], [#strong[Together]], [#strong[3,618]], [of 4,096])

There are 478 bytes left. That is enough for a new enemy, but not for eight more rooms.

#keep[It is interesting to see how it grew:]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[After week]], [#strong[Bytes of ROM]], [#strong[Bytes of RAM]], [55, kernel], [1,158], [41], [57, walls], [1,531], [46], [59, items], [1,997], [63], [62, gates], [2,511], [75], [64, eel], [3,110], [85], [66, lamp], [3,618], [93])

There is also a version of this game that is completely in assembly. You find it in the book #emph[Hacking Atari];. It does the same with 2,788 bytes of ROM and 53 bytes of RAM. C costs you space, and it gives you time: the C code is shorter, easier to read and easier to change. Both are good. A professional knows when to use which one.

== 128 bytes of RAM

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Bytes]], [#strong[Used for]], [26], [Notes of cc65, for example for its own stack], [2], [Notes of the kernel], [65], [Variables of the game], [19], [Free, and the stack of cc65 for parameters], [16], [The stack of the chip])

Where is #raw("g_keeper_x")? Look into the file #raw("build\\main.sym") after building, or see the list of variables below. With this list and the debugger you can #strong[cheat]: stop the game, write another number into the box, and go on. People who make cheats and hacks for old games work exactly like this. But they have no list of names. They must find out by watching which byte changes.

== How it was tested

#keep[#raw("check_frame.py") is a small Atari in Python. It plays the cartridge with all directions of the joystick, with and without the button, and with reset. It checks:]

+ Has every frame exactly 262 lines?
+ Is the stack never too high?

It does not know what a crab is. But it finds the worst mistakes in a few seconds, and it never gets tired. The style of the code is checked, too: #raw(".clang-format") says how it should look, and #raw("build.ps1") stops if a file is different.

#box-of("Remember", blue)[
Test after each small change. If something breaks, you know what it was: the last thing that you did.
]

== The program

Here is the whole game, file by file. You know every line of it.

#whole-code("0x0043_full-game")

== Run it

#terminal("> .\\book\\build_chapter.ps1 67 -Run")

#large-shots("ch67", [The start of the adventure, on the Rocks.], [The crank in the Boathouse, the first thing that you need.], [The fight with the eel in the Grotto.], [The lamp is lit. You have won the game!])

== Break it on purpose

This time you decide what to break. Take any line, and predict what will happen. Then try it. If you are right three times in a row, you have learned to program.

=== What happened

Did the result surprise you? Good. Start the debugger and find out why. There is always a reason. In a computer nothing happens by magic.

== Hack it

This is the finished cartridge, the one that you would sell. Look for the question that wakes up the crab: #emph[is the keeper on the Pier, in room 1?] There is no room 9:

#hack(61469, ("$F01D  C9 01     cmp #$01",), ("$F01D  C9 09     cmp #$09",), "> .\\book\\build_chapter.ps1 67 -At 0x01D -Old \"C9 01\" -New \"C9 09\" -Run")

The crab sits at the left edge, never moves and never pinches again. You have changed a finished game without its source code. All you needed was one byte, and you knew which one.

#every-step("0x0043_full-game")

== What you learned

- The game has 12 C files and one assembly file, and each has one job.
- It uses 3,618 bytes of ROM and 93 bytes of RAM, plus the stack.
- The order of the calls in the main loop is a decision, not an accident.
- C needs more space than assembly, but less of your time.
- Small steps and tests keep a program healthy.

#your-turn

#task[Where do I look?][
In which file would you change: the color of the crab, the shape of the Tower, the start place of the lens, the length of the short notes, the speed of the shots?
]

#task[Is there room?][
You want a second song with 40 notes: 40 bytes for the pitches, and 40 for the lengths. Does it fit? And two more rooms, with 36 bytes for walls and 8 for the other tables each?
]

#task[Find the byte][
Build the game, and find the address of #raw("g_eel_health") in #raw("build\\main.sym");. What would you type into the debugger to win against the eel at once?
]

#task[Read it aloud][
Take the file #raw("keeper.c"), and explain each function to somebody else, or to a rubber duck. Many programmers have one on the desk. When you explain something, you find out what you did not understand.
]

== Review

+ Which part of the ROM is the biggest?
+ How many bytes of the ROM are free?
+ What does #raw("check_frame.py") check?
+ Why are there two dark parts with work in each frame?
+ What is the price of C, compared with assembly?
