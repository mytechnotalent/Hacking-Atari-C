// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("sound", "A beep is also just a number", (
  [name the three things that make a tone],
  [play a sound effect from a table],
  [let a sound fade out],
  [explain how the song player works],
))

#shots("ch61", [Before: the crank lies there.], [Picked up, with a rising sound.], [The foghorn in the Cave. You cannot see a sound, so listen.])

== Two voices

#keep[You know the two voices of the TIA from #ch("effects");. Here is the list once more. Each voice has three places:]

#table(columns: (auto, 1fr, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Place]], [#strong[What it does]], [#strong[Numbers]], [#raw("audc0")], [The type: a clean tone, a buzz, or noise], [0 to 15], [#raw("audf0")], [The pitch. A #strong[bigger] number sounds #strong[lower]], [0 to 31], [#raw("audv0")], [The volume], [0 to 15])

The second voice has the names #raw("audc1"), #raw("audf1") and #raw("audv1");. In our game voice 0 plays the effects, and voice 1 plays the song at the end.

You write a number once, and the tone goes on. It does not stop by itself. So the program must watch the time, frame by frame.

== A sound as four numbers

#listing("0x003d_sound/sound.c", from: 32, to: 42)

#keep[Each sound has an index, and four tables say how it goes:]

- the type
- the first pitch
- the #strong[slide]: this number is added to the pitch in every frame. So a tone falls, or it rises
- the length in frames

For a new sound you do not write a program. You add one number to each table. This is a big idea: #strong[the program stays, the data changes.] The whole room system works like this, too.

#listing("0x003d_sound/sound.c", from: 69, to: 74)

#raw("SoundPlay(SOUND_PICK_UP)") only fills some boxes and returns at once. The work is done a little at a time, in each frame:

#listing("0x003d_sound/sound.c", from: 103, to: 112)

The volume is the time that is left, but at most 15. So in the last 15 frames each sound gets quieter: 15, 14, 13... It fades out like a bell. One line, and it sounds much better.

Look at the slide of 255. The pitch is a byte, so + 255 is the same as - 1. The number gets smaller, and the tone rises.

== The song

#listing("0x003d_sound/sound.c", from: 85, to: 101)

A song is two tables: the pitch of each note and its length. #raw("g_beats") counts in #word[beats] of 8 frames. The player waits until the note is over, then it takes the next one from the table. When #raw("g_note") is #raw("SONG_NOTES"), the song is at its end.

One detail makes the difference between a computer and a musician: in the last frame of a note the volume goes to 0. Without this short gap, two equal notes would sound like one long one.

The song is not played this week. It waits for the end of the game.

#box-of("Look deeper", gray)[
Why does the song sound a little strange? The TIA can only divide its clock by whole numbers from 1 to 32. Many notes of a piano are not among them. Musicians for the Atari look for songs with notes that fit.
]

== Where to call it

The other parts of the game now say when something happens:

#listing("0x003d_sound/item.c", from: 106, to: 122)

And the main loop calls #raw("SoundUpdate") in each frame. That is all.

== The program

#whole-code("0x003d_sound")

== Run it

#terminal("> .\\book\\build_chapter.ps1 61 -Run")

Turn on your speakers. Pick up an item, and drop it. The first tone rises, the second one falls. People feel this without thinking: up is good, down is away.

#large-shots("ch61", [Before: the crank lies there.], [Picked up, with a rising sound.], [The foghorn in the Cave. You cannot see a sound, so listen.])

== Break it on purpose

In #raw("SoundUpdate"), remove the line #raw("--g_left;");. Pick up something.

=== What happened

The sound never ends. The pitch goes on sliding and wraps around, so it sounds like a crazy siren. The volume stays high, because it depends on the time that is left.

In a game nearly everything that starts must also end. For every beginning ask yourself: which line ends it?

== Hack it

Sound 5 is #emph[picked up], and sound 6 is #emph[dropped];. Their slides are #raw("FF"), which means -1, and #raw("01");. Swap them:

#hack(63712, ("$F8E0  FF 01",), ("$F8E0  01 FF",), "> .\\book\\build_chapter.ps1 61 -At 0x8E0 -Old \"FF 01\" -New \"01 FF\" -Run")

Listen: picking up now sounds sad, and dropping sounds happy. Two bytes change a feeling.

#every-step("0x003d_sound")

== What you learned

- A tone has a type, a pitch and a volume.
- The TIA goes on playing until you write a volume of 0.
- Effects are numbers in tables, and one small program plays them all.
- The time that is left makes a nice fade out.
- A song is a table of notes and a table of lengths.

#your-turn

#task[Read the tables][
How long is the sound of the gate (number 7) in frames? Is it rising or falling?
]

#task[How long is the song?][
Add the numbers of #raw("g_beats");. How many frames is that, and about how many seconds?
]

#task[Your own effect][
Change the four numbers of #raw("SOUND_DROP"), so that it sounds like something breaking. Type 8 is noise.
]

#task[Your own song][
Write a song with 15 notes that you know, or make one up. #raw("SoundInit") can start it at once, so that you hear it.
]

== Review

+ Which place sets the pitch of voice 1?
+ Does 5 or 25 sound higher?
+ What does a slide of 255 do?
+ Why is there a gap at the end of each note?
+ Why does #raw("SoundPlay") return at once and not wait for the end?
