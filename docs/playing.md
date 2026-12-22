# Playing

`SkGameView open` opens the game on its menu.

## The menu

| Part | What it is |
|---|---|
| Arena | Two teams and a map, with fog or not. Watch the AIs fight, or play one side. |
| The Lamp Company | The story: six missions, each with something else to do. Play them by hand, or send your AIs. |
| Win in one round | Puzzles. Start over as often as you like, or see the solution. |
| Challenges | A battle to win by writing better AIs. Nobody plays these by hand. |
| Teams | Build a team, or edit one of yours. |
| Ladder | How strong the teams of the game are. Rate yours against them. |
| Tournament | Every team against every other, on every map. |
| AIs | Make an AI, open the code of any, or read what an AI can do. |

New to the game? Start with the first mission or the first puzzle.

## A fight

- Fighters play one after the other. A turn has action points (AP) for spells
  and movement points (MP) for walking.
- Choose Move or a spell in the panel. The board tints the cells where you can
  use it: click one. End turn passes to the next fighter.
- The panel gives your orders when there is more to do than to defeat
  everyone. A diamond on the board marks a cell to reach, a ring a beacon.
- A team that holds beacons gets points each round, and wins with ten.
- In a long fight, from round 12 or later on a large map, everyone tires and
  loses HP.

When you watch AIs, you can pause, step, go back, and play on from any turn.
Debug opens the Pharo debugger inside an AI's turn.

Code and the debugger open in Pharo's own window, which comes before the game's.
Click the game's window to go back to it.

## Saving

Your progress, your AIs and your teams live in the Pharo image: save the image
to keep them. To take your code elsewhere, commit its package with Iceberg.
New AIs go in the package `MyAIs`.

## Updating

In Iceberg, Pharo's Git browser, pull Tactics, then Skirmish. The image takes the
new code and keeps your AIs and teams.

## Loading less

The baseline has groups: `Core` is the engine, without a window or Bloc;
`Tests`, `View` and `ViewTests` are the rest. For fights without a window:

```smalltalk
Metacello new
	baseline: 'Skirmish';
	repository: 'github://Gabriel-Darbord/Skirmish:main/src';
	load: 'Core'.
```

## Changing the game

Clone Skirmish and Tactics side by side, and load Skirmish from its checkout,
with `repository: 'tonel:///path/to/Skirmish/src'`. It then takes the Tactics
next to it instead of the one on GitHub, so that you can change both.
