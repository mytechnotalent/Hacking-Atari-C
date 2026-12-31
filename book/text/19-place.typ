// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("place", "Say \"here\" at the right moment", (
  [explain why a sprite is placed with time],
  [say what the rough and the fine move are],
  [call a function that is written in assembly],
  [move a sprite across the screen],
))

#shots("ch19", [The face starts at the left.], [One pixel further in each frame.], [Almost at the right edge. Then it begins again.])

You want to put a hero to column 80. But the TIA has no such register. This week you learn how to do it, and your sprite starts to walk.

== Say "here"

#raw("RESP0") means: the sprite is #emph[here], where the beam is now. So you must wait until the beam is at the right column, and then say it. It is like a person who paints a line on a wall from a moving train. The train does not stop.

While the 6507 does one cycle, the beam moves 3 pixels. The smallest loop takes 5 cycles for a round. That is 15 pixels. So with a loop alone, the sprite could only stand at every 15th column.

== Rough and fine

For the rest there is a second register. #raw("HMP0") holds a #strong[fine move], from 8 pixels to the right up to 7 to the left. When you write to #raw("HMOVE"), all fine moves happen at once.

So we need to divide the column by 15. The number of the rounds is the rough place, and the rest is the fine move. And here comes a beautiful idea: the loop that #strong[divides] is the same loop that #strong[waits];. It takes away 15 in each round, and each round takes just as long as the beam needs for 15 pixels.

C is too slow and not exact enough for this. We need to know every single cycle. So this is your first piece of assembly. You do not have to be able to write it. Read it once, slowly, and then use it as a tool: #raw("PlaceFirst(80);")

== The program

#whole-code("0x0013_place")

== How it works

The function takes three lines of the TV. So we call it in the vertical blank, where nobody sees it.

#raw("Move") adds 1 to the column in each frame. 60 pixels in a second! At column 152 the sprite touches the right edge, because the line has 160 pixels, and the sprite is 8 wide. Then it starts again at 0.

You have seen this pattern now: #strong[change a number while the screen is dark, and then draw again.] All movement in all games is this.

== Run it

#terminal("> .\\book\\build_chapter.ps1 19 -Run")

#large-shots("ch19", [The face starts at the left.], [One pixel further in each frame.], [Almost at the right edge. Then it begins again.])

== Look inside

Start it with #raw("-Step"), and type #raw("frame #10") a few times. Each time #raw("g_x") grows by 10, and the face makes a jump.

== Break it on purpose

Write 250 in place of 152 for #raw("EDGE_RIGHT");.

=== What happened

The sprite leaves the screen at the right, and comes back at the left. That still looks nice. But for the numbers above 159 there is no column. The loop in #raw("PlaceSprite") takes too long, and the beam is already in the next line. So the sprite lands somewhere else. No message tells you, because it all happens in the dark part, and the timer hides the lost line. The function promises to work for 0 to 152. If you give it something else, it promises nothing.

== Hack it

The face walks one pixel in each frame, because of the step #raw("EE"), #raw("inc");. Turn it into #raw("CE"), #raw("dec");. The face walks backwards:

#hack(61653, ("$F0D5  EE 9B 00  inc $009b",), ("$F0D5  CE 9B 00  dec $009b",), "> .\\book\\build_chapter.ps1 19 -At 0x0D5 -Old \"EE\" -New \"CE\" -Run")

At column 0 it jumps to 255, and that is more than 152, so it goes to 0. Now it stands still in the corner forever. A hack often breaks something else!

#every-step("0x0013_place")

== What you learned

- A sprite is placed with time: say #emph[here] when the beam is there.
- One cycle is 3 pixels.
- A loop finds the rough place, and #raw("HMOVE") does the rest.
- C can call a function that is written in assembly.
- To move something, change its number once in each frame.

#your-turn

#task[How long?][
How many seconds does the face need from the left edge to the right one?
]

#task[There and back][
Let the face turn around at both edges. You need one more variable: the direction.
]

#task[In your head][
Column 80 is to be reached. How many rounds of 15 pixels are that, and how much is left?
]

== Review

+ How many pixels does the beam move in one cycle?
+ What does #raw("HMOVE") do?
+ Why is #raw("PlaceSprite") not written in C?
+ Why is the largest column 152 and not 159?
