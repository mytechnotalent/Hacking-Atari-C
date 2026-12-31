// Made by make_text.py from book/chapters. Do not edit.

#import "style.typ": *

#import "session.typ": solution

#part-of("hello")

#strong[1.] The TIA draws the rock and plays the tone. The 6507 adds. The RIOT remembers the points, because the RAM is in it, and it is connected to the joystick.

#strong[2.] The picture and the notes never change, so they go into the ROM. The column and the lives change, so they need RAM.

#strong[3.] #raw("F") is the biggest digit. The lowest bit of a color does nothing, so #raw("0x9E") and #raw("0x9F") look the same.

#solution("0x0001_hello/bright")

#keep[#strong[Review]]

+ A mistake in a program.
+ It turns the text of a program into steps for the chip.
+ 128.
+ In line 29, and maybe in the lines above it.

#part-of("steps")

#strong[1.] 7. Only the last number stays.

#strong[2.] Two lines are new. The box shows 5 at the end:

#solution("0x0002_steps/five")

#strong[3.] The second one. The first only repeats what the code says already. The second says what the number means.

#keep[#strong[Review]]

+ At #raw("main");.
+ This byte has just changed.
+ Behind the last line there is only garbage. The program must not run into it.
+ No. It only checks if each line is written in the right way.

#part-of("variables")

#keep[#strong[1.] After each line:]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Line]], [#strong[#raw("g_a")]], [#strong[#raw("g_b")]], [#raw("g_a = 5;")], [5], [0], [#raw("g_b = g_a;")], [5], [5], [#raw("g_a = 9;")], [9], [5], [#raw("g_a = g_b;")], [5], [5])

#strong[2.] The compiler puts it behind the other three, at #raw("$9D");.

#solution("0x0003_variables/keys")

#strong[3.] If you write #raw("g_coins = g_before;") first, the 10 is lost. You need a spare box, just as you need a third glass to swap the drinks of two glasses. The program takes the lives for it:

#solution("0x0003_variables/swap")

#keep[#strong[Review]]

+ A box in the RAM with a name.
+ One byte that is never below 0: a number from 0 to 255.
+ In math it says that two things are equal. In C it puts a number into a box.
+ It loads a number into the register A.

#part-of("bytes")

#keep[#strong[1.] The binary and the hex column belong together, because one digit is four bits.]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Decimal]], [#strong[Binary]], [#strong[Hex]], [12], [#raw("00001100")], [#raw("0x0C")], [195], [#raw("11000011")], [#raw("0xC3")], [100], [#raw("01100100")], [#raw("0x64")], [200], [#raw("11001000")], [#raw("0xC8")])

#strong[2.] Odd numbers have a 1 at the right end: the second and the third. Numbers from 128 on have a 1 at the left end: the second and the fourth.

#strong[3.] 100 is 6 times 16, plus 4. The debugger shows #raw("64");.

#solution("0x0004_bytes/hundred")

#keep[#strong[Review]]

+ 2 times 16, plus 10, is 42.
+ All eight bits are 1 then. For 256 you need a ninth one.
+ Two.
+ #raw("10"): one time 16, plus 0.

#part-of("math")

#strong[1.] 44, 255, 0 and 246.

#strong[2.] 100 + 25 - 60 - 1 is 64, and the debugger shows #raw("40");.

#solution("0x0005_math/shop")

#strong[3.] 11. From 250 to 256 are 6, and then 5 more.

#keep[#strong[Review]]

+ #raw("a = a + 1;")
+ 0.
+ The compiler works it out while it builds the program.
+ A note of the chip that a sum was too big for a byte.

#part-of("sizes")

#strong[1.] #raw("unsigned char") for the lives, #raw("signed char") for the temperature, #raw("unsigned int") for the points, and #raw("unsigned char") for the column.

#strong[2.] 1,000 is 3 times 256, plus 232. So #raw("E8") comes first, and then #raw("03");.

#strong[3.] 280 coins are 1 times 256, plus 24.

#solution("0x0006_sizes/coins")

#keep[#strong[Review]]

+ Two.
+ The upper byte.
+ 255, or #raw("FF"): with 1 more it wraps around to 0.
+ It needs twice the RAM, and more steps of the chip.

#part-of("questions")

#strong[1.] Yes, no, yes, yes, yes.

#strong[2.] With an age of 12 the price is 5:

#solution("0x0007_questions/ticket")

#strong[3.] The question comes before the minus. 3 coins stay 3 coins:

#solution("0x0007_questions/pay")

#keep[#strong[Review]]

+ #raw("=") puts a number into a box. #raw("==") asks if two numbers are equal.
+ If more than one line belongs to the question.
+ Is #raw("x") something else than 0?
+ It jumps if the last two numbers were different, or if the last number was not 0.

#part-of("logic")

#strong[1.] Yes, no, yes, no, no.

#strong[2.] #raw("if (g_lives == 0 || g_time == 0)")

#strong[3.] One question for each side of the door, and one for the key:

#solution("0x0008_logic/wide")

#strong[4.] The #raw("!") belongs only to what stands right behind it. In the first line it turns around #raw("g_is_open");. In the second one it turns around the whole bracket. With an open door and the side 1, both are 0. But with an open door and the side #strong[2], the first is 1 and the second is 0.

#keep[#strong[Review]]

+ Only when both are false.
+ Always exactly one.
+ Then the chip can stop after the first question, and that saves time.

#part-of("loops")

#strong[1.] 10, 10, 10 and 0. In the last loop the question says no at once.

#strong[2.] The step can be any line. #raw("g_round += 2") goes in steps of two. The sum is 110, and the debugger shows #raw("6E");.

#solution("0x0009_loops/even")

#strong[3.] 42, and the debugger shows #raw("2A");.

#solution("0x0009_loops/times")

#keep[#strong[Review]]

+ The start, the question and the step.
+ When you do not know the number of rounds before.
+ 8.
+ Yes, if the first answer is no.

#part-of("bits")

#strong[1.] #raw("0x0C"), #raw("0xBD"), #raw("0xC3"), 40 and 25.

#strong[2.] Bit 2 is worth 4, so the mask is #raw("0x04");. At the end the key and the map are left: 1 + 4 = 5.

#solution("0x000a_bits/map")

#strong[3.] #raw("0xB6") is #raw("10110110"), so there are five. This loop has no counter. It stops when #raw("g_left") is 0.

#solution("0x000a_bits/count")

#keep[#strong[Review]]

+ #raw("x & 0x0F")
+ #raw("x |= 0x80;")
+ x times 16.
+ #raw("&") works on each pair of bits. #raw("&&") asks if two whole numbers are not 0.

#part-of("tables")

#strong[1.] 10, 20, 12 and 5.

#strong[2.] The places are 0 to 4, but the loop goes from 1 to 5. It forgets the first number and adds a stranger at the end. Right is #raw("for (i = 0; i < 5; ++i)").

#strong[3.] You must start with a very #strong[big] number, so 255. If you start with 0, nothing is ever smaller. The answer is 3.

#solution("0x000b_tables/least")

#keep[#strong[Review]]

+ 11.
+ Into the ROM.
+ The index register Y has only one byte.
+ The box behind the table is changed. It belongs to something else.

#part-of("functions")

#strong[1.] 40, 0, and 44: 300 does not fit into a byte.

#strong[2.] #raw("return") ends the function at once. So there is no need for an #raw("else");.

#solution("0x000c_functions/bigger")

#strong[3.] 90 + 200 is 290, and the byte wraps around to 34. This is less than 99, so nobody notices. The repaired function asks #strong[before] it adds: is there enough room?

#solution("0x000c_functions/safe")

#keep[#strong[Review]]

+ A parameter goes into the function, and a result comes out.
+ Only the function in which it stands.
+ The address of the way back.
+ A rule such as #emph[never more than 99] must be written only once, and nobody can forget it.

#part-of("files")

#strong[1.] The compiler stops: #emph[Undeclared identifier];. #raw("main.c") cannot see the variable, and that is good. Nobody can change it by mistake.

#strong[2.] For example the ship, the enemies, the shots, the score, the sound and the picture. In #ch("sky-swarm") you will see how we did it.

#strong[3.] The function goes into #raw("player.c"), and its announcement into #raw("player.h");. Now there are 4 lives, so also 4 rounds.

#solution("0x000d_files/gain")

#keep[#strong[Review]]

+ What other files may use: prototypes, constants and #raw("extern") variables.
+ It puts all pieces together, and gives each one its address.
+ The variable lives in another file.
+ The linker.

#part-of("compiler")

#strong[1.] 76 / 6 is 12, with a rest. 4,500 / 578 is 7, and then there is no time for anything else.

#strong[2.] #raw("x * 16") is only shifts. #raw("unsigned char"), because it is one byte. #raw("x / 8") is a shift.

#strong[3.] 10 is 8 + 2. Now both times are nearly the same! The compiler knows the trick, too. If you multiply by a fixed number, it makes shifts by itself. So write #raw("x * 10") when you mean it. It is easier to read.

#solution("0x000e_compiler/ten")

#keep[#strong[Review]]

+ 76.
+ One down in every 8 cycles.
+ Looking something up is much faster than working it out.
+ Nothing. It only takes 2 cycles.

#part-of("frame")

#strong[1.] The joystick and the points go into the dark parts. Our games do it in the overscan. The color must be changed while the picture is drawn.

#strong[2.] 20 times 76 is 1,520. Divided by 64 it is 23.75. Take 23, because too late is worse than too early.

#strong[3.] The color is #raw("g_time") in place of a fixed number. #raw(">> 1") makes the change half as fast:

#solution("0x000f_frame/glow")

#keep[#strong[Review]]

+ 262. On the Atari your program makes them.
+ The program sleeps until the beam starts the next line.
+ The game does not always need the same time for thinking.
+ 60 times.

#part-of("rainbow")

#strong[1.] A minus in place of the plus:

#solution("0x0010_rainbow/down")

#strong[2.] Without the time, nothing moves. The mask throws the lower four bits away:

#solution("0x0010_rainbow/bars")

#strong[3.] 256 frames, because #raw("g_time") is a byte. That is a bit more than four seconds.

#keep[#strong[Review]]

+ The program changes it while the beam is drawing.
+ It is ready too late, so it misses the next line. Each color covers two lines.
+ #raw("g_time");.

#part-of("blocks")

#strong[1.] #raw("pf0") is backwards, and its first two blocks are bits 4 and 5: #raw("0x30");. #raw("pf1") is #raw("11000011"): #raw("0xC3");. #raw("pf2") is #raw("0x00");.

#strong[2.] Row 5 of #raw("g_pf0") becomes 0. Because of the mirror, both sides are open:

#solution("0x0011_walls/door")

#strong[3.] There are as many answers as readers. Check the outer wall first. If one block is at the wrong place, you have probably read PF0 or PF2 in the wrong direction.

#keep[#strong[Review]]

+ 4 pixels.
+ #raw("TIA.pf0");.
+ Bit 0.
+ Else the last row would be drawn again in all lines below.

#part-of("sprite")

#strong[1.] An arrow that points up, or a tree.

#strong[2.] Red begins with #raw("0x4"):

#solution("0x0012_sprite/heart")

#strong[3.] The value for #raw("nusiz0") is 5. A double pixel is about 3.6 lines wide, so take 4 lines for each row.

#keep[#strong[Review]]

+ Two.
+ #raw("0xFF");.
+ Else its last row is drawn again in all lines below.
+ It puts the sprite to the place where the beam is at this moment.

#part-of("place")

#strong[1.] 152 pixels with 60 in a second: about two and a half seconds.

#strong[2.] The new variable is 0 for right and 1 for left:

#solution("0x0013_place/bounce")

#strong[3.] 5 rounds are 75 pixels, and 5 are left.

#keep[#strong[Review]]

+ 3.
+ It does all fine moves at once.
+ Every cycle counts here, and in C you do not know how many a line will take.
+ The sprite is 8 pixels wide.

#part-of("stick")

#strong[1.] #raw("0x7F") is right. #raw("0xEF") is up. #raw("0xFF") is nothing. #raw("0xAF") is #raw("10101111"), so bits 6 and 4 are 0: left and up at the same time.

#strong[2.] With steps of two, the face could jump over the edge: from 1 to 255. The question must be #emph[is there room for two?]

#solution("0x0014_joystick/fast")

#strong[3.] At the edge the number jumps to the other side:

#solution("0x0014_joystick/around")

#keep[#strong[Review]]

+ Bits 4 to 7.
+ 1.
+ #raw("g_y") is the number of lines above the sprite.
+ It stops the face at the left edge, before 0 can become 255.

#part-of("digits")

#strong[1.] At the places 56 to 63. The top row is the last one, at 63.

#strong[2.] The question comes first now. If the digit is 0, the next one is 9:

#solution("0x0015_digits/down")

#strong[3.] Write 30 for #raw("SECOND");.

#keep[#strong[Review]]

+ A set of pictures for letters and digits.
+ It is not better: the compiler makes the same steps. But it shows what the chip really does.
+ The program draws the bytes that lie behind the table, whatever they are.

#part-of("banner")

#strong[1.] 3 times 8 is 24, which is #raw("18");. So the low byte is #raw("18"), and the high byte is #raw("F0");.

#strong[2.] The number of the picture is 5 minus the number of the place:

#solution("0x0016_banner/backwards")

#strong[3.] Not with this trick. The TIA makes at most three copies of each sprite, and there is no time left for more bytes. Some games show 12 letters, but they draw only half of them in each frame, and the text flickers.

#keep[#strong[Review]]

+ The TIA draws the sprite three times, close together.
+ A box with an address in it.
+ 12.
+ Each store must happen at one exact cycle. In C, you cannot decide that.

#part-of("text")

#strong[1.] FIRE.

#strong[2.] Here is MARTIN: 22, 14, 15, 13, 19, 11.

#solution("0x0017_text/name")

#strong[3.] There are six places. With five letters there is one space, and it is either at the left or at the right.

#keep[#strong[Review]]

+ 8.
+ After each round.
+ The place in the table where the word begins.
+ The upper four bits and the lower four bits.

#part-of("random")

#strong[1.] 6 is #raw("00000110");. A 0 falls out, so it is only shifted: 3. Then a 1 falls out: 1, flipped with #raw("0xB8"), is #raw("10111001"), so 185.

#strong[2.] Bit 0 is a coin already:

#solution("0x0018_random/coin")

#strong[3.] No. The numbers 6 and 7 become 0 and 1 again, so a 1 and a 2 come twice as often as the others. And #raw("%") is very slow on this machine.

#keep[#strong[Review]]

+ A shifted 0 stays a 0 forever.
+ The first number of the chain.
+ 255 numbers.
+ #raw("3"), which is #raw("0x03");.

#part-of("score")

#strong[1.] #raw("0x20"), #raw("0x00") and #raw("0x00");. The last two go over the edge.

#strong[2.] 25 points in each frame are 1,500 in a second. So it takes nearly seven seconds.

#solution("0x0019_score/hold")

#strong[3.] Three.

#keep[#strong[Review]]

+ 47.
+ It takes much too long.
+ The new number is smaller than the old one.
+ The moment in which something changes, such as a button that goes down.

#part-of("effects")

#strong[1.] The number gets bigger, so the tone falls.

#strong[2.] The length is the last table. The slide is 0 here, so the noise stays deep:

#solution("0x001a_effects/crash")

#strong[3.] For example: when the pitch comes to 10, set the slide to 1. When it comes to 25, set it to 255. You need two questions for this in #raw("SoundUpdate");.

#keep[#strong[Review]]

+ 5.
+ It makes the pitch smaller by 1 in each frame, so the tone rises.
+ The TIA goes on with it forever.
+ Half a second.

#part-of("song")

#strong[1.] 38 beats of 7 frames are 266 frames. For each of the 16 notes one more frame is needed to go on, so it is 282, a bit less than five seconds.

#strong[2.] Only one number changes:

#solution("0x001b_song/slow")

#strong[3.] Test it with your ears. The high notes of the TIA are a bit out of tune. This is normal, and it was so in 1977.

#keep[#strong[Review]]

+ The pitch and the length of each note.
+ The TIA only has the pitches 0 to 31.
+ Else two equal notes would sound like one.
+ Voice 1.

#part-of("title")

#strong[1.] #raw("0x20") is 32. Dark and light together take 64 frames, so it blinks a little less than once in a second. #raw("0x08") takes 16 frames: nearly four times.

#strong[2.] Change only the two numbers:

#solution("0x001c_title/night")

#strong[3.] 125 is #raw("01 25") in BCD. #raw("g_best[0]") has the last two digits, so it comes first:

#solution("0x001c_title/best")

#keep[#strong[Review]]

+ The code is nearly the same. What is different lies in tables.
+ It counts the frames in which the button does nothing.
+ So the picture always has the same number of lines.
+ After each round. So the screen is drawn at least once.

#part-of("ground")

#strong[1.] 8 times 22 is 176. So 16 lines are left for the score and the gaps.

#strong[2.] The last two numbers of each pose are the head. Make them wider:

#solution("0x001d_ground/hat")

#strong[3.] #raw("g_catcher_lane = 3;");. Lanes 0 to 6 are the sky, and 3 is in the middle.

#keep[#strong[Review]]

+ The code that draws the picture, line by line.
+ 76.
+ So that each lane takes the same time. The picture is empty there.
+ In the dark lines at the bottom, after the picture.

#part-of("things")

#strong[1.] #raw("0x41") is #raw("0100 0001");. Bits 0 and 6: the top lane and the lane above the ground.

#strong[2.] The number 2 means two copies, with a gap between them:

#solution("0x001e_things/pairs")

#strong[3.] Both would need the same sprite at the same time. It can have only one picture and one color.

#keep[#strong[Review]]

+ Two.
+ The kernel uses one sprite again in each lane.
+ All lanes at once would take too long for the dark lines.
+ It sets the fine moves of all objects to 0.

#part-of("moving")

#strong[1.] 256 divided by 64 is 4: in every fourth frame.

#strong[2.] Every step is 1:

#solution("0x001f_moving/wind")

#strong[3.] One pixel takes 256 / 45, which is about 5.7 frames. 160 pixels take 910 frames. Divided by 60, that is about 15 seconds.

#keep[#strong[Review]]

+ The sum is smaller than the number before.
+ It takes 1 away.
+ To column 0, on the left.
+ It stands still. Its box never gets full.

#part-of("catcher")

#strong[1.] Not quite three. After a hop, 20 frames of waiting go by, and then comes the next hop: 21 frames. 60 / 21 is 2.9.

#strong[2.] Only the two steps change:

#solution("0x0020_catcher/fast")

The program asks if the column is #strong[exactly] at the edge. The catcher starts at 76 and moves by 2, so it only comes to even columns. If the edge were 149, it would step from 148 to 150, and walk right through.

#strong[3.] Look at the next bit: #raw("g_catcher_x & 8");. It is 0 or 8 already, so you do not need the #raw("* 2");.

#keep[#strong[Review]]

+ Or a short push would be many hops.
+ 0.
+ The lane becomes 255, and the catcher is gone.
+ The pose comes from the column, and it does not change.

#part-of("star-hits")

#strong[1.] 10 + 10 + 50 = 70.

#strong[2.] Three numbers. Remember that points are BCD, so you write them with #raw("0x"):

#solution("0x0021_hits/rich")

#strong[3.] You would compare boxes, not pictures. The empty corner of a rock would hurt, too, and that feels unfair.

#keep[#strong[Review]]

+ When it draws two objects at the same pixel.
+ The kernel, before each picture.
+ It looks up what flies in the lane of the catcher.
+ So that you still see your last crash.

#part-of("star-catch")

#strong[1.] #raw("0x55") is #raw("0101 0101"), so lanes 0, 2, 4 and 6.

#strong[2.] One bit for each lane. #raw("0x08") is one star, in the lane in the middle. #raw("0x7F") is seven:

#solution("0x0022_star-catch/first")

#strong[3.] For example: a new sound is in #raw("sound.c"), a new picture in #raw("art.c"), new points in #raw("lanes.c"), a longer rest in #raw("catcher.c");.

#keep[#strong[Review]]

+ So the player can get ready, and the sky can be filled.
+ After the eighth set comes the first one again.
+ It stays the same.
+ 4,096 bytes.

#part-of("maze")

#strong[1.] Line 5 of the first table, the sixth number. It becomes #raw("0x30"):

#solution("0x0023_maze/closed")

#strong[2.] #raw("PF0"): #raw("#.") is #raw("0x30");. #raw("PF1"): #raw("..##") is #raw("0x0F");. #raw("PF2"): #raw("...#"), backwards, is #raw("0xC0");.

#strong[3.] 66, twice as many. And the kernel would have to write each register twice in a line, exactly in time.

#keep[#strong[Review]]

+ 20.
+ The left one.
+ So that a sprite fits through.
+ Three.

#part-of("runner")

#strong[1.] 0 and 1: the column stays, and the row grows. The runner goes down.

#strong[2.] 254 is a step of -2:

#solution("0x0024_runner/fast")

#strong[3.] Eight numbers each. Going around like a clock: columns #raw("{0, 1, 1, 1, 0, 255, 255, 255}"), rows #raw("{255, 255, 0, 1, 1, 1, 0, 255}");.

#keep[#strong[Review]]

+ The program keeps the direction. The joystick only changes it.
+ It takes 1 away.
+ #raw("REFP0");.
+ The TIA mirrors it. That saves room in the cartridge.

#part-of("stop")

#strong[1.] 104 / 8 is 13. 19 - 13 = 6, so cell 6.

#strong[2.] The pillar is the first cell of #raw("PF1"), in the third number. #raw("0xCC") becomes #raw("0x0C"):

#solution("0x0025_walls-stop/door")

The same pillar on the right side is gone, too. It is the mirror image.

#strong[3.] You would have to push in exactly the one frame in which the runner is on a cell. That is one sixtieth of a second.

#keep[#strong[Review]]

+ Divide by 8, or shift by 3 places.
+ The right half is the mirror of the left one.
+ It turns it around.
+ Everywhere.

#part-of("coin")

#strong[1.] 8 times 10 and 50: 130.

#strong[2.] Two numbers:

#solution("0x0026_coin/many")

#strong[3.] If the cell is a wall, there would never be a coin. If it is open, the coins would only lie at two places: #raw("g_time") still changes the column a little, but a game like this is no fun.

#keep[#strong[Review]]

+ The color of sprite 0.
+ More tries could take too long for the frame.
+ The odd ones.
+ The TIA sets a bit when the missile and the sprite touch.

#part-of("guard")

#strong[1.] 3 + 1 is 4, and #raw("4 & 3") is 0. So: up.

#strong[2.] The last #strong[two] bits of the time must be 0:

#solution("0x0027_guard/slow")

#strong[3.] Three. It came from the fourth one.

#keep[#strong[Review]]

+ #raw("MazeWalk"), #raw("MazeIsOnCell") and #raw("MazeIsOpen");.
+ It would tremble on one spot.
+ The guard would find no way, and the loop would never end.
+ The picture of sprite 1 waits until sprite 0 is written.

#part-of("chase")

#strong[1.] 8 columns to the left, and 32 rows up. Up is best, then left.

#strong[2.] #raw("IsOdd") says when the guard does the opposite. Remove the #raw("!"):

#solution("0x0028_chase/shy")

#strong[3.] Then it does the opposite at every second corner. It is easy to get away from it.

#keep[#strong[Review]]

+ The way in the direction that is further away.
+ So that it does not run in a circle forever.
+ It turns the order around: 3, 2, 1, 0.
+ No maze has a dead end, so one way is always open.

#part-of("two-guards")

#strong[1.] 20 times. That already flickers a lot.

#strong[2.] Take the question about the time out of #raw("TakeAim"):

#solution("0x0029_two-guards/keeper")

It walks around the coin all the time, because it can never stand still. The coin is now much harder to get.

#strong[3.] For example: the place #strong[in front of] the runner. Or the tunnel. Or always the other half of the maze from the red one.

#keep[#strong[Review]]

+ They share one sprite. Each one is shown only in every second frame.
+ Whose turn it is.
+ Or they would run one behind the other.
+ They take the numbers of one guard out of the tables, and put them back.

#part-of("magic")

#strong[1.] 236 / 60 is nearly four seconds. The blinking lasts for one second.

#strong[2.] Every number but the 1 of the diamond:

#solution("0x002a_magic/all")

#strong[3.] In #raw("IsOdd"), #raw("FindColor"), #raw("GuardShow") and #raw("GuardTouch"), write #raw("g_fear && !g_guard") in place of #raw("g_fear");. The pink guard has the number 1. It would be even better to write one small function for this question.

#keep[#strong[Review]]

+ The frames in which the guards are afraid.
+ They do the opposite of what they want.
+ So that you know that the fear is over soon.
+ It is the one that was drawn, and its number is in #raw("g_guard");.

#part-of("vault-chase")

#strong[1.] 15 - 1 = 14, and 14 minus 6 minus 6 is 2. So it is maze 2, the third one. Its color is #raw("0x64");.

#strong[2.] Turn both tables around:

#solution("0x002b_vault-chase/backwards")

#strong[3.] Change the table and one number:

#solution("0x002b_vault-chase/kind")

#keep[#strong[Review]]

+ So that you can always get away if you play well.
+ Only its first line in the tables.
+ A guard would find no way there.
+ It takes 6 away, again and again, until less than 6 is left.

#part-of("ship")

#strong[1.] 8 rows are 16 scanlines. 88 rows are 176.

#strong[2.] Only one line is new:

#solution("0x002c_ship/rocket")

#strong[3.] The words are in #raw("text.c");. If it needs new letters, #raw("font.s"), too.

#keep[#strong[Review]]

+ 88.
+ The kernel draws it again in every frame.
+ The background is green for some lines.
+ Frame, banner, text, score, sound, random and screen.

#part-of("shot")

#strong[1.] 77 frames, a bit more than a second.

#strong[2.] One number:

#solution("0x002d_shot/fast")

#strong[3.] In one frame it could be below the enemy, and in the next one above it. They would never touch, and the shot would go right through.

#keep[#strong[Review]]

+ There is no shot.
+ Only one shot can be in the air.
+ Or the row would go below 0 and become 255.
+ A piece of text with a name. The assembler puts it in wherever the name stands.

#part-of("enemy")

#strong[1.] The gap has 21 rows, 1 to 21. The next two are for placing. So the picture begins in row 24.

#strong[2.] Ask before you subtract, as with the shot:

#solution("0x002e_enemy/back")

#strong[3.] Every scanline must be ready in time. C is too slow for that.

#keep[#strong[Review]]

+ The gap, the enemy and the part with the ship.
+ One row places it, and one moves it.
+ With #raw("RowTop");. It shows the shot.
+ Make the gap bigger.

#part-of("swarm")

#strong[1.] 6 is #raw("110"): the middle one and the right one.

#strong[2.] 5 is left and right, 2 is only the middle:

#solution("0x002f_swarm/chess")

#strong[3.] The TIA can make three copies at most.

#keep[#strong[Review]]

+ Three copies in a line, in six lanes.
+ Left and right are there, and the middle is empty.
+ How far the first enemy is from the first column.
+ It finds the lowest lane with an enemy.

#part-of("march")

#strong[1.] (9 + 7) / 2 is 8 frames.

#strong[2.] One line:

#solution("0x0030_march/fast")

#strong[3.] 32, the way from one column to the next.

#keep[#strong[Review]]

+ The pause is shorter if there are fewer enemies.
+ Which columns still have an enemy.
+ The direction turns around, and the swarm comes down.
+ One bit chooses the picture for all of them.

#part-of("swarm-hits")

#strong[1.] 37 + 8 is 45. 45 / 32 is 1, so it is the middle column.

#strong[2.] Without #raw("ShipBurst();") the shot does not stop:

#solution("0x0031_hits/strong")

It is much too easy now. A limit often makes a game better.

#strong[3.] 6 times 30, 6 times 20 and 6 times 10: 360.

#keep[#strong[Review]]

+ All of them are the same sprite.
+ It takes away 6 rows again and again, and counts.
+ It flips the bit of the enemy, so it is gone.
+ Dividing by 32 is only a shift.

#part-of("bombs")

#strong[1.] One of 8 tries. Each bomb gets a try in every second frame, so after about 16 frames, if a column with enemies is rolled.

#strong[2.] #raw("Move") adds 2:

#solution("0x0032_bombs/fast")

#strong[3.] Each one would be there in only one of three frames. They would flicker a lot and be hard to see. That would not be fair.

#keep[#strong[Review]]

+ The color of the playfield.
+ The others have somebody below them.
+ If it is the only one in the air.
+ It only read the numbers, and they were right.

#part-of("ship-lives")

#strong[1.] 90 / 60 is one second and a half.

#strong[2.] The new swarm must come first, or the old one would still be on the ground:

#solution("0x0033_lives/again")

#strong[3.] The explosion is shown, and then the game is over. #raw("while (g_lives || g_ship_broken)") ends the game, and no new swarm comes.

#keep[#strong[Review]]

+ A bomb hits the ship, or the swarm lands.
+ So that the next ship is not hit at once.
+ It shows that something was lost.
+ Set everything about the ship to its start.

#part-of("saucer")

#strong[1.] 25 pixels.

#strong[2.] Start on the right, count down, and stop at 0:

#solution("0x0034_saucer/left")

#strong[3.] For example a table with four numbers and a random place in it: #raw("ScoreAdd(g_saucer_points[Random() & 3]);"). All numbers must be BCD.

#keep[#strong[Review]]

+ Lane 0 was there from the beginning.
+ By the row of the shot.
+ Lane 0.
+ It would not be special any more.

#part-of("sky-swarm")

#strong[1.] #raw("SwarmInit") still sees wave 4, so the gap is 8.

#strong[2.] Two numbers in two files:

#solution("0x0035_sky-swarm/kind")

#strong[3.] Missile 1 is still free. But it always has the color and the copies of sprite 1, the swarm. And the time in #raw("RowTop") is nearly used up: 56 of 76 cycles.

#keep[#strong[Review]]

+ The start of the swarm, the pause and the number of bombs.
+ Or a late wave would begin on the ground.
+ That the bombs had the color of the sky.
+ The swarm is set up before the wave is counted.

#part-of("room")

#strong[1.] PF0 has all four bits: #raw("0xF0");. The next eight blocks are #raw("....####"), and PF1 is read normally: #raw("0x0F");. PF2 is empty: #raw("0x00");.

#strong[2.] PF0 is backwards. Bits 4 and 5 are the first two blocks: #raw("##..");. PF1 is #raw("..####..");. PF2 is empty. Together: #raw("##....####.........."), which is row 4 of the Rocks.

#strong[3.] Only the name of the room changes:

#solution("0x0036_room/wreck")

#strong[4.] #raw("& 7") keeps the lower three bits, so 8 becomes 0 again:

#solution("0x0036_room/tour")

#keep[#strong[Review]]

+ The program tells the TIA in each line what to draw.
+ 4 pixels.
+ The TIA draws the left half again, as a mirror image.
+ A row of the drawing: 16 lines of the screen.
+ If #raw("a") is true then #raw("b"), else #raw("c");.

#part-of("kernel")

#strong[1.] #raw("g_item_shown_x = 20"), #raw("g_item_shown_y = 30") and #raw("g_item_shown_art = 1 << 3"), which is 8. The color goes into #raw("TIA.colup1");.

#strong[2.] 47, 32, 17, 2, -13: four rounds.

#strong[3.] A variable for the row, which grows in every frame. Row 80 is the last one above the floor.

#solution("0x0037_kernel/fall")

#keep[#strong[4.] For example this robot:]

#align(center, dots(0x3C, 0x5A, 0x7E, 0x18, 0xFF, 0xBD, 0x24, 0x66))

#solution("0x0037_kernel/robot")

#keep[#strong[Review]]

+ 8 pixels.
+ It has only 76 cycles for each line, and the C code is too slow for that.
+ #raw("_KernelDraw")
+ Two.
+ It puts the first sprite at the place where the beam is now.

#part-of("joystick")

#strong[1.] From row 1 to row 88 are 87 steps, so about one and a half seconds.

#strong[2.] Count the frames in a variable, and walk only if #raw("g_time & 1") is not 0. That is every second frame.

#strong[3.] The simplest way is to do everything twice:

#solution("0x0038_joystick/run")

#strong[4.] Instead of stopping, the column gets the number of the other edge:

#solution("0x0038_joystick/around")

#keep[#strong[Review]]

+ Bit 6, the mask #raw("0x40");.
+ The column is the left edge, and the keeper is 8 pixels wide.
+ The TIA mirrors the sprite when bit 3 of #raw("REFP0") is set.
+ In the overscan.
+ The keeper would walk twice as fast to the sides.

#part-of("walls")

#strong[1.] Pixel 30 is in block 7, and row 50 is in band 6. Block 7 is in PF1. Pixel 130 is in block 32. The mirror makes 39 - 32 = 7, so it is the same bit.

#strong[2.] The row below the keeper is 68 + 8 = 76. The columns are 76 and 76 + 7 = 83.

#strong[3.] If the keeper stands half behind a corner, the middle can be free while the head or the feet run into the wall.

#strong[4.] Both questions get an early way out:

#solution("0x0039_walls/ghost")

#keep[#strong[Review]]

+ They tell us only when it is too late.
+ A block is 4 pixels wide, so it gives the number of the block.
+ It brings the right half back to the left half, because the room is a mirror.
+ The keeper has a top and a bottom corner on each side.
+ Left and right are checked separately from up and down.

#part-of("rooms")

#strong[1.] 1 (the Pier), 4 (the Sluice) and 5 (the Cave).

#strong[2.] 80 bytes for the map, and 720 for the walls.

#strong[3.] Two files change:

#solution("0x003a_rooms/cave")

#strong[4.] Every home is different. Check it like this: if the kitchen is to the right of the hall, then the hall must be to the left of the kitchen.

#keep[#strong[Review]]

+ The number of the room above room 5.
+ At the bottom edge of the next room.
+ Their door is only on one side, but the picture is a mirror. The ball closes the other side.
+ #raw("pack_rooms.py"), from #raw("rooms.txt");.
+ The next build writes it again, and your change is lost.

#part-of("items")

#strong[1.] Item 1 is the foghorn. It lies in the Cave, at column 32 and row 72.

#strong[2.] 3 bytes of RAM: room, column and row. In the ROM: 3 start values, 1 color and 8 bytes for the picture, together 12.

#strong[3.] The one with the smaller number, because the loop finds it first.

#strong[4.] The tables with the start places change:

#solution("0x003b_items/treasure")

#keep[#strong[Review]]

+ Its room, its column and its row.
+ #raw("continue") goes on with the next round. #raw("break") ends the loop.
+ The loop counts to 4 and then ends. 4 is no item, so it means nothing.
+ Otherwise one press would act in every frame.
+ Nothing. That is why it stays there.

#part-of("sharing")

#strong[1.] 60 / 3 is 20 times.

#strong[2.] It goes to 3 (not in this room), then to 0 (not in this room), then to 1. So item 1 is shown.

#strong[3.] It could work if one stands higher than the other, because the program could give the TIA a new picture and a new place in between. But moving a sprite takes a whole line, and our kernel has no time left. Some games do it.

#strong[4.] The item only changes when the lower four bits of the time are 0, and that is every 16th frame:

#solution("0x003c_sharing/slow")

#keep[#strong[Review]]

+ Several things take turns with one sprite, so each one is missing in some frames.
+ Otherwise it would always begin with the same item.
+ The loop ends after four tries, also if no item is there.
+ Bit 3 of #raw("REFP1"), the mask #raw("0x08");.
+ One forgets to set something, and the next one gets the old value.

#part-of("sound")

#strong[1.] 28 frames, which is about half a second. The slide is 255, so the tone rises.

#strong[2.] 2+1+1+3+1+2+1+1+4+1+1+2+1+1+8 is 30 beats. 30 times 8 is 240 frames, so 4 seconds.

#strong[3.] For example type 8, first pitch 4, slide 1 and length 20. There is no wrong answer. Trust your ears.

#strong[4.] This one is close to #emph[Twinkle, Twinkle, Little Star];. The TIA does not have all the right notes, so it sounds a bit crooked:

#solution("0x003d_sound/song")

#keep[#strong[Review]]

+ #raw("TIA.audf1")
+ 5. Small numbers are high.
+ It makes the pitch number smaller by 1 in each frame, so the tone rises.
+ So that two equal notes do not become one.
+ The picture must go on. If it waited, there would be no new frames.

#part-of("gates")

#strong[1.] From 57 to 57 + 38 = 95.

#strong[2.] 3 times 12 bands times 3 bytes is 108.

#strong[3.] When you come in, the gate would look open for one frame and then shut.

#strong[4.] No room has the number 255, so nobody will ever find the item again:

#solution("0x003e_gates/fragile")

#keep[#strong[Review]]

+ They are in the ROM.
+ #raw("g_room_first")
+ The closed gate stops the keeper in exactly this row.
+ A small stand-in for a part that is not written yet.
+ A state stays for a while. An event happens at one moment.

#part-of("crab")

#strong[1.] 64 pixels at 60 pixels in a second: a bit more than one second.

#strong[2.] #raw("gap") is #raw("x + 5 - 60"), and it may be 0 to 18. So the keeper's columns 55 to 73 are dangerous.

#strong[3.] From 40 in steps of 2 it hits 104 exactly, so it works. If the end was 105, the crab would jump from 104 to 106, never be equal, and walk through the wall. With #raw(">=") it would be safe.

#strong[4.] The item stays where it was in this moment, on the Pier:

#solution("0x003f_crab/thief")

#keep[#strong[Review]]

+ The column and the direction.
+ It feels fair. The player gets the benefit of the doubt.
+ When no item is in the room.
+ It changes 0 to 1, and everything else to 0.
+ Why something is done in this way.

#part-of("eel")

#strong[1.] It moves in every second frame, so 5 times: column 67, row 59.

#strong[2.] #raw("gap") is #raw("x + 48 - 72") and may be 0 to 96. So #raw("x") goes from 24 to 120.

#strong[3.] First it swims diagonally, until it is on the same row. Then it goes straight.

#strong[4.] Both functions for swimming get another goal:

#solution("0x0040_eel/shy")

#keep[#strong[Review]]

+ In each frame it goes one step in the direction of the player.
+ It is 1 in every second frame. So the eel is half as fast.
+ Bit 3 of the time switches between two pictures.
+ So that the player is never caught directly at the door.
+ By playing and changing them, many times.

#part-of("shots")

#strong[1.] From 24 to 69 are 45 pixels, so 15 frames, a quarter of a second.

#strong[2.] The spit stops at the rock. The blast flies through it and can hit the eel.

#strong[3.] 256 / 32 is 8 times, if it looks at the keeper each time.

#strong[4.] Only two numbers change, in two files:

#solution("0x0041_shots/tough")

#keep[#strong[Review]]

+ The row of the shot is 200.
+ The TIA has one missile for each, and the player must aim.
+ It subtracts one, and then asks if the result is not 0.
+ A sound, a white flash, the eel swims away, and the blast disappears.
+ Something moves so far in one frame that it jumps over another thing.

#part-of("lamp")

#strong[1.] 8 times 8 is 64 frames, a little more than a second.

#strong[2.] For example: title, playing, pause, won. The button goes from the title to playing. A switch goes from playing to pause and back. The lens goes from playing to won. Reset goes from everywhere to the title.

#strong[3.] After winning, reset starts a new game. Then the box is still 1, and somebody must set it to 0.

#strong[4.] Another hue and another shift:

#solution("0x0042_lamp/red_light")

#strong[The tower door:] Give yourself the key instead (item 3), open the door, and then change the item in your hand to the lens. Or write a 1 into the second box of #raw("g_open");.

#keep[#strong[Review]]

+ The keeper is in the Tower, carries the lens, and stands at the lamp.
+ A number that says what the game is doing at the moment.
+ Otherwise you could not start again after winning.
+ It sets the bits of the hue.
+ More than three.

#part-of("full-game")

#strong[1.] #raw("crab.c"), #raw("rooms.txt"), #raw("item.c"), #raw("sound.c") (#raw("BEAT")) and #raw("shot.c");.

#strong[2.] Yes, 80 bytes fit into 478, and then 398 are left. Two rooms need 2 times 44 = 88 bytes. That fits as well.

#strong[3.] The address depends on your compiler. If it is #raw("$B9"), for example, then #raw("ram $b9 #1") leaves the eel with one hit. With #raw("#0") it is dead at once, and the lair opens.

#strong[4.] There is no written answer here. If you got stuck at a line, look at the list of all lines in words below.

#keep[#strong[Review]]

+ The code.
+ 478.
+ That every frame has 262 lines, and that the stack is not too high.
+ During the picture the chip is busy with drawing.
+ More bytes, and it is slower. But you write it faster and make fewer mistakes.

#part-of("your-game")

#strong[1.] Every idea is allowed. Is there a verb in your sentence, such as #emph[catch], #emph[hide], #emph[carry] or #emph[build]? If not, the player has nothing to do.

#keep[#strong[2.] The last eight bytes of the pictures, and the color:]

#align(center, dots(0x66, 0xFF, 0xFF, 0xFF, 0x7E, 0x3C, 0x18, 0x00))

#solution("0x0044_your-game/heart")

#strong[3.] The place in the table and the score are now two different things, so there is a new box #raw("g_place");. The table with the rooms is not needed any more:

#solution("0x0044_your-game/hop")

#strong[4.] Congratulations. You are a game programmer now.

#keep[#strong[Review]]

+ If something goes wrong, it must be in the new part.
+ The pictures 0 to 9 are digits, and the kernel shows the picture with the number in #raw("g_item_held");.
+ The tables for the rooms, the columns and the rows of the stars.
+ Run the program and test the first one.
+ Only you know that.
