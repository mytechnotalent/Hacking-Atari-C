// Appendix: C, the chips, mistakes, words and sources.
#import "style.typ": *
#import "index.typ": extra

// Table with small rows and a headline that repeats.
#let small(widths, ..cells) = table(columns: widths, inset: (x: 6pt, y: 4pt),
  fill: (x, y) => if y == 0 { pale }, ..cells)

#extra[All the C in this book]

C is much bigger than this. But with these few pages you can write whole games. You have four of them.

== Numbers

#small((auto, auto, 1fr, auto),
  table.header([*You write*], [*Bytes*], [*What fits*], [*Chapter*]),
  [`unsigned char`], [1], [0 to 255. Take this one whenever you can], [6],
  [`signed char`], [1], [-128 to 127], [6],
  [`unsigned int`], [2], [0 to 65535], [6],
  [`200`], [], [A decimal number], [4],
  [`0xC8`], [], [The same number in hex], [4],
  [`const`], [], [It never changes. A `static const` table lies in the ROM], [11],
  [`static`], [], [In front of a variable or a function: only this file can use it], [3],
  [`extern`], [], [It is made in another file], [13],
  [`#define COUNT 9`], [0], [A name for a number. It needs no memory], [1])

On your computer an `int` has four bytes. With cc65 it has two.

== Math

#small((auto, 1fr, auto),
  table.header([*You write*], [*What it does*], [*Chapter*]),
  [`a + b`, `a - b`], [Plus and minus. Over the edge of a byte, it wraps around], [5],
  [`a * b`, `a / b`, `a % b`], [Times, divided by, and the rest. Slow, if the number is not 2, 4, 8, ...], [5, 14],
  [`a = b;`], [Puts the number of `b` into `a`], [3],
  [`a += b;`, `a -= b;`], [Short for `a = a + b;` and `a = a - b;`], [5],
  [`++a;`, `--a;`], [Adds 1, takes 1 away], [5])

== Bits

#small((auto, 1fr, auto),
  table.header([*You write*], [*What it does*], [*Chapter*]),
  [`a & b`], [A bit is 1 if it is 1 in both. This keeps some bits], [10],
  [`a | b`], [A bit is 1 if it is 1 in one of them. This turns bits on], [10],
  [`a ^ b`], [A bit is 1 if the two are different. This switches bits], [10],
  [`~a`], [All bits the other way round], [10],
  [`a << 3`], [All bits 3 places to the left: times 8], [10],
  [`a >> 3`], [All bits 3 places to the right: divided by 8], [10])

== Questions

#small((auto, 1fr, auto),
  table.header([*You write*], [*It is true if ...*], [*Chapter*]),
  [`a == b`, `a != b`], [... both are the same, ... they are different], [7],
  [`a < b`, `a > b`], [... `a` is smaller, ... `a` is bigger], [7],
  [`a <= b`, `a >= b`], [... the same or smaller, ... the same or bigger], [7],
  [`a && b`], [... both are true. If `a` is false, `b` is not even looked at], [8],
  [`a || b`], [... one of them is true], [8],
  [`!a`], [... `a` is false, so 0], [8],
  [`a ? b : c`], [Not a question alone: it gives `b` if `a` is true, else `c`], [26])

== Ways through a program

#small((auto, 1fr, auto),
  table.header([*You write*], [*What it does*], [*Chapter*]),
  [`if (a) { ... } else { ... }`], [The first part if `a` is true, else the second], [7],
  [`for (i = 0; i < 9; ++i) { ... }`], [Nine rounds, with `i` from 0 to 8], [9],
  [`while (a) { ... }`], [Again and again as long as `a` is true], [9],
  [`do { ... } while (a);`], [The same, but the question comes at the end. So there is always one round], [23],
  [`for (;;) { ... }`], [Forever], [2],
  [`break;`], [Leaves the loop], [59],
  [`continue;`], [Goes on with the next round], [38],
  [`return;`, `return a;`], [Leaves the function, and gives a number back], [12])

== Tables and functions

#small((auto, 1fr, auto),
  table.header([*You write*], [*What it does*], [*Chapter*]),
  [`unsigned char g_a[5];`], [Five boxes, with the numbers 0 to 4], [11],
  [`g_a[i]`], [Box number `i`. Nobody checks if there is one!], [11],
  [`sizeof(g_a)`], [Number of bytes], [],
  [`void Name(void) { ... }`], [A function that gets nothing and gives nothing], [12],
  [`unsigned char Name(unsigned char n);`], [Says that there is such a function in another file], [13],
  [`__fastcall__`], [The last number travels in a register. Only for cc65], [12],
  [`#include "name.h"`], [Brings in the text of another file], [13])

#watch[There is no `printf`, no files, and no `malloc` here. They would need a screen with text, a disk and more memory. All of that exists in C on your computer.]

#extra[The chips of the Atari]

All the special boxes of the Atari 2600, with their names in cc65. For them you need `#include <atari2600.h>`. The ones with a chapter number are used in this book. The others are for your own games.

== Drawing: write only

You can put numbers into these boxes, but you cannot read them.

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*What it does*], [*Chapter*]),
  [`$00`], [`TIA.vsync`], [Bit 1 on: vertical sync], [15],
  [`$01`], [`TIA.vblank`], [Bit 1 on: the screen is dark], [15],
  [`$02`], [`TIA.wsync`], [Wait for the next scanline], [15],
  [`$03`], [`TIA.rsync`], [For testing the chip. Do not use it], [],
  [`$04`], [`TIA.nusiz0`], [Size and copies of player 0, size of missile 0], [18],
  [`$05`], [`TIA.nusiz1`], [The same for player 1 and missile 1], [22],
  [`$06`], [`TIA.colup0`], [Color of player 0 and missile 0], [18],
  [`$07`], [`TIA.colup1`], [Color of player 1 and missile 1], [22],
  [`$08`], [`TIA.colupf`], [Color of the playfield and the ball], [17],
  [`$09`], [`TIA.colubk`], [Color of the background], [1],
  [`$0A`], [`TIA.ctrlpf`], [How the playfield works, size of the ball], [17],
  [`$0B`], [`TIA.refp0`], [Bit 3 on: mirror player 0], [36],
  [`$0C`], [`TIA.refp1`], [Bit 3 on: mirror player 1], [55],
  [`$0D`], [`TIA.pf0`], [Playfield, blocks 0 to 3], [17],
  [`$0E`], [`TIA.pf1`], [Playfield, blocks 4 to 11], [17],
  [`$0F`], [`TIA.pf2`], [Playfield, blocks 12 to 19], [17],
  [`$1B`], [`TIA.grp0`], [One picture row of player 0], [18],
  [`$1C`], [`TIA.grp1`], [One picture row of player 1], [22],
  [`$1D`], [`TIA.enam0`], [Bit 1 on: show missile 0], [38],
  [`$1E`], [`TIA.enam1`], [Bit 1 on: show missile 1], [55],
  [`$1F`], [`TIA.enabl`], [Bit 1 on: show the ball], [50])

== Placing: write only

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*What it does*], [*Chapter*]),
  [`$10`], [`TIA.resp0`], [Player 0 starts where the beam is now], [18],
  [`$11`], [`TIA.resp1`], [The same for player 1], [30],
  [`$12`], [`TIA.resm0`], [The same for missile 0], [38],
  [`$13`], [`TIA.resm1`], [The same for missile 1], [55],
  [`$14`], [`TIA.resbl`], [The same for the ball], [50],
  [`$20`], [`TIA.hmp0`], [Fine move of player 0], [19],
  [`$21`], [`TIA.hmp1`], [Fine move of player 1], [30],
  [`$22`], [`TIA.hmm0`], [Fine move of missile 0], [38],
  [`$23`], [`TIA.hmm1`], [Fine move of missile 1], [55],
  [`$24`], [`TIA.hmbl`], [Fine move of the ball], [50],
  [`$25`], [`TIA.vdelp0`], [Hold back `grp0` until `grp1` is stored], [22],
  [`$26`], [`TIA.vdelp1`], [Hold back `grp1` until `grp0` is stored], [22],
  [`$27`], [`TIA.vdelbl`], [Hold back `enabl` until `grp1` is stored], [],
  [`$28`], [`TIA.resmp0`], [Bit 1 on: hide missile 0 in the middle of player 0], [],
  [`$29`], [`TIA.resmp1`], [The same for missile 1 and player 1], [],
  [`$2A`], [`TIA.hmove`], [Do all fine moves now], [19],
  [`$2B`], [`TIA.hmclr`], [Set all fine moves to 0], [29],
  [`$2C`], [`TIA.cxclr`], [Forget all collisions], [33])

In `kernel.s` the names are the same in capital letters, without `TIA.` in front. A store such as `TIA.wsync = 0;` does its work at once, and the number does not matter. It is the same for `rsync`, all names with `res` and one letter more, `hmove`, `hmclr` and `cxclr`.

*Fine moves* use only the high half of the byte. `0x70` is 7 pixels to the left, `0x10` is 1 to the left, `0xF0` is 1 to the right, and `0x80` is 8 to the right.

== Sound: write only

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*What it does*], [*Chapter*]),
  [`$15`], [`TIA.audc0`], [Type of voice 0, 0 to 15], [26],
  [`$16`], [`TIA.audc1`], [Type of voice 1], [27],
  [`$17`], [`TIA.audf0`], [Pitch of voice 0, 0 to 31. High numbers sound low], [26],
  [`$18`], [`TIA.audf1`], [Pitch of voice 1], [27],
  [`$19`], [`TIA.audv0`], [Volume of voice 0, 0 to 15], [26],
  [`$1A`], [`TIA.audv1`], [Volume of voice 1], [27])

#small((auto, 1fr),
  table.header([*Type*], [*What it is like*]),
  [0, 11], [Silent],
  [1], [Buzz],
  [2, 3], [Rough buzz that changes],
  [4, 5], [Clear tone],
  [6, 10], [Deep tone],
  [7, 9], [Reedy tone],
  [8], [Noise],
  [12, 13], [Clear tone, lower than 4],
  [14, 15], [Very deep])

The best way to learn them is to listen. Change one number in `g_types` and try it.

== Reading: collisions and buttons

The same addresses do something else when you _read_ them.

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*Bit 7 on*], [*Bit 6 on*]),
  [`$00`], [`TIA.cxm0p`], [Missile 0 hit player 1], [Missile 0 hit player 0],
  [`$01`], [`TIA.cxm1p`], [Missile 1 hit player 0], [Missile 1 hit player 1],
  [`$02`], [`TIA.cxp0fb`], [Player 0 hit the playfield], [Player 0 hit the ball],
  [`$03`], [`TIA.cxp1fb`], [Player 1 hit the playfield], [Player 1 hit the ball],
  [`$04`], [`TIA.cxm0fb`], [Missile 0 hit the playfield], [Missile 0 hit the ball],
  [`$05`], [`TIA.cxm1fb`], [Missile 1 hit the playfield], [Missile 1 hit the ball],
  [`$06`], [`TIA.cxblpf`], [The ball hit the playfield], [Not used],
  [`$07`], [`TIA.cxppmm`], [The two players hit], [The two missiles hit])

Once a collision bit is on, it stays on until you write to `TIA.cxclr`. #Ch("star-hits") uses them for the first time. _Lampkeeper_ compares places instead.

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*What it tells you*], [*Chapter*]),
  [`$08` to `$0B`], [`TIA.inpt0` to `TIA.inpt3`], [Paddle controllers], [],
  [`$0C`], [`TIA.inpt4`], [Bit 7 is 0: button of joystick 1 is down], [24],
  [`$0D`], [`TIA.inpt5`], [Bit 7 is 0: button of joystick 2 is down], [])

== The RIOT: joysticks, switches and timer

#small((auto, auto, 1fr, auto),
  table.header([*Address*], [*Name*], [*What it does*], [*Chapter*]),
  [`$80` to `$FF`], [], [The 128 bytes of RAM], [3],
  [`$0280`], [`RIOT.swcha`], [Joystick directions], [20],
  [`$0281`], [`RIOT.swacnt`], [Makes the joystick port send. Leave it at 0], [],
  [`$0282`], [`RIOT.swchb`], [Switches on the console], [29],
  [`$0283`], [`RIOT.swbcnt`], [The same for the switches. Leave it at 0], [],
  [`$0284`], [`RIOT.intim`], [Read the time left], [14],
  [`$0285`], [`RIOT.timint`], [Bit 7 on: the time is over], [15],
  [`$0294`], [`RIOT.tim1t`], [Start the timer, 1 cycle a tick], [],
  [`$0295`], [`RIOT.tim8t`], [8 cycles a tick], [14],
  [`$0296`], [`RIOT.tim64t`], [64 cycles a tick], [15],
  [`$0297`], [`RIOT.t1024t`], [1024 cycles a tick], [])

#keep[In both boxes, *0 means pressed*:]

#small((auto, 1fr, 1fr),
  table.header([*Bit*], [*`RIOT.swcha`*], [*`RIOT.swchb`*]),
  [7], [Joystick 1 right], [Difficulty of player 2, 1 is A],
  [6], [Joystick 1 left], [Difficulty of player 1, 1 is A],
  [5], [Joystick 1 down], [Not used],
  [4], [Joystick 1 up], [Not used],
  [3], [Joystick 2 right], [1 is color, 0 is black and white],
  [2], [Joystick 2 left], [Not used],
  [1], [Joystick 2 down], [Select],
  [0], [Joystick 2 up], [Reset])

== Bits of `nusiz0` and `nusiz1`

#small((auto, 1fr),
  table.header([*Low half*], [*The player is*]),
  [0], [One, normal size],
  [1], [Two, close together],
  [2], [Two, a bit apart],
  [3], [Three, close together],
  [4], [Two, far apart],
  [5], [One, double width],
  [6], [Three, a bit apart],
  [7], [One, four times as wide])

The high half is the width of the missile: `0x00` is 1 pixel, `0x10` is 2, `0x20` is 4 and `0x30` is 8. Add both halves: `0x25` is a double player with a missile of 4 pixels.

== Bits of `ctrlpf`

#small((auto, 1fr),
  table.header([*Bit*], [*When it is on*]),
  [0], [The right half of the playfield is a mirror],
  [1], [The left half gets the color of player 0, the right half that of player 1],
  [2], [The playfield is drawn in front of the players],
  [4 and 5], [Width of the ball: `0x00` is 1 pixel, `0x10` is 2, `0x20` is 4, `0x30` is 8])

== Colors

The first hex digit is the row and the second is the column. `0x46` is red.

#shot("colors.png", width: 100%)[All 128 colors.]

This picture was made by a program on the Atari in Stella. On a real TV, the colors look a little different. TVs in Europe used another system with other colors.

#extra[Fixing common mistakes]

Everybody makes mistakes, every day. Good programmers are not the ones who make none. They are the ones who find them fast.

== The four golden rules

+ *Read the first error first.* One mistake can make ten errors. Fix the first one and build again.
+ *Change one thing at a time.* Then you know what did it.
+ *Go back to the last version that worked.* Copy your folder whenever something works.
+ *Explain your code to somebody*, line by line. A pet or a toy is fine. You will often find the mistake while you talk.

== The compiler complains

`main.c:32: Error` means: look at line 32 of the file `main.c`. Sometimes the mistake is a little above this line.

#small((1.15fr, 1fr),
  table.header([*Message*], [*What is wrong*]),
  [`';' expected`], [A semicolon is missing, often in the line above],
  [`'}' expected`], [A bracket is missing. Count them],
  [`Include file 'scren.h' not found`], [A typing mistake in a file name. The errors after it come from the same mistake],
  [`Undeclared identifier 'STAR_COUNT'`], [cc65 does not know this name. You mistyped it, or an `#include` is missing],
  [`Call to undeclared function 'ShipUpdate'`], [The same for a function],
  [`Conflicting types for 'g_pears'`], [Two things have the same name, or the header and the C file do not fit together],
  [`Assignment to const variable`], [You want to change something that lies in the ROM],
  [`Excess elements in array initializer`], [There are more numbers than places in the table],
  [`Too few arguments in function call`], [The function wants more numbers. Look at its header],
  [`Too many arguments in function call`], [The function wants fewer numbers],
  [`Statement has no effect`], [Often `==` where you wanted `=`],
  [`Variable 'g_much' is defined but never used`], [Delete it, or use it. Maybe you mistyped it somewhere])

The last two are only warnings for most compilers. Our script makes errors of them, because nearly always a real mistake is behind them.

== The linker complains

The linker `ld65` puts all files together. It does not know lines, only names and sizes.

#small((1.15fr, 1fr),
  table.header([*Message*], [*What is wrong*]),
  [`Unresolved external '_ShipUpdate'`], [Somebody calls `ShipUpdate`, but there is no such function in any file. You mistyped it, or a C file is missing in the folder. The line in front of the name is normal],
  [`Segment 'RODATA' overflows memory area 'ROM' by 125 bytes`], [The game is too big for the cartridge],
  [`Segment 'BSS' overflows memory area 'RAM'`], [Too many variables. There are only 128 bytes])

If your game is too big, look for tables that you do not need, and for code that is written twice. Put that into one function. #Ch("compiler") shows which C is small and which is big.

== The frame check complains

#small((1.15fr, 1fr),
  table.header([*Message*], [*What is wrong*]),
  [`such as 261.00 lines`], [A frame is too short. Often a `TIA.wsync` or a call of `FrameWaitEnd` is missing],
  [`such as 263.00 lines`], [A frame is too long. You do too much in vertical blank or overscan],
  [`holding left, ...`], [It happens only while you push left. Look at the code for that],
  [`The ROM stopped sending VSYNC.`], [The program is stuck in a loop that never ends])

If a loop never ends, ask: does the number that I count really change? An `unsigned char` is never bigger than 255, and it is never below 0. So `i < 256` and `i >= 0` are always true.

If you have too much work for one part, move some of it to the other. Or do it only in every second frame, like the eel.

== No error, but it does the wrong thing

#keep[These are the hardest, because nobody tells you.]

#small((1fr, 1.5fr),
  table.header([*What you see*], [*Look for this*]),
  [A number jumps to 255], [You went below 0. Check before you use `--`],
  [A number starts again at 0], [It was bigger than 255. Do you need an `unsigned int`?],
  [An `if` is always true], [A semicolon behind the bracket, as in `if (a);`],
  [Only the first line belongs to the `if`], [The brackets `{ }` are missing],
  [A mask does not work], [`a & 1 == 0` first does `1 == 0`. Write `(a & 1) == 0`],
  [A variable changes by itself], [You write behind the end of a table. Look at its neighbors in the file `main.lbl`],
  [It works only sometimes], [You read a variable before you put something in it. Set it in your `Init` function])

== The picture is wrong

#small((1fr, 1.5fr),
  table.header([*What you see*], [*Look for this*]),
  [The picture rolls or jumps], [Not 262 lines. Read the frame check],
  [Junk instead of a sprite], [The number of the picture is too big, or a picture does not have 8 rows],
  [A sprite is on the wrong side], [Its column is below 0 or above 152],
  [Walls are shifted or torn], [`pf0`, `pf1` or `pf2` is stored too late in the line. Count the cycles],
  [Everything is black], [`TIA.vblank` was never set back to 0])

== How to look inside

#keep[Stella has a debugger, and so you can see every box:]

#terminal("> .\\book\\build_chapter.ps1 34 -Step")

+ Look at the RAM. Is the number there what you expect?
+ Run one frame and look again. Did it change?
+ If not, let the program stop at your function, and go step by step.

#Ch("steps") shows you how. Do not guess. *Look.*

#extra[Glossary]

Short meanings of the special words in this book. The number says in which chapter you can read more.

#{
  show table: set block(breakable: true)
  small((auto, 1fr, auto),
  table.header([*Word*], [*Meaning*], [*Chapter*]),
  [*A, accumulator*], [The register that does the math], [3],
  [*Address*], [The number of a box in memory], [3],
  [*Argument*], [A number that you give to a function], [12],
  [*Array*], [Another word for a table], [11],
  [*Assembly*], [The language of the chip itself. One line is one step], [14, 19],
  [*Balancing*], [Trying other numbers until a game is hard enough and still fair], [64],
  [*Ball*], [A small bar of the TIA. _Sky Swarm_ uses it for bombs, and _Lampkeeper_ as a side wall], [50, 54],
  [*Band*], [Eight rows of a room that share the same walls], [54],
  [*BCD*], [A way to write decimal numbers in bytes: each digit gets four bits], [25],
  [*Beat*], [The shortest step of a song], [27],
  [*Binary*], [Counting with only 0 and 1], [4],
  [*Bit*], [One 0 or 1], [4],
  [*Block*], [Some lines of C between two brackets], [7],
  [*Box*], [Our word for one place in memory. It holds one byte], [3],
  [*Branch*], [A step of the chip that jumps only if something is true], [7],
  [*Bug*], [A mistake in a program], [1],
  [*Building*], [Turning all files of a program into one cartridge], [13],
  [*Byte*], [Eight bits, a number from 0 to 255], [4],
  [*Call*], [Jump into a function. At its end, the program comes back], [12],
  [*Carry*], [The one that is left over when a sum is bigger than a byte], [5],
  [*Cell*], [One square of a maze: a wall or open], [35],
  [*Collision*], [Two things touch on the screen. The TIA notices it by itself], [33],
  [*Comment*], [Text for people. The compiler skips it], [2],
  [*Compiler*], [The program that turns C into steps for the chip. Ours is cc65], [1],
  [*Constant*], [Something that never changes], [11],
  [*CPU*], [The chip that does all the steps of a program. Ours is the 6507], [1],
  [*Cycle*], [One tick of the clock of the 6507], [14],
  [*Debouncing*], [Counting one press of a button only once], [25, 59],
  [*Debugger*], [A tool that stops a program and shows what is inside], [2],
  [*Edge*], [The moment in which something changes, such as a button that goes down], [25],
  [*Emulator*], [A program that acts like another machine. Stella is one], [1],
  [*End mark*], [A number in a table that means: stop here], [27],
  [*Flicker*], [Two things take turns with one sprite, so each one is there only half of the time], [41],
  [*Font*], [The pictures of all letters and digits], [21],
  [*Frame*], [One whole picture. There are 60 in a second], [15],
  [*Function*], [A piece of code with a name that you can call], [12],
  [*Header file*], [A file with `.h`. It says what is in a C file], [13],
  [*Hexadecimal, hex*], [Counting with 16 digits, 0 to 9 and A to F], [4],
  [*Hit box*], [The area in which a touch counts. It is often smaller than the picture], [63],
  [*Index*], [The number that says which place of a table you want], [11],
  [*Kernel*], [The code that draws the picture while the beam runs], [29],
  [*Lane*], [A strip of the screen in which the same sprite is used again], [29],
  [*Linker*], [The program that puts all parts together into one cartridge], [13],
  [*Local variable*], [A variable that belongs to one function], [12],
  [*Loop*], [Code that runs again and again], [9],
  [*Mask*], [A number that picks some bits out of a byte], [10],
  [*Missile*], [A small bar of the TIA. Coins and shots are missiles], [38],
  [*Module*], [A C file and its header, with one job], [13],
  [*Overscan*], [The dark lines below the picture], [15],
  [*Page*], [256 bytes that lie side by side], [22],
  [*Parameter*], [The box in a function that takes the number you give to it], [12],
  [*Pixel*], [The smallest dot on the screen], [17],
  [*Player*], [The name of the TIA for a sprite of 8 pixels], [18],
  [*Playfield*], [The big blocks. Our walls are made of them], [17],
  [*Pointer*], [A box that holds an address], [22],
  [*Program*], [A list of steps for a computer], [1],
  [*Prompt*], [The place in the debugger where you type commands], [2],
  [*Prototype*], [A line that says which numbers a function takes and gives], [13],
  [*RAM*], [Memory that you can change. The Atari has 128 bytes], [1],
  [*Register*], [A box inside a chip], [3],
  [*RIOT*], [The chip with the RAM, the timer and the joysticks], [1],
  [*ROM*], [Memory that never changes: the cartridge], [1],
  [*Row*], [Two scanlines that belong together in our kernels], [29],
  [*Scanline*], [One line of the TV picture], [15],
  [*Seed*], [The number with which random numbers begin], [24],
  [*Shift*], [Moving all bits to the left or to the right], [10],
  [*Shift register*], [A byte that makes random numbers by shifting], [24],
  [*Signed*], [A number that can be below 0], [6],
  [*Sprite*], [A picture that can move], [18],
  [*Stack*], [A pile of numbers. The last one in is the first one out], [12],
  [*State*], [What the game is doing now: title, play, win or start again], [66],
  [*Stub*], [A small stand-in for a part that is not written yet], [62],
  [*Table*], [Many numbers in a row with one name], [11],
  [*TIA*], [The chip that makes the picture and the sound], [1],
  [*Timer*], [A clock that counts down], [14],
  [*Tunneling*], [Something so fast that it goes through a thing without touching it], [65],
  [*Type*], [How big a number is, and if it can be below 0], [6],
  [*Variable*], [A box with a name], [3],
  [*Vertical blank*], [The dark lines above the picture], [15],
  [*Vertical sync*], [The signal for a new frame], [15],
  [*Voice*], [One of the two sounds that the TIA can play], [26],
  [*Wrap around*], [Go past 255 and start again at 0], [4],
  [*X, Y*], [Two registers for counting and for tables], [3])
}

#extra[Sources]

#keep[Everything in this book was tried out: every program was compiled, its frames were counted, and its steps were recorded from the real program. The rules themselves were found out by many people, over fifty years. If you want to know more, read where they explain it:]

#small((1fr, 1.4fr),
  table.header([*What*], [*Where*]),
  [The language C], [Brian Kernighan and Dennis Ritchie: "The C Programming Language", 2nd edition, 1988],
  [The compiler cc65], [Its manual and its page about the Atari 2600, `cc65.github.io`],
  [The instructions of the 6502], [MOS Technology: "MCS6500 Microcomputer Family Programming Manual", 1976],
  [The TIA], [Steve Wright: "Stella Programmer's Guide", 1979],
  [The emulator and its debugger], [The Stella manual, `stella-emu.github.io`],
  [Other people who write games for the Atari 2600], [The forum "Atari 2600 Programming", `forums.atariage.com`])

The fonts are Atkinson Hyperlegible, JetBrains Mono and Share Tech Mono.

Atari is a trademark of its owner. This book is not made or approved by them.
