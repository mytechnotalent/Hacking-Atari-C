// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("chase", "Clever is only: which way is longer?", (
  [find the direction to a target],
  [sort four ways, the best one first],
  [explain why a hunter needs some chance],
  [catch the runner and go on after that],
))

#shots("ch40", [It has seen you, and it comes nearer.], [Caught! One life is gone.], [The last life is gone.])

Now it becomes serious. The guard knows where you are.

== The idea

You stand on a field, and a friend calls. How do you get there, if you may only go up, down, left and right? You look: is the friend #strong[further] to the side, or further up or down? You begin with the longer way.

#keep[The guard does just that at each cell:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [], [#strong[Example]], [To the side], [You are 40 columns to the right], [Up or down], [You are 16 rows above], [Best way], [Right, because 40 is more than 16], [Second way], [Up], [Third way], [Down, the opposite of the second], [Last way], [Left, the opposite of the first])

This list is in #raw("g_sorted");. The guard takes the first way that is open and does not lead back. That is all. Four lines of thinking, and it feels as if somebody was hunting you.

== Not too clever

There is a trap. Imagine you stand still behind a wall. The guard takes the best way, then the next one, and so on, and it can happen that it runs in the #strong[same circle] forever. It never reaches you.

So we give it a little madness. At one corner of eight, it reads its list from the end, and does the opposite. Then it leaves the circle. And you can never be quite sure what it does.

== The program

#whole-code("0x0028_chase")

== How it works

#strong[Sorting without a sort.] #raw("is_updown") is 0 or 1. It says at which place of the list the way up or down belongs. #raw("is_updown ^ 1") is the other place. So there are only four lines, and no #raw("if");.

#strong[Backwards with ^ 3.] Take 0, 1, 2, 3 and flip both bits: 3, 2, 1, 0. The guard reads the list from its end, with the same code.

#strong[Caught.] You know this from #ch("star-hits");. #raw("RunnerCatch") takes a life and sets #raw("g_caught") to 90. For a second and a half you see the runner fall. Then all go back to their places.

#strong[Aim and way are separate.] #raw("TakeAim") only says #strong[where] the guard wants to go. The rest finds the way. Next week, this will be worth its weight in gold.

== Run it

#terminal("> .\\book\\build_chapter.ps1 40 -Run")

Stand still and count the seconds. Then try to trick the guard: through the tunnel, and around a pillar.

#large-shots("ch40", [It has seen you, and it comes nearer.], [Caught! One life is gone.], [The last life is gone.])

== Break it on purpose

In #raw("StartRunner") in #raw("main.c"), remove the line #raw("GuardInit();").

=== What happened

After a moment, everything stands still. The guard has no start, so it is in cell 0 of line 0, in the middle of the wall. No way is open there. The loop in #raw("FindWay") searches and searches, and the main loop never gets its turn again. On a television, the picture would be gone.

You see a #strong[frozen] program, and not a message. When that happens, ask yourself: which loop never ends?

== Hack it

You will need more lives. #raw("03") becomes #raw("09"):

#hack(63282, ("$F732  A9 03     lda #$03",), ("$F732  A9 09     lda #$09",), "> .\\book\\build_chapter.ps1 40 -At 0x732 -Old \"A9 03\" -New \"A9 09\" -Run")

#every-step("0x0028_chase")

== What you learned

- A hunter takes the longer way first.
- A sorted list says what to try next.
- A little chance breaks endless circles.
- The aim and the way to it are two separate things.

#your-turn

#task[Think like a guard][
The guard is at column 80, row 40. You are at column 72, row 8. Which way is the best one, and which one is the second?
]

#task[A shy guard][
Let the guard run #strong[away] from you most of the time. One sign is enough. Where?
]

#task[A bigger surprise][
What changes if #raw("SURPRISE") is 1 and not 7?
]

== Review

+ Which way does the guard try first?
+ Why does it do something odd now and then?
+ What does #raw("^ 3") do with the numbers 0 to 3?
+ Why is #raw("while") in #raw("FindWay") safe?
