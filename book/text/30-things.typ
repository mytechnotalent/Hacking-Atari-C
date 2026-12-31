// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("things", "One sprite, seven times in the same picture", (
  [show more things than the TIA has sprites],
  [keep one number for each lane in a table],
  [store seven answers in one byte],
  [spread long work over several frames],
))

#shots("ch30", [Seven things in the sky, and only one sprite.], [Another game, and other columns.], [And again. But the stars are always in the same three lanes.])

The TIA has two sprites. One is the catcher. So how can there be seven things in the sky?

== One sprite, seven times

The beam draws from top to bottom. When lane 0 is finished, the TIA does not need its star any more. So the kernel moves the same sprite to another column, gives it another picture and another color, and draws it again in lane 1. And so on, seven times.

It is like one actor who plays seven roles. As long as the actor is never needed twice #strong[at the same time], nobody notices. The rule of our game follows from this: in each lane there is only one kind of thing. Many games for the Atari have lanes, and now you know why.

== Tables for the lanes

#keep[Each lane needs two numbers:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Table]], [#strong[What it holds]], [#raw("g_lane_kinds")], [What is there: 0 nothing, 1 a star, 2 rocks], [#raw("g_lane_xs")], [In which column it is])

#raw("g_lane_kinds[3]") is the thing in lane 3, and #raw("g_lane_xs[3]") is its column. The kernel reads the same tables.

== Seven answers in one byte

#keep[Which lanes get a star? That is seven times yes or no, so seven bits:]

#plain-text(("0x2A = 0010 1010      bit 0 is the top lane", "       lanes 1, 3 and 5 have a star",))

#raw("LanesFill") looks at bit 0, and then shifts all bits one place to the right. So in the next round, the next bit is in front. And #raw("KIND_ROCK - (g_fill_set & 1)") is 2 - 1 = 1, a star, or 2 - 0 = 2, a rock. No #raw("if") is needed.

== The program

#whole-code("0x001e_things")

== How it works

#strong[A little in each frame.] To fill a lane takes some time, because #raw("Random") has to roll a new number. Seven lanes at once would be too long for the dark lines. So #raw("LanesFill") fills #strong[one] lane in each frame. After seven frames, about a tenth of a second, the sky is full. If you look closely, you see it happen, from top to bottom.

#strong[Two objects, one move.] At #raw("sta HMOVE"), all objects move by their fine move, the catcher, too. It has been moved already! So the kernel first writes to #raw("HMCLR");. This sets all fine moves to 0, and only the thing gets a new one.

#strong[The stars twinkle.] #raw("g_twinkle") is 0 or 8. It is added to the first row of the picture, so a second pose is drawn. The rocks turn in the same way.

== Run it

#terminal("> .\\book\\build_chapter.ps1 30 -Run")

Press F2 again and again. The columns are always new, but the stars are always in the same three lanes.

#large-shots("ch30", [Seven things in the sky, and only one sprite.], [Another game, and other columns.], [And again. But the stars are always in the same three lanes.])

== Break it on purpose

In #raw("kernel.s"), remove the line #raw("sta HMCLR") with the comment #raw("clear moves, or the catcher moves, too");.

=== What happened

The stars and the rocks are right, but the catcher stands much too far to the left: 40 pixels. It has kept its own fine move, 5 pixels to the left. In each lane it moves by it once more, and eight times 5 is 40.

The mistake shows up in the catcher, but it is in the code for the rocks. Remember this when you search: the place where you #strong[see] a mistake is often not the place where it #strong[is];.

== Hack it

Do you want only stars? #raw("2A") is the set of lanes. Set all seven bits:

#hack(61974, ("$F216  A9 2A     lda #$2a",), ("$F216  A9 7F     lda #$7f",), "> .\\book\\build_chapter.ps1 30 -At 0x216 -Old \"A9 2A\" -New \"A9 7F\" -Run")

#every-step("0x001e_things")

== What you learned

- One sprite can be used again in each lane.
- A table can hold one number for each lane.
- Seven answers fit into one byte.
- Long work is spread over several frames.

#your-turn

#task[Read the bits][
Which lanes get a star with #raw("0x41")?
]

#task[Two rocks each][
#raw("g_rock_size") goes to the TIA, into the register for copies that you know from #ch("banner");. Put two rocks into each lane, and only one star, in the top lane.
]

#task[Too many][
Why can there not be a star #strong[and] a rock in the same lane, with this kernel?
]

== Review

+ How many sprites does the TIA have?
+ How can seven things be on the screen?
+ Why does #raw("LanesFill") fill only one lane?
+ What does #raw("HMCLR") do?
