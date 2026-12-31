// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("shots", "The horn against the eel", (
  [fire a shot and let it fly],
  [use one function for two shots],
  [count the hits of an enemy],
  [give the player clear signs after a hit],
))

#shots("ch65", [The blast of the foghorn flies to the right.], [A hit! The eel flashes white.], [This time the eel was faster. You are back at the start, and you still have the horn.])

== A shot is a small thing

A shot has a column, a row and a direction. There are two of them, so each table has two places. Shot 0 is the blast of the keeper, and shot 1 is the spit of the eel.

A shot that does not exist has the row 200. That is below the screen, so the kernel never draws it. And the program can ask: is there a shot?

#listing("0x0041_shots/shot.c", from: 42, to: 56)

The first question makes sure that each one has only #strong[one] shot in the air. That is not only for the TIA. It is a rule of the game: if you miss, you must wait. So aiming is worth it.

== Flying

#listing("0x0041_shots/shot.c", from: 62, to: 72)

One function flies both shots. The index says which one.

At the left edge the column wraps around: 1 - 3 is 254. At the right edge it becomes bigger than 156. One question, both edges. By now you can do this in your sleep.

== A hit!

#listing("0x0041_shots/shot.c", from: 77, to: 87)

The first line needs no reach: #raw("gap") is the shot row minus the eel row. If the shot is higher than the eel, the number is below 0, wraps around, and is too big.

#listing("0x0041_shots/eel.c", from: 163, to: 171)

#raw("if (--g_eel_health)") does two things in one line: subtract 1, then ask if something is left. If yes, the eel is only hurt. If not, it is gone, and the lair opens by itself: the gate has asked for #raw("g_eel_health") since #ch("gates");. Now the stub is replaced by the real thing, and #raw("gate.c") did not have to change.

== Show what happened

#keep[A hit should feel like a hit. The game gives four signs at the same time:]

+ a sound
+ the eel flashes white for 24 frames
+ it swims #strong[away] from you for this time
+ the blast disappears

#listing("0x0041_shots/eel.c", from: 94, to: 96)

#raw("SwimSideways") gets another goal: the far edge. Without the recoil the eel would swim right into the next shot, and also into you.

== The eel shoots back

#listing("0x0041_shots/eel.c", from: 151, to: 155)

#raw("!(g_time & SPIT_WAIT)") is true once in 32 frames, about twice in a second. And the eel must look at the keeper. The spit is stopped by rocks, but your blast is not:

#listing("0x0041_shots/shot.c", from: 94, to: 111)

Is this fair? It is good for the player, and that is the rule. And look what we get for free: #raw("RoomIsWall") was written for the feet of the keeper, and now it works for a shot, too.

== The button has a third job

#listing("0x0041_shots/item.c", from: 112, to: 131)

In the Grotto the horn blows, and it is not dropped. But when the eel is dead, the same button drops it again, because you need your hand for the key. The player never has to think about it.

== The program

#whole-code("0x0041_shots")

== Run it

#terminal("> .\\book\\build_chapter.ps1 65 -Run")

Take the foghorn from the Cave to the Grotto. Three hits, and the way to the Wreck is open.

#large-shots("ch65", [The blast of the foghorn flies to the right.], [A hit! The eel flashes white.], [This time the eel was faster. You are back at the start, and you still have the horn.])

== Break it on purpose

Write 12 instead of 3 for #raw("SPEED");. The shots are very fast now. Is there a speed at which they fly #strong[through] the eel?

=== What happened

At 12 it still works. The eel is 16 pixels wide, and the hit area is 19. A shot moves 12 pixels, so it cannot jump over it. But at 20 or more it can: in one frame the shot is before the eel, in the next one it is behind it, and nobody has seen it in between.

This bug is called #word[tunneling];. It exists in big games with 3D graphics, too. Sometimes a player falls through the floor. Now you know why.

== Hack it

The eel has three lives. Take two away:

#hack(61612, ("$F0AC  A9 03     lda #$03",), ("$F0AC  A9 01     lda #$01",), "> .\\book\\build_chapter.ps1 65 -At 0x0AC -Old \"A9 03\" -New \"A9 01\" -Run")

One hit, and it is gone. And if you want a hard game, write #raw("09");.

#every-step("0x0041_shots")

== What you learned

- A shot is a place and a direction, and a row of 200 means #emph[no shot];.
- One function with an index can serve two shots.
- #raw("--health") with an #raw("if") counts the hits.
- Several signs together make a hit feel good.
- What is too fast can jump over things.

#your-turn

#task[How long?][
The shot starts at column 24. After how many frames does it reach the eel, if the eel is at column 72? The hit begins 3 pixels before it.
]

#task[Who is protected?][
The keeper stands behind a rock. The eel spits, and the keeper blows the horn. What happens to both shots?
]

#task[Count the frames][
#raw("g_time") is a byte. How many times does the eel spit until #raw("g_time") wraps around?
]

#task[A tough eel][
The eel should take five hits. To be fair, both shots become a little faster.
]

== Review

+ How does the program say that there is no shot?
+ Why has each side only one shot?
+ What does #raw("if (--g_eel_health)") do?
+ Which four signs follow after a hit?
+ What is tunneling?
