# How to Play All Four Games

The finished cartridges are in the folder `games`. You can also build
each game yourself:

| Game | Cartridge | Build and run |
| --- | --- | --- |
| Star Catch | `games/star-catch.bin` | `.\book\build_chapter.ps1 34 -Run` |
| Vault Chase | `games/vault-chase.bin` | `.\book\build_chapter.ps1 43 -Run` |
| Sky Swarm | `games/sky-swarm.bin` | `.\book\build_chapter.ps1 53 -Run` |
| Lampkeeper | `games/lampkeeper.bin` | `.\build.ps1 -Run` |

All games use a joystick. In Stella these are the arrow keys, and
Space is the button. F2 is the reset switch of the console. It starts
a new game at once.

The first three games begin with a title. Press Space to start. You
have three lives, and one more for every 1,000 points. The end shows
your score and the best one since you turned on the console.

---

## Star Catch

Stars and rocks fly through seven lanes in the sky. Catch all stars
of a level, and do not touch a rock.

| ![Stella](book/art/ch34_1.png) | ![Stella](book/art/ch34_2.png) |
| :---: | :---: |
| *The title* | *Up between the rocks* |

| ![Stella](book/art/ch33_2.png) | ![Stella](book/art/ch34_3.png) |
| :---: | :---: |
| *A star is caught* | *Level 2* |

| Key | What it does |
| --- | --- |
| Left, right | Walk |
| Up, down | Hop to the next lane |

| What | Points |
| --- | --- |
| A star | 10 |
| The last star of a level | 50 |

- **Look first, then hop.** Wait until the lane above you is free.
- **You can go back.** Hop down again if a rock comes.
- **A caught star turns into a rock.** Do not stay in that lane.
- **The levels get faster** up to level 10. From then on, only the
  places of the stars change.

---

## Vault Chase

Run through the maze and take nine coins, one after the other. Two
guards are after you.

| ![Stella](book/art/ch43_1.png) | ![Stella](book/art/ch41_1.png) |
| :---: | :---: |
| *The title* | *Two guards* |

| ![Stella](book/art/ch43_2.png) | ![Stella](book/art/ch43_3.png) |
| :---: | :---: |
| *The guards run away* | *Level 3* |

| Key | What it does |
| --- | --- |
| Arrow keys | Run. You can push early: the runner turns at the next way |

| What | Points |
| --- | --- |
| A coin | 10 |
| The diamond, the ninth coin | 50 |
| A guard that is afraid | 50 |

- **The fourth and the seventh coin are magic.** They change their
  size all the time. Take one, and the guards turn blue and run away.
  Now you can catch them.
- **White and blinking means: it is nearly over.** Let go of them.
- **You are always a bit faster than the guards.** So a long way is
  better than a dead end.
- **Wait near a magic coin** until both guards are close.
- There are six mazes. From level 9 on, it does not get any harder.

---

## Sky Swarm

Eighteen creatures march across the sky and come lower with every
turn. Shoot them all before they land.

| ![Stella](book/art/ch53_1.png) | ![Stella](book/art/ch53_2.png) |
| :---: | :---: |
| *The title* | *The first hit* |

| ![Stella](book/art/ch53_3.png) | ![Stella](book/art/ch51_1.png) |
| :---: | :---: |
| *The saucer and a bomb* | *One bomb too many* |

| Key | What it does |
| --- | --- |
| Left, right | Fly |
| Space | Shoot. Only one shot can be in the air |

| What | Points |
| --- | --- |
| The two lanes at the bottom | 10 |
| The two lanes in the middle | 20 |
| The two lanes at the top | 30 |
| The red saucer | 50 |

- **If one of them lands, the game is over**, even if you have lives
  left.
- **Fewer enemies are faster.** The last one is the hardest.
- **Shoot a whole column at the side first.** Then the swarm has a
  longer way to the edge, and comes down later.
- **Aim ahead.** A shot needs nearly half a second to the top.
- **Two bombs** can fall at the same time from wave 2 on.

---

## Lampkeeper

How to win *Lampkeeper* from the first step to the winning song.

Your goal: find the **lens** and carry it to the lamp in the
**Tower**. The way to it is closed until you beat the eel.

| ![Stella](book/art/ch67_1.png) | ![Stella](book/art/ch67_2.png) |
| :---: | :---: |
| *The start on the Rocks* | *The crank in the Boathouse* |

| ![Stella](book/art/ch67_3.png) | ![Stella](book/art/ch67_4.png) |
| :---: | :---: |
| *The eel in the Grotto* | *The lamp is lit* |

![Map of Sallow Holm](MAP.svg)

For the tale behind the game, read [STORY.md](STORY.md). To install
the tools, read [SETUP.md](SETUP.md).

---

### Start the game

Type this in PowerShell, in the project folder:

```powershell
.\build.ps1 -Run
```

| Key | What it does |
| --- | --- |
| Arrow keys | Walk, also diagonally |
| Space | Pick up the item you touch, or drop the one you hold |
| Space, in the Grotto with the foghorn | Fire, while the eel is alive |
| F2 | Start a new game |

---

### Five rules

1. **You carry one item at a time.** It shows in your hand, and in
   black in the floor at the lower left.
2. **Dropped items stay where you leave them.**
3. **Gates stay open** once you have opened them.
4. **If the crab or the eel gets you, you go back to the start.** You
   keep the item in your hand. You have endless lives.
5. **The eel heals when it gets you.** All three hits must come in one
   visit.

---

### The short version

| Step | Where | What to do |
| --- | --- | --- |
| 1 | Boathouse | Take the crank |
| 2 | Pier | Get past the crab and go down |
| 3 | Sluice | Open the gate with the crank, then drop the crank |
| 4 | Cave | Take the foghorn |
| 5 | Grotto | Hit the eel three times, then drop the foghorn |
| 6 | Grotto | Take the key |
| 7 | Rocks | Open the tower door with the key, then drop the key |
| 8 | Wreck | Take the lens |
| 9 | Tower | Walk up to the lamp with the lens |

---

### Step by step

#### 1. Boathouse: take the crank

You start on the **Rocks**, below the big middle stone.

1. Go around the middle stone and leave through the gap on the
   **left**.
2. You are now in the Boathouse, on its right side. The crank is in
   the inner room, and the only way in is from **below**.
3. Walk down to the bottom passage, left to the middle, then up
   through the opening.
4. Touch the crank and press **Space**. You hear a rising sound.

#### 2. Pier: get past the crab

1. Go back out of the Boathouse to the **right**, across the Rocks,
   and out on the **right** again.
2. The red crab walks left and right along one line. It never leaves
   that line and never chases you. You cannot kill it.
3. Wait **above** its line. When it has just passed the opening and is
   walking away, go down between the two posts.
4. Keep going **down** to leave the room.

If it pinches you, you are back on the Rocks with the crank still in
your hand. Just walk to the Pier again.

#### 3. Sluice: open the gate

1. Walk down the middle until you bump into the gate with the crank in
   your hand. It opens with a sound.
2. Press **Space** to drop the crank. You are done with it.
3. Go **down** through the gate and out at the bottom.

#### 4. Cave: take the foghorn

1. The red foghorn is in the hollow at the **lower left**.
2. Touch it and press **Space**.
3. Leave through the gap on the **right** side.

Be ready before you leave. The eel attacks as soon as you enter the
next room.

#### 5. Grotto: beat the eel

This is the only real fight.

| | You | The eel |
| --- | --- | --- |
| Shot | Yellow | Orange |
| Rocks | Your shots go **through** them | Its spit **stops** at them |
| Direction | Straight left or right, the way you face | The same |
| At once | One shot in the air | One shot in the air |

How to win it:

1. **Don't stand in the doorway.** Move to the left side of the room,
   and keep a rock between you and the eel.
2. **Get level with the eel and face it.** You face the way you last
   walked, left or right.
3. **Press Space.** A hit makes the eel flash white and back away. Use
   that moment to move.
4. **Don't waste a shot.** You can't fire again until the last one has
   hit or left the screen. Wait until the eel is close enough that you
   can't miss, but not touching you.
5. **Dodge up or down** when spit comes at you. It flies level.
6. Hit it **three times**. The way down opens.

Holding the foghorn also slows the eel. Without it, the eel is as fast
as you are when it gets near, so never go in empty-handed.

Then press **Space** to drop the foghorn.

#### 6. Grotto: take the key

The key is at the **lower right**. Touch it and press **Space**.

Don't go down to the Wreck yet. You have only one hand, and the tower
is still locked.

#### 7. Rocks: open the tower

1. Go **left** to the Cave, **up** to the Sluice, **up** to the Pier,
   and **left** to the Rocks.
2. The crab is still there. Coming from below, wait under its line and
   go up when it has passed.
3. On the Rocks, walk up to the door at the **top middle** with the
   key. It opens with a sound.
4. Press **Space** to drop the key.

You could also let the crab pinch you on purpose. It puts you on the
Rocks at once, and you keep the key.

#### 8. Wreck: take the lens

1. Go back the same way: **right**, **down**, **down**, **right**.
2. The eel is gone. Leave the Grotto through the new opening at the
   **bottom middle**.
3. The pale blue lens is in the bracket on the **upper left**. The
   bracket is open toward the middle of the room.
4. Touch it and press **Space**.

#### 9. Tower: light the lamp

1. Carry the lens back: **up**, **left**, **up**, **up**, **left**.
   The crab shortcut works here too.
2. On the Rocks, go **up** through the open door.
3. Walk up toward the lamp in the upper part of the Tower.

The room glows gold and the winning song plays. **You win!**

Press **F2** to play again.

---

### If something goes wrong

| Problem | Reason |
| --- | --- |
| Space doesn't pick anything up | Stand right on the item, with empty hands |
| Space doesn't fire | You need the foghorn, in the Grotto, with no shot of yours in the air |
| Space drops the foghorn | You are outside the Grotto, or the eel is already dead |
| A gate doesn't open | Bump into it from inside the room, holding the right item: the crank for the Sluice, the key for the Tower |
| You can't go down in the Grotto | The eel is still alive |
| The lamp doesn't light | You need the lens in your hand, not just in the room |
| You can't find an item | It is where you last pressed Space |
| Things flicker | The eel and items in one room share one hardware sprite. This is normal |

---

### Sounds

| Sound | Meaning |
| --- | --- |
| Rising tone | You picked something up |
| Falling tone | You dropped something |
| Short buzz | You fired |
| Hiss | The eel spat |
| Rough tone | You hit the eel |
| Long rumble | The eel is dead |
| Low, falling tone | The crab or the eel got you |
| Long rising tone | A gate or door opened |
| Fifteen-note song | You won |
