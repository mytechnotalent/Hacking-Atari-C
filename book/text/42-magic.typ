// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("magic", "Turn the game around", (
  [turn the rules around for some seconds],
  [let the guards run away],
  [warn the player before the time is over],
  [keep the rules for a touch in one place],
))

#shots("ch42", [Two guards are after you.], [The magic coin is taken. The guards are blue. Run after them!], [They turn white and blink: it is nearly over.])

A good game has a moment in which everything turns around. The hunted becomes the hunter. This week you build it.

== Fear is a number

#keep[Two coins in each level are magic: the fourth and the seventh. You can see it, because they change their size all the time. If you take one, #raw("g_fear") becomes 236. In each frame it goes down by 1. While it is not 0:]

- the guards are blue
- they run away from you
- if you touch one, it goes home, and you get 50 points

When it is 0, all is as before. #strong[One number changes four rules.] You do not have to tell anybody that the fear is over. All who want to know look at #raw("g_fear");.

== Running away for free

#keep[How does a guard run away? You already have the code. #raw("IsOdd") said now and then: do the opposite of what you want. The opposite of #emph[go to the runner] is #emph[go away from the runner];. So:]

#plain-text(("return g_fear || !(Random() & SURPRISE);",))

Two signs more, and the guards are afraid. This is why it is worth taking care when you build small functions.

== Play fair

Imagine you are right behind a guard, and suddenly it turns red. That would be mean. So for the last second the guards blink white. This tells the player: be careful, it is nearly over.

== The program

#whole-code("0x002a_magic")

== How it works

#strong[Who decides about a touch?] #raw("main.c") only asks: #raw("GuardTouch()"). This function knows the rules. With fear, it sends the guard home and says 0: nobody is caught. Without fear, it says 1.

#strong[Which guard was it?] The one that was just drawn. Its number is still in #raw("g_guard");. So #raw("GoHome") sends the right one home, without searching.

#strong[The question with &&.] #raw("(touched) && GuardTouch()") is read from left to right. If nobody has touched, the function is not called at all. You learned this in #ch("logic");.

== Run it

#terminal("> .\\book\\build_chapter.ps1 42 -Run")

Wait near the magic coin until both guards are close. Then take it. Good players get 100 points in this way.

#large-shots("ch42", [Two guards are after you.], [The magic coin is taken. The guards are blue. Run after them!], [They turn white and blink: it is nearly over.])

== Break it on purpose

In #raw("GuardTouch"), remove the line #raw("GoHome();").

=== What happened

A machine for points! The guard stays where it is, so it touches you again in its next frame, and again. Each time you get 50 points, 30 times in a second, and more and more lives. And the fear does not even end, because the whole game stands still for a frame after each touch, and so does the counter.

Players love to find such mistakes. A game with this mistake has no real best score any more.

== Hack it

#raw("50") are the points for a guard. Take 99:

#hack(62354, ("$F392  A9 50     lda #$50",), ("$F392  A9 99     lda #$99",), "> .\\book\\build_chapter.ps1 42 -At 0x392 -Old \"A9 50\" -New \"A9 99\" -Run")

#every-step("0x002a_magic")

== What you learned

- A counter can change the rules for some time.
- The opposite of hunting is running away.
- Warn the player before something ends.
- The rules for a touch belong into one function.

#your-turn

#task[How long?][
How many seconds do 236 frames last? And the blinking, 60 frames?
]

#task[All magic][
Make every coin magic, only the diamond is not.
]

#task[A brave guard][
How could you make only the pink guard brave, so that it is never afraid?
]

== Review

+ What does #raw("g_fear") count?
+ How do the guards run away?
+ Why do they blink at the end?
+ How does the program know which guard you have touched?
