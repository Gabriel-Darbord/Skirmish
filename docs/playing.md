# Playing

`SkGameView open` opens the game on its menu.

## The menu

| Part | What it is |
|---|---|
| Arena | Two teams and a map, with fog or not. Watch the AIs fight, or play one side. |
| The Lamp Company | The story: six missions, each with something else to do. Play your side by hand, or have AIs play it. |
| Win in one round | Puzzles. Start over as often as you like, or see the solution. |
| Challenges | A battle to win by writing better AIs. Nobody plays these by hand. |
| Teams | Build a team, or edit one of yours. |
| Ladder | How strong the teams of the game are. Rate yours against them. |
| Tournament | Every team against every other, on every map. |
| AIs | Make an AI, open the code of any, or read what an AI can do. |

New to the game? Start with the first mission or the first puzzle.

## Before a fight

- A team with reserves loses one to a ban of the other side, then picks three of
  those left.
- To place a fighter, click it, then a start cell. On another of your fighters,
  the two change places. The enemy places its own at the same time.

## A fight

- Fighters play one after the other. A turn has action points (AP) for spells
  and movement points (MP) for walking.
- Click a white cell to walk there. To cast, choose a spell in the panel, then
  click a blue cell. In a pale blue cell, the spell reaches but cannot be cast,
  often because something is in the way. End turn passes to the next fighter.
- Before you click, the board shows what will happen: the way you walk and its
  cost, the HP each fighter loses or gains, who dies, and where a push, a pull
  or a leap ends.
- To see behind a hill, turn the board left or right, or look at it from above:
  the buttons are over the board. From above, a number is a cell's height, and a
  dark edge is a cliff.
- The wedge at a fighter's feet shows where it looks. Stab and Ambush, the
  rogue's, hit harder from behind. A fighter turns as it walks or casts.
- R3 on a cell: a fighter arrives there as round 3 starts, or next to it when
  someone stands there. A side with nobody left gets its next ones at once.
- Point at a fighter to read its HP, points, statuses and spells, and to see
  where it can walk on its next turn. This works while AIs play too.
- The figures under the board are in the order they play. Point at one, or
  click it, as you would on the board.
- The panel gives your orders when there is more to do than to defeat
  everyone. A diamond on the board marks a cell to reach, a ring a beacon.
- A team that holds beacons gets points each round, and wins with ten.
- In a long fight, from round 12 or later on a large map, everyone tires and
  loses HP.

| Key | What it does |
|---|---|
| 1 to 9 | Choose a spell, or put it away |
| Escape, or a right click | Put the chosen spell away |
| Return | End the turn |
| Left, Right | Turn the board |
| T | See the board from above, or not |
| N | Show the names, or only the HP |

### Heights and pushes

A line on the side of a cliff marks each level.

- A walk climbs or drops one level at a time. A higher step is a cliff: look for
  the way up.
- A leap climbs two levels, and comes down from any height unharmed.
- A push stops at a wall, a cliff, water, another fighter or the edge of the map.
  It then deals 1 damage for each cell left.
- Pushed or pulled off a cliff, a fighter falls, and loses 2 HP for each level
  past the first.

### Watching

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
