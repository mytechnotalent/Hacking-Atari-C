---
key: rooms
title: Eight rooms
week: Eight Rooms: A World on Four Kilobytes
line: One step over the edge
covers: a map as tables, walking from room to room, and planning a world with openings that fit together
goals:
- store a map in four small tables
- move the keeper from one room into the next
- read and change `rooms.txt`
- explain what makes a map fair
---
@shots ch58 | The Rocks, where you begin. | The Boathouse, to the left of them. | The Pier, to the right. | The Cave, far below the Pier.

## The map

```plain
              Tower
                |
Boathouse --- Rocks --- Pier
                         |
                       Sluice
                         |
                        Cave --- Grotto
                                   |
                                 Wreck
```

How do you tell a computer about a map? With questions that have a number as the answer. "If I am in room 0 and go up, where am I then?" For each direction there is one table:

@list 0x003a_rooms/room_data.h | /** Room above each room. */ | extern const unsigned char g_room_right[];

The rooms have the numbers 0 to 7: Rocks, Pier, Boathouse, Tower, Sluice, Cave, Grotto and Wreck. `g_room_up[0]` is 3, so above the Rocks is the Tower.

8 rooms times 4 directions are 32 bytes. That is the whole world map.

## Through the door

@list 0x003a_rooms/keeper.c | static void WalkSideways(void) { | }

Until now the edge of the screen was the end. Now there are two new lines for each edge: enter the next room, and put the keeper on the **other side**. If you leave at the left, you come in at the right.

Everything else is done by `RoomEnter`: it changes the colors and the walls. The next frame shows the new room. There is no loading and no waiting.

And what about rooms without a way out? There the wall is closed, and the keeper never gets to the edge. The tables have a 0 for such directions, but nobody ever asks.

## The world as a text

Open `rooms.txt`. Each room has its colors, its neighbors and its drawing. `pack_rooms.py` turns it into tables, and it also **checks** your map:

- Does every room have 12 rows with 20 signs?
- Is every wall thick enough, so that nobody can walk through it?
- If there is a neighbor, is the edge open?
- Do the openings of both rooms fit, so that nobody lands in a wall?

A program that checks your work is worth more than a hundred good intentions.

A nice trick is hidden here: the Pier has a door only at the left. But the picture is always a mirror, so there would be a hole at the right, too. The game puts the ball there. It is drawn 8 pixels wide and as high as the screen, and it closes the hole. You saw the two extra questions for it in `RoomIsWall`.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 58 -Run
```

Visit all eight rooms. Draw a map on paper as if you did not know it.

## Break it on purpose

In the part for the left edge, remove the line `g_keeper_x = RIGHT_EDGE;`

### What happened

You leave the Rocks to the left, and you are in the Boathouse, but at the **left** edge. You still push to the left. So in the next frame the keeper leaves the Boathouse, too. There `g_room_left` is 0, so you are back in the Rocks, again at the left edge. The screen flickers between two rooms, 60 times in a second.

Always think about where the keeper stands **after** the change.

## A fair map

You will soon draw your own rooms. Some rules from people who have made many games:

1. The player should never come into a room and be hit at once.
2. A dead end needs a reward.
3. Each room should have one thing that you remember.
4. The player should see a locked door before finding the key.

*Lampkeeper* keeps them all. You see the tower door in the first minute, and you get the key at the very end.

## Hack it

The map is only a few numbers. From the Rocks to the right lies room 1, the Pier. Send the keeper somewhere else:

@hack g_room_right | 01 00 00 00 00 06 | 06 00 00 00 00 06

One step, and you are in the Grotto, at the other end of the world. A secret door made of one byte.

## What you learned

- A map is four tables: up, down, left and right.
- Leaving at one edge means coming in at the other one.
- `rooms.txt` is a drawing, and `pack_rooms.py` checks it and makes the tables.
- After each change think about where the player is now.

## Your turn

### Read the map

What are `g_room_right[0]`, `g_room_down[1]` and `g_room_left[6]`? Use the map and the numbers of the rooms.

### How many bytes?

How many bytes would a map with 20 rooms need for its four tables? And how many for the walls, with 12 bands and 3 bytes each?

### Start in the Cave

Let the game begin in the Cave. The start row must change as well, because in the Cave there is a rock at the old place.

### Plan a house

Draw a map of your own home with at most eight rooms. Give each room a number, and write down the four tables.

## Review

1. What does `g_room_up[5]` mean?
2. Where does the keeper stand after leaving a room at the top?
3. Why do some rooms need the ball?
4. Which program makes `room_data.c`?
5. Why should you never change `room_data.c` by hand?

## Answers

**1.** 1 (the Pier), 4 (the Sluice) and 5 (the Cave).

**2.** 80 bytes for the map, and 720 for the walls.

**3.** Two files change:

@solution 0x003a_rooms/cave

**4.** Every home is different. Check it like this: if the kitchen is to the right of the hall, then the hall must be to the left of the kitchen.

**Review**

1. The number of the room above room 5.
2. At the bottom edge of the next room.
3. Their door is only on one side, but the picture is a mirror. The ball closes the other side.
4. `pack_rooms.py`, from `rooms.txt`.
5. The next build writes it again, and your change is lost.
