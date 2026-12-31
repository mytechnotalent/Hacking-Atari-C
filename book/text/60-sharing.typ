// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("sharing", "Two things, one sprite, and your lazy eyes", (
  [explain why old games flicker],
  [let several things take turns],
  [write a loop that goes around in a circle],
  [hold an item in front of the keeper],
))

#shots("ch60", [The keeper holds the key.], [Turned around: the key changes the side, too.], [The key and the crank in one room. They share one sprite, and take turns.])

== Too few sprites

The TIA has two sprites. The keeper needs one. The other one must show #strong[everything] else: items on the floor, the item in the hand, the crab, the eel.

What if two items lie in the same room? The program of last week showed only the first one. The other was invisible, but you could pick it up. Not nice.

The solution of all Atari programmers: #strong[take turns];. Your two guards did it in #ch("two-guards"), and the bombs in #ch("bombs");. Now it is for any number of things. In one frame you see the first item, in the next frame the second. Each one is there 30 times in a second. Your eye is slow, and so is the glass of an old TV. You see both, but they flicker a little.

The ghosts in the Atari version of #emph[Pac-Man] are famous for this. There were four of them with one sprite.

== Whose turn is it?

#listing("0x003c_sharing/item.c", from: 155, to: 176)

#raw("g_shown") is the number of the item that was on the screen last. It is a #raw("static") variable of the file, so it keeps its number until the next frame. The function begins with the item #strong[after] it.

#raw("if (++g_shown >= ITEM_COUNT) g_shown = 0;") goes in a circle: 0, 1, 2, 3, 0, 1... First 1 is added, then the question is asked.

Why is there a second counter #raw("tries")? If no item is in the room, the circle would never end. After four tries every item was asked once, and the function gives up. It returns 0, and the caller hides the sprite:

#listing("0x003c_sharing/item.c", from: 183, to: 186)

#box-of("Watch out", red)[
Each loop on the Atari needs an end that is #strong[sure to come];. A loop that waits forever stops the picture, too.
]

== In front of the keeper

Until now the carried item lay on top of the keeper. Now the keeper holds it in the hand:

#listing("0x003c_sharing/item.c", from: 139, to: 149)

If the keeper looks to the left, the item is 8 pixels further to the left, and it is mirrored. Else it is 8 pixels to the right.

At the edge there is not enough room. Then the number is more than 152. And if it went below 0? It wraps around to a big number, so it is #strong[also] more than 152. One question is enough for both edges. You have seen this trick before.

== The program

#whole-code("0x003c_sharing")

== Run it

#terminal("> .\\book\\build_chapter.ps1 60 -Run")

Carry two items into one room, and watch them flicker. Then carry one and turn around.

#large-shots("ch60", [The keeper holds the key.], [Turned around: the key changes the side, too.], [The key and the crank in one room. They share one sprite, and take turns.])

== Break it on purpose

In #raw("ShowNextItem"), remove the line #raw("TIA.refp1 = 0;")

=== What happened

At first you see nothing wrong. Then you carry an item to the left, and drop it. It should lie there normally, but it stays mirrored, and all others are mirrored, too. The TIA keeps the last value #strong[forever], until somebody writes a new one.

The sprite is used by many. So everybody who uses it must set #strong[everything]: column, row, picture, color, width and mirror. Leave the kitchen as you would like to find it.

== Hack it

The thing in the hand is 8 pixels away from the keeper. Make it 20, #raw("14"):

#hack(61831, ("$F187  A9 08     lda #$08",), ("$F187  A9 14     lda #$14",), "> .\\book\\build_chapter.ps1 60 -At 0x187 -Old \"A9 08\" -New \"A9 14\" -Run")

If the keeper looks to the right, the thing floats in the air. To the left it is in the hand as before, because that is another line.

#every-step("0x003c_sharing")

== What you learned

- Several things can share a sprite by taking turns. It flickers a little.
- A counter that goes back to 0 walks in a circle.
- A second counter makes sure that the loop ends.
- The TIA keeps its values. If you share something, set all of it.

#your-turn

#task[How often?][
Three items lie in one room. How many times in a second is each one drawn?
]

#task[Follow the circle][
#raw("g_shown") is 2. The items 1 and 2 are in this room. Which one is shown in the next frame? Which numbers does #raw("g_shown") have on the way?
]

#task[Think about it][
Would it be better to draw the two items beside each other in the same frame? What would the kernel need for that?
]

#task[Slow motion][
Give each item 16 frames before it is the turn of the next one. Now you can see how it works, and you see why it must be fast.
]

== Review

+ Why do sprites flicker in old games?
+ Why must #raw("g_shown") keep its value between two frames?
+ What is #raw("tries") for?
+ Which bit mirrors the second sprite?
+ What is the danger if many parts of a program use the same sprite?
