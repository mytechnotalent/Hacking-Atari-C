// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("eel", "It sees you. It comes closer.", (
  [make an enemy follow the player],
  [let it move at half speed or full speed],
  [switch between two pictures],
  [change the behavior with what the player carries],
))

#shots("ch64", [The Grotto. The eel comes straight at you.], [With the foghorn in the hand, it is careful and keeps away.], [It got you. You are back at the start.])

== Follow me

The crab does not know that you exist. The eel does. Following somebody is surprisingly easy:

#listing("0x0040_eel/eel.c", from: 61, to: 69)

#listing("0x0040_eel/eel.c", from: 75, to: 80)

If the goal is at the right, go one step to the right. If it is below, go one step down. Do this in each frame, and you follow anything.

The functions do not know anything about the keeper. They get a #strong[goal] as a parameter. That is clever, because next week the eel swims away from the keeper with the same function.

#listing("0x0040_eel/eel.c", from: 85, to: 88)

The eel is 16 pixels wide, so it must stop earlier than the keeper at the right side.

The eel does not ask for walls. It swims through rocks! It is an eel, and this is its home. This is good for the story, and it saves many cycles.

== Two speeds

An enemy that is as fast as you are, and never stops, is no fun. So the eel normally swims only in every second frame:

#listing("0x0040_eel/eel.c", from: 124, to: 128)

#raw("g_time & 1") is 1 in every second frame. The other part says: if you do #strong[not] carry the foghorn, and you are near, it swims in every frame.

So the player learns something without a word of text: with the horn in the hand, the eel is more careful. This is the way to beat it.

== Two pictures

#listing("0x0040_eel/eel.c", from: 156, to: 163)

#keep[The eel has two pictures, one after the other in the table. #raw("g_time & ART_SWITCH") is bit 3 of the time: it is 0 for 8 frames and 8 for the next 8 frames. The pictures are 8 bytes long. So the number is #strong[exactly] the distance to the second picture. No #raw("if") is needed.]

#align(center, dots(0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10))

#align(center, dots(0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00))

== Going home

#listing("0x0040_eel/eel.c", from: 141, to: 154)

While you are in another room, the eel is always put back to its home. So when you come in, it is at its place, far away from the door. This is rule 1 of a fair map: nobody is hit at once.

And if it catches you, it is healthy again:

#listing("0x0040_eel/eel.c", from: 134, to: 139)

== The program

#whole-code("0x0040_eel")

== Run it

#terminal("> .\\book\\build_chapter.ps1 64 -Run")

The Grotto is far away: Boathouse, Pier, Sluice, Cave, Grotto. This week you cannot win against the eel, and the way to the Wreck stays closed. Run around it, with the horn and without it. Feel the difference.

#large-shots("ch64", [The Grotto. The eel comes straight at you.], [With the foghorn in the hand, it is careful and keeps away.], [It got you. You are back at the start.])

== Break it on purpose

Write 1 instead of #raw("(g_time & 1)") in #raw("Swim");. Now try to escape.

=== What happened

The eel is always as fast as you. You can run, but it never falls back, and one mistake is the end. It is not more exciting. It is only annoying.

Games are full of such numbers: speeds, distances, times. You cannot work them out. You must #strong[play], change them, and play again. This is called #word[balancing], and in a real studio it takes months.

== Hack it

#raw("g_time & 1") lets the eel swim in every second frame. Make it #raw("& 0"), which is never true:

#hack(61923, ("$F1E3  29 01     and #$01",), ("$F1E3  29 00     and #$00",), "> .\\book\\build_chapter.ps1 64 -At 0x1E3 -Old \"29 01\" -New \"29 00\" -Run")

Now the eel sleeps until you come near without the horn. And with the horn in your hand it does not move at all.

#every-step("0x0040_eel")

== What you learned

- To follow something, go one step towards it in each frame.
- A function that gets its goal as a parameter can be used for more.
- A bit of the time makes something happen in every second frame.
- With two pictures and one bit you get an animation.
- Good numbers are found by playing.

#your-turn

#task[The first step][
The eel is at column 72 and row 64, the keeper at column 30 and row 50. Where is the eel after 10 frames, if the keeper stands still #strong[with] the foghorn?
]

#task[How near?][
#raw("NEAR_X") is 48. The eel is at 72. From which column to which column does it notice the keeper?
]

#task[Think about it][
The eel follows column and row at the same time. What does its way look like if the keeper is far to the left, but only a little higher?
]

#task[A shy eel][
While you carry the foghorn, the eel should be afraid. It swims to its home column and up to row 24, and waits there.
]

== Review

+ How does something follow the player?
+ What does #raw("g_time & 1") do?
+ How does the eel move its body?
+ Why does the eel go home when you leave the room?
+ How do you find good numbers for a game?
