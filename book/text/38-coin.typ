// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("coin", "Try a place, and if it is no good, try again", (
  [use a missile of the TIA as a coin],
  [find a random place that is open],
  [spread work over two frames],
  [finish a level when everything is collected],
))

#shots("ch38", [The small square is a coin.], [Taken: ten points. The next coin lies somewhere else.], [The wide one is the diamond, the last coin of a level.])

Running alone gets boring. You need something to run #strong[for];.

== A small thing

Both sprites are taken: one for the runner, one for the guard who comes next week. But the TIA has three more objects: two #word[missile]s and a ball. A missile is only a square, one to eight pixels wide. For a coin, that is all we need.

Missile 0 always has the color of sprite 0. So the coin is as yellow as the runner.

== Where should it lie?

#keep[Somewhere by chance, but not in a wall. How do you find a random open cell? You guess:]

+ Roll a cell.
+ Is it open? Good, put the coin there.
+ If not, try again in the next turn.

Most guesses are good after one or two tries. The player does not notice.

There is a danger in this. Never write #raw("while") around it! If you have bad luck, it could take ten tries, and the frame would be too long. So #raw("CoinUpdate") makes only #strong[one] try, and goes on in a later frame.

== The program

#whole-code("0x0026_coin")

== How it works

#strong[The roll.] #raw("Random() & 0x78") keeps four bits: 0, 8, 16 and so on up to 120. This is always a multiple of 8, so always exactly a cell. For the rows, 88 and more is too low, so this guess is thrown away.

#strong[The other half.] The columns up to 120 do not reach the right edge. So half of the time, #raw("PutCoin") mirrors the place to the other side. The maze is a mirror, so it is open there, too.

#strong[Taking turns.] The dark lines at the top are short: sound, score, joystick, coin, and placing everything. All of it does not fit. So #raw("TakeTurns") does the score in the odd frames, and the joystick and the coin in the even ones. Each of them still happens 30 times in a second. Nobody can see the difference.

#strong[Have you got it?] The TIA knows. #raw("cxm0p") tells us if missile 0 and sprite 0 have touched.

#strong[The last one is a diamond.] It is only a wider missile, and it gives 50 points in place of 10.

== Run it

#terminal("> .\\book\\build_chapter.ps1 38 -Run")

Collect all nine. After the diamond, it begins again.

#large-shots("ch38", [The small square is a coin.], [Taken: ten points. The next coin lies somewhere else.], [The wide one is the diamond, the last coin of a level.])

== Break it on purpose

In #raw("FindCell"), remove the first question: #raw("g_walk_y < MAZE_LINES * CELL &&");.

=== What happened

Sometimes there is no coin. You run through the whole maze, and nothing is there. It lies #strong[below] the maze, in a row that is never drawn, and nobody can ever get it. The game does not crash. It only never ends.

This is a mean mistake, because it happens only sometimes. A game with random numbers must be tested many times. Our robot has collected many ten thousand coins.

== Hack it

Nine coins are #raw("09");. One is enough, and it is the diamond at once:

#hack(61867, ("$F1AB  A9 09     lda #$09",), ("$F1AB  A9 01     lda #$01",), "> .\\book\\build_chapter.ps1 38 -At 0x1AB -Old \"A9 09\" -New \"A9 01\" -Run")

#every-step("0x0026_coin")

== What you learned

- A missile is a small square in the color of its sprite.
- Random places: guess, check, and try again later.
- Never repeat until you are lucky inside of one frame.
- Work that does not fit can take turns.

#your-turn

#task[How many points?][
How many points are in one level, with eight coins and a diamond?
]

#task[Rich vault][
Put 15 coins into a level, and give 25 points for each one.
]

#task[Always the same][
What would happen if #raw("Random") always gave the same number?
]

== Review

+ Which color does missile 0 have?
+ Why does #raw("CoinUpdate") try only one cell?
+ Which frames write the score?
+ How does the program notice that you have the coin?
