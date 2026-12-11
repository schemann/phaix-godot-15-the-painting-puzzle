# The Painting Puzzle

Project files for tutorial 15 of the Godot 4 series by Phaix on YouTube (https://www.youtube.com/@Phaix).

Build a painting puzzle for a game like Roblox DOORS in Godot 4: paintings you take off a hook, carry and hang again, an outline on every hook, and a door that opens only when every painting hangs in its own outline. The seed places the puzzle, and every puzzle it makes can be solved.
A painting script with an enum of four shapes, a hook as an Area3D that tells the player's hands it came near, take, hang and swap in three lines, a gallery that checks only when a hook's signal says a painting moved, a door that only rattles until the puzzle is solved, a Fisher-Yates shuffle on its own seeded RandomNumberGenerator, and a shift that keeps every painting out of its outline.

F at a hook swaps what is on the wall with what is in your hands: with empty hands that takes a painting down, at an empty hook it hangs yours, at a full hook the two change places, so take, hang and swap need no case of their own. Every hook shows the outline of the shape that belongs there. A gallery node connects to the changed signal of its four hooks and checks only when a painting moves; when all four are right, the hooks are fixed, the lock clicks and the door opens. A gallery's door only rattles, so a key or a lockpick cannot skip the puzzle. In step 3 the room chain plans the gallery as data on its own stream of the seed, so a gallery moves nothing else of the run. The hook spots and the outlines are shuffled with our own Fisher-Yates shuffle, because Array.shuffle() uses the global random seed. The paintings are the outlines moved along by one to three places, so no painting starts in its own outline and three swaps always solve it. The solvability check from tutorial 4 learns the galleries and plays every one as data: 1000 seeds at both lock chances, no seed with a problem.

## Steps

Every step of the video is its own folder in `steps/`, the exact state at the end of that
part. Open the project in Godot 4.7, then open `steps/<step>/main.tscn` and press F6 to run
that step. The project's main scene is the final step.

| Folder | Part of the video |
|---|---|
| `steps/step_00_start` | Starting point (the final state of tutorial 14) |
| `steps/step_01_carry_and_hang` | Step 1 - Carry and hang |
| `steps/step_02_the_right_arrangement` | Step 2 - The right arrangement |
| `steps/step_03_placed_by_seed` | Step 3 - Placed by seed |

## Controls

- W A S D or the arrow keys walk, and so does the left stick of a gamepad.
- The mouse or the right stick looks around.
- Space or the A button jumps.
- Esc gives the mouse back, and a left click captures it again.
- Hold Shift, or hold the left stick pressed in, to walk slowly.
- V or the left shoulder button shows your body from a second camera above the door, and V again gives the view back.
- Tab or the Back button shows and hides the map.
- R or the Y button starts the run again on the same seed.
- N or the right shoulder button starts a run on the next seed.
- T opens the seed box: type a seed and press Enter to start a run with it, or press Esc to close the box and change nothing. While the box is open, every other key you press goes into it.
- C or the X button copies the seed to the clipboard.
- F3 shows and hides the gizmos: the box of every planned room and its markers, drawn through the walls.
- F4 lifts the camera above the rooms to watch the generator, Enter plans the next room while you watch, and F4 again gives the view back.
- O or the Start button opens the settings. In them, the arrow keys, the d-pad or the left stick move between the rows, left and right change a volume, Enter, Space or the A button turns an effect on or off, and O, Start or Esc closes them.
- Near a closet or a bed, E hides you, and E again brings you back out.
- After a death, E gets you back up once per run, at the entrance of the room you died in.
- Near a dresser or a cupboard, F opens the one you face, and you take what lies inside; F again at an open container takes an item that stayed inside once a slot is free.
- Near a painting hook, F swaps what hangs on the hook you face with what is in your hands: it takes a painting down, hangs the one you carry, or swaps the two.
- From step 2 on, a gallery's door opens when every painting hangs in its own outline; until then, walking into it only rattles it, and its hooks stay fixed once it is solved.
- The keys 1 to 5 use the item in that slot: the flashlight's key turns its beam on and off, a battery's key fills its charge, and the vitamins' key heals you and makes you walk faster for ten seconds.
- Walking into a locked door you have no key for uses a lockpick from any slot; the lockpick's own number key does nothing.
- While you hide, while you are dead and after the run is finished, F does nothing; while you are dead and after the run is finished, the number keys do nothing.

## Tests

```sh
godot --headless --path . -s res://tests/run_tests.gd
```

## Support

Support the channel: https://ko-fi.com/phaix or https://github.com/sponsors/schemann

## License

Code and scenes: MIT (see LICENSE).
The figure and its animations: Animated Characters Protagonists by Kenney (www.kenney.nl), CC0, see character/License.txt.
The sounds (footsteps, doors, lock, key): RPG Audio by Kenney (www.kenney.nl, https://kenney.nl/assets/rpg-audio), CC0, see sounds/CREDITS.md.
