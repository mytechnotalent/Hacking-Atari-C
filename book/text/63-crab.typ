// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("crab", "Left, right, left, right, ouch", (
  [make an enemy walk back and forth],
  [check if it touches the keeper],
  [give the enemy and the items their turns on the sprite],
  [animate a picture without a second picture],
))

#shots("ch63", [The crab on the Pier.], [It walks from one side to the other.], [And back. Wait for the right moment, and pass it.])

== The smallest brain in the world

What does an enemy need? A place, and a rule for what it does next. The crab has two boxes: #raw("g_x") for the column, and #raw("g_left") for the direction.

#listing("0x003f_crab/crab.c", from: 42, to: 52)

At the left end it turns to the right. At the right end it turns to the left. In between it keeps its direction. That is the whole brain.

It is enough! The player sees an animal that guards its place. Good enemies in games are often very simple. The player only has to #strong[understand] them after a while. Then it is fair, and it is fun to beat them.

== Did it pinch you?

#listing("0x003f_crab/crab.c", from: 58, to: 66)

It is the touch check again, but with two differences.

First, the crab is drawn with double width, so it is 16 pixels wide and 8 high. The keeper is 8 wide. So the numbers for left and right are different from those for up and down.

Second, the area is #strong[smaller] than the picture. The crab and the keeper would already touch at a distance of 7 pixels, but the crab pinches only at 5. This area is called the #word[hit box];. If it is a little too small, the player thinks: that was close! If it is a little too big, the player thinks: that is unfair!

#box-of("Remember", blue)[
When in doubt, decide for the player.
]

== What happens then

#listing("0x003f_crab/crab.c", from: 68, to: 77)

The keeper goes back to the Rocks, and there is a sound. You keep the item in your hand. Losing two seconds is enough of a punishment.

#raw("KeeperInit") was written in #ch("kernel") for the start of the game, and now it does this job as well. Small functions that do one thing can be used again.

== Who gets the sprite?

Now items #strong[and] the crab want the second sprite:

#listing("0x003f_crab/item.c", from: 203, to: 210)

In every second frame it is the turn of the enemy. In the other frames an item is shown. If there is no item in the room, the enemy gets these frames, too, and then it does not flicker at all. If there is no enemy, the items have the sprite for themselves.

#raw("g_enemy_turn = !g_enemy_turn;") makes 0 to 1 and 1 to 0. It is the shortest way to say "every second time".

#raw("if (ShowNextItem() || ShowEnemy()) return;") looks like a question, but it does something, too. First it tries to show an item. Only if there was none, it tries the enemy. This works because #raw("||") stops at the first yes.

== Legs that move

#listing("0x003f_crab/crab.c", from: 79, to: 87)

The last line is a little joke of programmers. Bit 3 of #raw("refp1") mirrors the sprite. The program simply writes the #strong[column] of the crab into it. Bit 3 of a number that counts up changes every 8 steps. So every 8 pixels the picture is mirrored. The crab is nearly the same on both sides, only the legs are different. It looks as if it walks!

One line, no second picture, no counter.

== The program

#whole-code("0x003f_crab")

== Run it

#terminal("> .\\book\\build_chapter.ps1 63 -Run")

Walk to the Pier, watch the crab for a moment, and then pass it.

#large-shots("ch63", [The crab on the Pier.], [It walks from one side to the other.], [And back. Wait for the right moment, and pass it.])

== Break it on purpose

In #raw("Walk"), write #raw("==") instead of #raw("<=") in the first question. Start the game, and go to the Pier.

=== What happened

Nothing! At the start #raw("g_x") is 0, and #raw("g_left") is 0, too. So on your first visit the crab walks in from the left edge of the screen, until it is at its normal place. The game does this with #raw("<=") and with #raw("==");.

But the #raw("==") works only by luck. Imagine that #raw("g_left") begins with 1. With #raw("=="), the crab steps from 0 to 255, which is outside of the picture. It comes back at the right edge, and walks through the wall. With #raw("<="), it always turns to the right. The comment above the line says so: #emph[Also brings it back from 0 at the start of the game];. Without this comment somebody would clean up the line one day, and nobody would notice the danger.

#box-of("Remember", blue)[
A comment should not say #strong[what] a line does. You can read that. It should say #strong[why];.
]

== Hack it

The crab is twice as wide as a normal sprite, because of #raw("25");. With #raw("27") it is four times as wide:

#hack(61516, ("$F04C  A9 25     lda #$25",), ("$F04C  A9 27     lda #$27",), "> .\\book\\build_chapter.ps1 63 -At 0x04C -Old \"A9 25\" -New \"A9 27\" -Run")

What a monster! But walk into its right half: nothing happens. The hit box is still the old one. The picture and the rules are two different things.

#every-step("0x003f_crab")

== What you learned

- An enemy is a place and a rule.
- The hit box should be a bit smaller than the picture.
- Turns can be shared between items and enemies with a box that switches between 0 and 1.
- One bit of a counter can animate a picture.
- Good comments say why.

#your-turn

#task[Timing][
How many seconds does the crab need from #raw("MIN_X") to #raw("MAX_X")?
]

#task[The hit box][
The crab is at column 60. Which columns of the keeper are dangerous, if the row fits? Use the numbers #raw("PINCH_LEFT") and #raw("PINCH_WIDTH");.
]

#task[A faster crab][
What happens if you add 2 to #raw("g_x") in each step? Think of the question #raw("g_x == MAX_X") when #raw("MAX_X") is 104. And what if it was 105?
]

#task[A thief][
The crab should also steal what you carry: you go back to the start with empty hands.
]

== Review

+ Which two boxes describe the crab?
+ Why is the hit box smaller than the picture?
+ When does the crab not flicker?
+ What does #raw("x = !x") do?
+ What should a comment say?
