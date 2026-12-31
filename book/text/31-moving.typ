// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("moving", "How to go slower than one step in a frame", (
  [move something slower than one pixel in a frame],
  [notice when a byte goes over 255],
  [move left and right with the same code],
  [bring things back on the other side],
))

#shots("ch31", [Everything flies: some to the left, some to the right.], [Half a second later. Compare the lanes.], [Another half second. What leaves on one side comes back on the other.])

The sky is full, but it stands still. This week it begins to fly, and each lane has its own speed.

== Half a pixel

One pixel in each frame is 60 pixels in a second. That is fast: across the whole screen in less than three seconds. We want it slower, but there is no half pixel. What now?

We save. Each lane has a money box, #raw("g_lane_parts");. In every frame we put something in. A whole pixel costs 256. When the box is full, we pay one pixel, and what is left stays in the box.

A lane with the speed 135 pays about every second frame. A lane with the speed 45 pays only in every sixth. So a table of numbers from 1 to 255 gives us 255 different speeds.

== When is the box full?

#keep[A byte can hold 255 at most. 200 + 100 is not 300 but 44, as you know from #ch("math");. And that is exactly the sign we need: #strong[if the new number is smaller than the old one, the box was full.]]

#plain-text(("before = g_lane_parts[lane];", "g_lane_parts[lane] += g_speeds[lane];", "if (g_lane_parts[lane] < before)", "    MoveLane(lane);",))

What was annoying in chapter 5 is useful now.

== The program

#whole-code("0x001f_moving")

== How it works

#strong[Left and right with one plus.] #raw("g_steps") holds 1 or 255. You know why: for a byte, + 255 is the same as - 1.

#strong[Around the edge.] The screen has the columns 0 to 159. A star that flies to the right comes to 160, and #raw("MoveLane") puts it to 0. A star that flies to the left goes from 0 to 255. That is more than 160, so it goes to 159.

#strong[The order of the rules.] #raw("UpdateGame") now decides: is the reset switch pressed? Then start again. If not, #raw("Run");. This function will grow in the next weeks.

== Run it

#terminal("> .\\book\\build_chapter.ps1 31 -Run")

Watch one single star, and follow it once across the screen. Then compare it with the fastest lane.

#large-shots("ch31", [Everything flies: some to the left, some to the right.], [Half a second later. Compare the lanes.], [Another half second. What leaves on one side comes back on the other.])

== Break it on purpose

In #raw("MoveLane"), remove the second question, the two lines with #raw("if (x > SCREEN_WIDTH)").

=== What happened

#keep[At first, nothing at all. But after a while a star that flies to the left reaches the edge. Its column becomes 255, and the kernel waits for a place that does not exist. It takes too long and loses a line:]

#plain-text(("FAILED holding button, 2 of 120 frames are wrong, such as 263.00 lines.",))

The picture jumps, only now and then. Mistakes like this are the worst, because you can test for ten seconds and see nothing. So always test the #strong[edges];.

== Hack it

The top lane has the speed 135, which is #raw("87");. Give it the highest speed:

#hack(63634, ("$F892  87",), ("$F892  FF",), "> .\\book\\build_chapter.ps1 31 -At 0x892 -Old \"87\" -New \"FF\" -Run")

#every-step("0x001f_moving")

== What you learned

- Slow movement: save parts of a pixel until there is a whole one.
- If a sum is smaller than before, the byte was full.
- \+ 255 is a step to the left.
- At the edge, things come back on the other side.

#your-turn

#task[How fast?][
A lane has the speed 64. After how many frames does it move one pixel?
]

#task[Wind from the left][
Let all lanes fly to the right. Change only one table.
]

#task[How long does it take?][
How many seconds does the lane with the speed 45 need for the whole screen? You may use a calculator.
]

== Review

+ How do you notice that a byte went over 255?
+ What does + 255 do?
+ Where does a star go that leaves the screen on the right?
+ What does a lane with the speed 0 do?
