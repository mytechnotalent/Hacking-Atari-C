// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("star-hits", "The chip sees every touch", (
  [ask the TIA if two sprites touch],
  [decide what a touch means],
  [show a hit before the game goes on],
  [lead the player from the title to the end and back],
))

#shots("ch33", [Ready to hop.], [A star is caught: ten points.], [A rock! One life is gone.], [The end, with your score.])

This is the week in which your program becomes a #strong[game];. A game needs something to win and something to lose.

== Who touches whom?

How do you find out if the catcher touches a star? You could compare columns. But the TIA can do it better. While it draws, it notices each pixel in which two objects are at the same place. Then it sets a bit and keeps it. This is called a #word[collision];.

#keep[We need the bit #raw("0x80") of #raw("cxppmm"): sprite 0 touches sprite 1.]

- It is exact to the pixel. If a rock flies through the gap between the legs, that is no touch.
- It costs hardly any time.
- The bit #strong[stays] until somebody clears it. The kernel does this before each picture, with #raw("sta CXCLR");.

== What does it mean?

#keep[The TIA only says: they touch. It does not know what a star is. But we know in which lane the catcher is, and what flies there:]

#plain-text(("g_lane_kinds[g_catcher_lane] == KIND_STAR",))

If it is a star, there are points. If not, it was a rock.

== The program

#whole-code("0x0021_hits")

== How it works

#strong[A star is caught.] #raw("LanesTakeStar") puts rocks in its place, 48 pixels away, so that you are not hit at once. There are 10 points for a star, and 50 for the last one.

#strong[A rock hits.] One life is gone, and #raw("g_hit") becomes 80. While it is not 0, only the hit catcher is shown, and all the rest stands still. After that the catcher starts again on the ground.

#keep[#strong[What comes first?] #raw("Play") asks in this order:]

+ Is the catcher hit? Then show it.
+ Are there stars left? Then go on.
+ No star left? Then start the next level.

#strong[The end.] #raw("PlayGame") runs as long as there are lives, #strong[or] as long as the hit is shown. Without the second part, the game would end in the same moment, and you would never see your last crash.

#strong[The way through the game.] #raw("main") is only a circle now: title, game, end, title.

#strong[One more life.] #raw("AddHundred") in #raw("score.c") notices when the last digit of the hundreds becomes 0. That is after each 1,000 points.

== Run it

#terminal("> .\\book\\build_chapter.ps1 33 -Run")

Catch all three stars. Then lose all three lives, and look at your score.

#large-shots("ch33", [Ready to hop.], [A star is caught: ten points.], [A rock! One life is gone.], [The end, with your score.])

== Break it on purpose

In #raw("kernel.s"), remove the line #raw("sta CXCLR");.

=== What happened

At first, all goes well. Then you touch something for the first time, and the TIA sets its bit. It is never cleared again. After the crash you stand on the ground, far away from every rock, and you crash again. And again. After four seconds all three lives are gone, from one single touch.

A bit that a chip keeps for you must be cleared by you, too.

== Hack it

This is the most famous hack of all: #strong[lives without end];. The line #raw("--g_lives;") became #raw("CE") and an address: #emph[take 1 away from the number at this place];. #raw("AD") means: #emph[only look at it];. One byte is enough:

#hack(61926, ("$F1E6  CE DB 00  dec $00db",), ("$F1E6  AD DB 00  lda $00db",), "> .\\book\\build_chapter.ps1 33 -At 0x1E6 -Old \"CE\" -New \"AD\" -Run")

You crash, and you still have three lives. Cheat cartridges for old consoles worked just like this. They changed a few bytes on the way from the cartridge to the chip.

#every-step("0x0021_hits")

== What you learned

- The TIA sees if two objects touch, exactly to the pixel.
- The bit stays until the program clears it.
- What a touch means, the program must decide.
- A small break after a hit makes it clear what happened.

#your-turn

#task[Points][
How many points do you get for one whole level with three stars?
]

#task[A rich catcher][
Give 25 points for a star and 99 for the last one. Begin with five lives.
]

#task[Only near][
What would be worse if you compared the columns, and did not ask the TIA?
]

== Review

+ When does the TIA set the collision bit?
+ Who clears it, and when?
+ How does the program know if it was a star or a rock?
+ Why does #raw("PlayGame") also look at #raw("g_hit")?
