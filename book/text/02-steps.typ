// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("steps", "Watch your program at work", (
  [say where a C program starts],
  [explain what brackets and semicolons are for],
  [stop a program in the debugger],
  [run a program line by line, and see what changes],
))

Last week you have seen a program that paints. This week you see how a program #strong[moves]: from one line to the next, from top to bottom.

== Where it starts

Every C program begins at the name #raw("main");. The lines between #raw("{") and #raw("}") are its steps. Each line that does something ends with #raw(";");.

The program does the steps from top to bottom, like a cook with a recipe. The order matters: first crack the egg, then fry it.

== A box for a number

This week's program has one line that is new for you:

#listing("0x0002_steps/main.c", from: 8, to: 8)

It asks for a place in the RAM, and gives it the name #raw("g_step");. Think of a small box with a name on it. Next week is all about such boxes. Today you only need to know: #raw("g_step = 1;") puts the number 1 into this box.

== Notes for people

The text between #raw("/*") and #raw("*/") is a #word[comment];. It is for people, and the compiler skips it. Write down #strong[why] you do something. In three weeks you will thank yourself.

== The program

#whole-code("0x0002_steps")

== Run it

This program paints nothing. It only puts numbers into a box. So how can you see that it works? You look #strong[into the machine];.

A #word[debugger] stops a program and shows you what is inside. It is the best tool that you have, and Stella has one:

#shot("debugger/0x0002_steps.png", width: 100%)[The debugger of Stella.]

#keep[It looks like the cockpit of an airplane, but you need only four places:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Where]], [#strong[What you see]], [Top right], [The boxes inside of the 6507: PC, SP, A, X and Y], [Below them], [All 128 bytes of the RAM. Red means: this has just changed], [Bottom right], [The program as steps of the chip. The frame marks the next one], [Bottom left], [The #word[prompt];. Here you type your commands])

Start the program with #raw("-Step") in place of #raw("-Run"):

#see(2, "pc!=f029", (
  (154, "g_step", 3),
))

There it is: the box #raw("g_step") holds a 3. But the program has put a 1 and a 2 into it, too. Where are they? Gone! A box holds only one number, and a new number pushes the old one out.

#keep[You need only a few commands for the debugger:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Command]], [#strong[What it does]], [#raw("step")], [Does one step of the chip], [#raw("stepWhile pc!=f024")], [Runs on until the program is at the address #raw("f024")], [#raw("frame")], [Runs on for one picture], [#raw("run")], [Leaves the debugger, and the program goes on])

Near the end of this chapter you find every step of the program, one after the other, with a picture of the RAM. Go through them with Stella. After the first line there is a 1 in the box, then a 2, then a 3.

== The end of the program

A program on your computer ends, and its window closes. Where should a program on the Atari go when it has nothing more to do? There is nothing else. If it ran on, it would read garbage behind its last line.

So all our programs end with #raw("for (;;) { }"). It means: do nothing, forever.

== Break it on purpose

#keep[Remove the #raw(";") behind #raw("g_step = 2");. You know the message. The line is the one #strong[below] the mistake:]

#plain-text(("main.c:16: Error: ';' expected",))

Now put it back, and change the order of the three lines. Put #raw("g_step = 1;") last. What is in the box at the end?

=== What happened

There is a 1 now. The compiler does not mind, because each line alone is fine. It cannot know which order you wanted.

#box-of("Remember", blue)[
The compiler finds wrong writing. Wrong thinking you must find yourself.
]

== Hack it

The number 3 stands in the cartridge, right behind the step #raw("A9") that loads it. Change it to 99, which is #raw("63") in the way the chip writes numbers:

#hack(61476, ("$F024  A9 03     lda #$03",), ("$F024  A9 63     lda #$63",), "> .\\book\\build_chapter.ps1 2 -At 0x024 -Old \"A9 03\" -New \"A9 63\" -Run")

This command opens the debugger. Run the program to its end as before. The box shows #raw("63") now.

#every-step("0x0002_steps")

== What you learned

- A C program starts at #raw("main") and runs from top to bottom.
- Each step ends with a #raw(";");.
- A comment is for people. The compiler skips it.
- The debugger stops the program and shows the RAM.
- Our programs never end. They wait in a loop without an end.

#your-turn

#task[In your head][
What is in #raw("g_step") at the end, if the three lines are #raw("g_step = 9;"), #raw("g_step = 4;") and #raw("g_step = 7;")?
]

#task[Count on][
Let the program count to 5. Watch each number in the debugger.
]

#task[Two notes][
Which of these two comments is better, and why? #raw("/* Puts 3 into g_step. */") or #raw("/* The game begins with three lives. */")
]

== Review

+ Where does every C program start?
+ What does a red number in the RAM of the debugger mean?
+ Why do our programs end with a loop?
+ Does the compiler find a wrong order of the lines?
