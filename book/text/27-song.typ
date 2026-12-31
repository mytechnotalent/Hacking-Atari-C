// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("song", "Two tables make music", (
  [write a melody as numbers],
  [say what a beat is],
  [explain what the end mark is for],
  [play a song and an effect at the same time],
))

#shot("ch27.png", width: 70%)[Press the button and listen.]

A title screen without music? Not in our games. This week you give the Atari a second voice, and it plays a song.

== A melody is a list

A note has a pitch and a length. So a song is two tables: #raw("g_notes") has the pitch of each note, and #raw("g_beats") has its length.

The length is counted in #word[beats];. One beat is 7 frames. A note with 2 beats takes 14 frames, about a quarter of a second. If you change #raw("BEAT"), the whole song gets faster or slower, and you do not have to touch the tables.

#keep[Two numbers in the table are not notes:]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Name]], [#strong[Number]], [#strong[Meaning]], [#raw("PAUSE")], [32], [No tone. The pitch ends at 31, so 32 is free], [#raw("SONG_END")], [255], [Here the song is over])

Such a number is called an #word[end mark];. The program does not have to know how long the song is. It just reads until it finds the mark.

== Two songs in one table

The title song begins at place 0, and the sad song begins at place 17. You start a song with the place of its first note: #raw("SoundSong(SONG_OVER)"). It is the same idea as with the words in #ch("text");.

== The program

#whole-code("0x001b_song")

== How it works

#raw("g_note_left") counts the frames of the note. When it is 0, #raw("NextNote") takes the next one.

Look at its first line: #raw("TIA.audv1 = 0;");. For one frame the voice is silent. Without this short gap, two equal notes would sound like one long one. A person who plays the flute does the same with the tongue.

The multiplication in #raw("g_beats[g_note] * BEAT") is slow. But it only happens once for each note, not in each frame. So we allow it.

And the effects? They use the #strong[other] voice. Press the button: the sound of a star and the first note come at the same time, and they do not disturb each other.

== Run it

#terminal("> .\\book\\build_chapter.ps1 27 -Run")

The first press plays the title song. The next one plays the sad song, and then they take turns.

#shot("ch27.png", width: 80%)[Press the button and listen.]

== Break it on purpose

Remove the first #raw("SONG_END") in the table, and the 0 at the same place in #raw("g_beats");.

=== What happened

The happy song goes right on into the sad one. There is nothing between them any more. And the other song begins one note too late, because everything behind the missing mark has moved by one place. An end mark is small, but a lot depends on it.

== Hack it

Play the song twice as fast. The beat is not a box in the RAM. It is part of the multiplication. So change the tables: the first four notes have the lengths 2, 2, 2 and 3:

#hack(62551, ("$F457  02 02 02 03",), ("$F457  01 01 01 01",), "> .\\book\\build_chapter.ps1 27 -At 0x457 -Old \"02 02 02 03\" -New \"01 01 01 01\" -Run")

Only the beginning is fast. For the whole song you would have to change all of them.

#every-step("0x001b_song")

== What you learned

- A song is a table of pitches and a table of lengths.
- A beat is the shortest time of the song.
- An end mark tells the program where to stop.
- A short gap separates two notes.
- One voice can play music while the other one makes effects.

#your-turn

#task[How long?][
How many frames does the title song take, if you count all its beats? The lengths are 2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2 and 6.
]

#task[Slow motion][
Play both songs at half the speed.
]

#task[Your own song][
Write a melody with at most 16 notes. You find the pitches by trying. Small steps in the table sound best.
]

== Review

+ What are the two tables of a song?
+ Why is 32 a good number for a pause?
+ Why is there a gap of one frame between two notes?
+ Which voice plays the song?
