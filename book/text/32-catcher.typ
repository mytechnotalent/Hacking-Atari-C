// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("catcher", "The joystick is fast, a hop is slow", (
  [move the catcher in both directions],
  [stop it at the edges],
  [make its legs move],
  [turn a held joystick into single hops],
))

#shots("ch32", [On the ground, with three lives.], [Up in the fourth lane, between the rocks.], [Nearly at the top. Nothing can hurt you yet.])

Until now you could only watch. Now you take the joystick.

== Two kinds of moving

To the #strong[side], the catcher walks: one pixel in each frame, as long as you hold the joystick. You did this in #ch("stick");.

#strong[Up and down] it hops, one whole lane at a time. And here comes a problem. You push the joystick up for a moment. For you it is short, but for the program it is ten frames. Ten frames would be ten hops, and the catcher would shoot up to the top.

== Waiting between hops

#keep[So the catcher must rest after each hop. #raw("g_hop_wait") is set to 12, and goes down by 1 in each frame. Only when it is 0, the next hop is allowed.]

- A short push is one hop.
- If you hold the joystick, there are nearly five hops in a second. A good speed for a game.

You know this pattern: a counter that goes down in each frame. In #ch("digits") it changed a digit, in #ch("title") it let the button sleep. Now it is the rest after a hop.

== The program

#whole-code("0x0020_catcher")

== How it works

#keep[#strong[Legs.] Look at the last line of #raw("Walk"):]

#plain-text(("g_catcher_art = ART_CATCHER + (g_catcher_x & 4) * 2;",))

#raw("g_catcher_x & 4") is 0 for four columns, then 4 for the next four. Times 2 it is 0 or 8, and 8 further is the second pose. So the legs move when the catcher moves, and they stand still when it stands. No counter and no #raw("if");.

#strong[Why the edges are at 4 and 148.] The catcher is 8 pixels wide. 160 - 8 = 152 would be the last column. A few pixels before that it looks better, and there is less room to hide.

#strong[Where nobody can go.] Up is only possible if the lane is not 0. Down is only possible if it is not the ground. If you forget this, 0 - 1 becomes lane 255, which does not exist.

== Run it

#terminal("> .\\book\\build_chapter.ps1 32 -Run")

Hop up to the top and down again. Walk against both edges. Nothing can hurt you yet: you go right through the rocks. Next week that is over.

#large-shots("ch32", [On the ground, with three lives.], [Up in the fourth lane, between the rocks.], [Nearly at the top. Nothing can hurt you yet.])

== Break it on purpose

In #raw("HopTo"), remove the line #raw("g_hop_wait = HOP_TIME;");.

=== What happened

A short push, and the catcher is at the top. It has hopped seven times in seven frames, a tenth of a second. You cannot stop in the middle any more.

== Hack it

A tired catcher rests longer. 12 is #raw("0C"), 40 is #raw("28"):

#hack(61973, ("$F215  A9 0C     lda #$0c",), ("$F215  A9 28     lda #$28",), "> .\\book\\build_chapter.ps1 32 -At 0x215 -Old \"A9 0C\" -New \"A9 28\" -Run")

#every-step("0x0020_catcher")

== What you learned

- A held joystick is seen in every frame.
- A waiting time turns it into single hops.
- One bit of the column chooses the pose of the legs.
- Check the edge before you move.

#your-turn

#task[Hops in a second][
How many hops are there in one second if #raw("HOP_TIME") is 20?
]

#task[Running shoes][
Let the catcher walk two pixels in a frame. Then think: why must both edges be even numbers now?
]

#task[A longer step][
The legs move every four columns. How do you change the line so that they move every eight columns?
]

== Review

+ Why does the catcher rest after a hop?
+ Which value does #raw("g_hop_wait") have when a hop is allowed?
+ What happens if lane 0 is not checked?
+ Why do the legs stand still when the catcher stands still?
