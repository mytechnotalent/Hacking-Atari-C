// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("joystick", "Your hands on the machine", (
  [read the four directions of the joystick],
  [move the keeper by one pixel in each frame],
  [make the keeper look to the left],
  [keep the keeper on the screen],
))

#shots("ch56", [The keeper at the start.], [The joystick was pushed to the right.], [Then up. The keeper is on the way.])

== A cartoon

A film is a row of pictures that do not move. If each one is a bit different, your eye sees movement. A game does the same. 60 times in a second it asks the joystick, changes a number, and draws everything again.

One pixel in each frame is 60 pixels in a second. The keeper needs less than three seconds from one side of the screen to the other.

== Ask the joystick

You have done this in three games. Here the keeper goes in all four directions, and looks to the left or to the right.

#listing("0x0038_joystick/keeper.c", from: 51, to: 63)

#keep[Go through the first part slowly:]

+ Is bit 6 zero? Then the stick is pushed to the left.
+ #raw("TIA.refp0") turns the picture of the sprite around. The TIA does it by itself. You need no second picture.
+ The game remembers the direction for later: the item in the hand must know it.
+ If the keeper is not at the edge, the column becomes 1 smaller.

#raw("else if") means: only if it was not left, ask for right. Up and down work in the same way, but without turning around:

#listing("0x0038_joystick/keeper.c", from: 68, to: 76)

Both functions run in every frame. So you can walk to the left #strong[and] up at the same time, and the keeper moves diagonally.

== The edges

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Edge]], [#strong[Number]], [#strong[Why]], [Left], [0], [The first pixel], [Right], [152], [The screen has 160 pixels, and the keeper is 8 wide], [Top], [1], [The kernel cannot start a sprite on row 0], [Bottom], [88], [There are 96 rows, and the keeper is 8 high])

#raw("g_keeper_x") is the #strong[left edge] of the keeper, not the middle. You will need this again and again.

== The plan of the main loop

#listing("0x0038_joystick/main.c", from: 31, to: 37)

#listing("0x0038_joystick/main.c", from: 42, to: 54)

The game thinks at two places: a little in the vertical blank, and the walking in the overscan. This plan stays until the end. We only add new lines.

The reset switch is a bit in #raw("RIOT.swchb");. In Stella it is the key F2. It simply starts the game again.

== The program

#whole-code("0x0038_joystick")

== Run it

#terminal("> .\\book\\build_chapter.ps1 56 -Run")

Walk with the arrow keys. The keeper walks through the rocks like a ghost. We will repair that next week.

#large-shots("ch56", [The keeper at the start.], [The joystick was pushed to the right.], [Then up. The keeper is on the way.])

== Break it on purpose

Remove the #raw("!") in the first question: #raw("if (RIOT.swcha & JOY_LEFT)"). What will the keeper do when nobody touches the joystick?

=== What happened

The keeper walks to the left without any help, and stops only when you #strong[push] to the left. A 1 means #emph[not pushed];. Without the #raw("!") everything is upside down.

#keep[Now put it back, and remove the line that asks for the left edge:]

#plain-text(("if (g_keeper_x != LEFT_EDGE)",))

Walk to the left. At column 0 the next step makes 255. The kernel tries to place the sprite there, and the keeper appears far away at another place. It is the old friend from #ch("bytes"): wrapping around.

== Hack it

The sprite turns around with #raw("08");. Take it away:

#hack(61570, ("$F082  A9 08     lda #$08",), ("$F082  A9 00     lda #$00",), "> .\\book\\build_chapter.ps1 56 -At 0x082 -Old \"A9 08\" -New \"A9 00\" -Run")

Now the keeper walks #strong[backwards] to the left, like a moonwalk. The walking is not changed at all. Only the picture does not turn.

#every-step("0x0038_joystick")

== What you learned

- In each frame the game reads the joystick, changes numbers and draws again.
- A joystick bit is 0 while the direction is pushed.
- #raw("TIA.refp0") turns the sprite around.
- The column is the left edge of the sprite, so the last one is 152.

#your-turn

#task[How long?][
How many seconds does the keeper need from the top to the bottom? One second has 60 frames.
]

#task[Half speed][
How could you make the keeper walk at half speed? Describe it in words. Tip: a counter and #raw("& 1");.
]

#task[Run!][
While the button is pressed, the keeper should walk twice as fast. The button is #raw("TIA.inpt4"), and bit 7 is 0 while it is pressed.
]

#task[Around the world][
If the keeper leaves the screen at the left, the keeper should come back at the right, and the other way round.
]

== Review

+ Which bit of #raw("RIOT.swcha") is left?
+ Why is the last column 152 and not 159?
+ How does the keeper turn around without a second picture?
+ In which part of the frame does the keeper walk?
+ What would happen if #raw("WalkSideways") ran twice in each frame?
