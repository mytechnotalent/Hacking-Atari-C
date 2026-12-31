// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("shot", "One button, one shot", (
  [start a shot at the tip of the ship],
  [move it up and end it at the top],
  [hide something by giving it a row that does not exist],
  [explain a comparison that protects from going below 0],
))

#shots("ch45", [Ready to shoot.], [Fire! The shot has just left the ship.], [It is nearly at the top. Then you can shoot again.])

What is a shooter without a shot? This week the button gets something to do.

== The missile, once more

In Vault Chase, missile 0 was a coin that lay still. Now it flies. It has the color of the ship, which is just right.

#keep[The shot has a column and a row, #raw("g_shot_x") and #raw("g_shot_y");. It has two states:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[State]], [#strong[How do we know?]], [It flies], [#raw("g_shot_y") is 0 to 87], [There is none], [#raw("g_shot_y") is #raw("ROW_HIDDEN"), 200])

There are only 88 rows. So in row 200, nobody ever sees it. No extra variable is needed for #emph[is it there or not?];.

== Only one at a time

#keep[In each frame, #raw("MoveShot") asks one question: is there a shot?]

- No: look at the button. Is it pressed? Then start one.
- Yes: move it up. Is it at the top? Then hide it.

So the button does nothing while a shot is flying. That sounds like a limit, but it makes the game better. If you miss, you have to #strong[wait];. So you begin to aim. Many famous shooters work like this.

== The program

#whole-code("0x002d_shot")

== How it works

#strong[From the tip.] The ship is 7 pixels wide, and its tip is in the fourth column. So the shot starts at #raw("g_ship_x + 3");.

#strong[Three rows in a frame.] The shot needs about 25 frames to the top, less than half a second.

#strong[The careful question.] #raw("if (g_shot_y > SHOT_SPEED)") asks #strong[before] the program subtracts. If the row is 2, then 2 - 3 would be -1, and a byte cannot do that. It would become 255.

#strong[The kernel.] Each row now begins with the macro #raw("RowTop");. A macro is a piece of text with a name, and the assembler puts it in wherever the name stands. Why no function? A call costs 12 cycles, and in a scanline there are only 76.

== Run it

#terminal("> .\\book\\build_chapter.ps1 45 -Run")

Hold the button, and fly while you shoot.

#large-shots("ch45", [Ready to shoot.], [Fire! The shot has just left the ship.], [It is nearly at the top. Then you can shoot again.])

== Break it on purpose

In #raw("MoveShot"), make the question less careful: #raw("else if (g_shot_y)") in place of #raw("else if (g_shot_y > SHOT_SPEED)").

=== What happened

The shot leaves the sky at the top. For a second you cannot shoot. Then the same shot comes up out of the #strong[ground] and flies through the sky again. Its row went from 2 to 255, and on down to 87. There it is on the screen once more.

Whenever something in a game comes back from the wrong side, think of a byte that went below 0.

== Hack it

The shot goes up by 3 in each frame: #raw("E9 03") means #emph[subtract 3];. Make it a snail:

#hack(62571, ("$F46B  E9 03     sbc #$03",), ("$F46B  E9 01     sbc #$01",), "> .\\book\\build_chapter.ps1 45 -At 0x46B -Old \"E9 03\" -New \"E9 01\" -Run")

Now you will aim very carefully.

#every-step("0x002d_shot")

== What you learned

- Row 200 means: not there.
- One shot at a time makes the player aim.
- Ask before you subtract.
- A macro saves the time of a call.

#your-turn

#task[How long?][
The shot starts in row 77 and moves 1 row in each frame. How many seconds does it need to the top?
]

#task[Faster][
Let the shot fly 5 rows in each frame.
]

#task[Too fast?][
An enemy is 4 rows high, and the shot is 3 rows high. What could go wrong if the shot flew 10 rows in each frame?
]

== Review

+ What does #raw("g_shot_y == ROW_HIDDEN") mean?
+ Why does the button do nothing while a shot flies?
+ Why does the program ask before it subtracts?
+ What is a macro?
