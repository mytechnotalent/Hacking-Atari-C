// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("title", "Every game has a door to go in, and a door to go out", (
  [plan a game before you write it],
  [draw several screens with one function],
  [explain why the button must sleep for a second],
  [make a word blink without a counter of its own],
))

#shots("ch28", [The door into your first game. FIRE blinks.], [After the button: GAME OVER, with another song.])

Now it begins. In the next seven weeks you write #strong[Star Catch], a complete game. You have built nearly all the parts already: frames, sprites, text, dice, a score, sounds and a song. Now they come together.

== The plan

#keep[Never begin a game with code. Begin with a sheet of paper:]

- You are a little catcher on the ground.
- Above you there are seven lanes in the sky. In each one something flies: a star or rocks.
- Hop from lane to lane and catch the stars. Do not touch a rock.
- All stars caught? The next level comes, and it is faster.
- You have three lives. For 1,000 points you get one more.

#keep[And who does what? Each file has one job:]

#table(columns: (auto, 1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Week]], [#strong[What comes in]], [#strong[New files]], [28], [The title and the end], [#raw("screen.c")], [29], [The sky, the ground and the catcher], [#raw("kernel.s"), #raw("catcher.c"), #raw("art.c")], [30], [Stars and rocks], [#raw("lanes.c")], [31], [They fly], [], [32], [You hop], [], [33], [You catch, and you get hurt], [], [34], [Levels: the finished game], [])

After each week you have a program that runs. This is how games are really made: small steps, and each step works.

== Two screens, one function

The title and the end look nearly the same: two big words, a score, and FIRE. Two functions would be the same code twice. If you found a mistake in one, you would have to repair the other one, too.

#keep[So there is only one function, #raw("ScreenShow"), and it gets a number. The differences lie in tables:]

#table(columns: (auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Number]], [#strong[First word]], [#strong[Second word]], [#strong[Song]], [0, the title], [STAR], [CATCH], [the title song], [1, the end], [GAME], [OVER], [the song of the end])

You know this idea from the sounds in #ch("effects"): the program stays, the data changes.

== The program

This time there is more to read, but not much of it is difficult. Take one file after the other.

#whole-code("0x001c_title")

== How it works

#strong[The button sleeps.] You lose your last life while you hammer on the button. Without a trick, GAME OVER would be gone before you see it. So #raw("ScreenShow") sets #raw("g_ready") to 60, and for one second the button does nothing. FIRE begins to blink when the button is awake.

#strong[Blinking is free.] #raw("g_time") counts the frames. Look at one bit of it, #raw("0x20");. It is 0 for 32 frames, then 1 for 32 frames, and so on. So #raw("g_time & BLINK") is a lamp that blinks by itself. No counter is needed.

#strong[The word is empty, not missing.] While FIRE is dark, the program draws an empty word. If it drew nothing, the picture would be some lines shorter, and it would jump.

#strong[Which score?] In #raw("DrawScore") there is a pointer to the score, #raw("score");. The title shows the best one, the end shows yours. After that, the same lines work for both.

== Run it

#terminal("> .\\book\\build_chapter.ps1 28 -Run")

Listen to the song, wait until FIRE blinks, and press the space bar. GAME OVER comes, with another song. Press again, and you are back.

#large-shots("ch28", [The door into your first game. FIRE blinks.], [After the button: GAME OVER, with another song.])

== Break it on purpose

In #raw("ScreenShow"), write #raw("g_ready = 0;") in place of #raw("g_ready = DEAF_TIME;");. Hold the button.

=== What happened

The two screens fly past, one after the other, 60 in a second. The program is much faster than your finger! For you, one press is short. For the Atari, it is ten frames or more.

== Hack it

Make FIRE blink four times as fast. The bit #raw("20") becomes #raw("08"):

#hack(62144, ("$F2C0  29 20     and #$20",), ("$F2C0  29 08     and #$08",), "> .\\book\\build_chapter.ps1 28 -At 0x2C0 -Old \"29 20\" -New \"29 08\" -Run")

#every-step("0x001c_title")

== What you learned

- Plan first: what does the player do, and which file does which job?
- One function and some tables can draw many screens.
- After a change of the screen, the button must sleep for a moment.
- One bit of the frame counter is a free blinker.

#your-turn

#task[How long?][
How often does FIRE blink in one second, with the bit #raw("0x20")? And with #raw("0x08")?
]

#task[A red night][
Give the first word another color, and make FIRE blink faster. Two numbers are enough.
]

#task[A score to beat][
The best score is 0 when you switch on. Let it begin with 125, so that there is something to beat. Tip: how do you write 125 in BCD, and which half comes first?
]

== Review

+ Why is there only one function for both screens?
+ What does #raw("g_ready") do?
+ Why does the program draw an empty word?
+ When does #raw("do … while") ask its question?
