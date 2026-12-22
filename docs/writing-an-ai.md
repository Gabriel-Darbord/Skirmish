# Writing an AI

## Your first AI

Press New AI in the menu. It makes a class that already plays, and opens it in
Pharo's browser, in Pharo's own window. An AI is a subclass of `SkAI` with one method, `playTurn:`:

```smalltalk
MyAI1 >> playTurn: aTurn
	| foe |
	aTurn enemies ifEmpty: [ ^ self scoutIn: aTurn ].
	foe := aTurn nearest: aTurn enemies.
	(aTurn canCast: 'Strike' on: foe) ifFalse: [ aTurn moveToward: foe ].
	[ aTurn canCast: 'Strike' on: foe ] whileTrue: [ aTurn cast: 'Strike' on: foe ]
```

Change it, then try it in a challenge or a mission: choose it there in the list
next to a fighter. The first sentence of the class comment shows in that list. A
change applies at the next fight.

## What a turn offers

`aTurn` is an `SkTurn`; its class comment lists every message.

- **Look:** `me`, `enemies`, `allies`, `nearest:`, `weakest:`, `distanceTo:`,
  `spells`, `canCast:on:`, `destinations`, `beacons`, `aims`, `arrivals`.
- **Act:** `moveTo:`, `moveToward:`, `moveAwayFrom:`, `cast:on:`, `cast:at:`,
  `endTurn`.
- **Plan:** `actionToCast:at:` and `actionToMoveTo:` make actions without
  playing them. `after:` answers a copy of the battle once they are played.
- **Explain:** `say:` writes in the panel, `note:at:` on the board.

`aTurn battle` is a copy of the battle: ask it anything, you cannot break the
fight. Its `terrain` knows the map: `heightAt:`, `canStepFrom:to:`,
`climbFrom:to:`. Where a push ends, and what a crash or a fall costs, `after:`
tells (see [the rules](playing.md#heights-and-pushes)).

## The rules

- A turn has one second to think, and a reserve of five more for the battle.
- An illegal action or an error ends the turn. Ask `canCast:on:` or
  `canMoveTo:` first.
- Instance variables last from one turn to the next. Keep the names of
  fighters there, not the fighters.
- Do not use `Random`, the clock or class variables: the same battle must give
  the same fight.

## Your team

New team in the menu opens the team builder: three characters, each with a
kit, spells, attributes and an AI. A team may have up to five, and a coach who
picks the three that fight. The builder writes a method that you can also write
by hand:

```smalltalk
MyTeams class >> firstTeam
	<skirmishTeam>
	^ SkTeam named: 'First team' characters: {
		(SkCharacter named: 'Kara' kit: SkKit warrior ai: MyAI1).
		(SkCharacter named: 'Sol' kit: SkKit mage ai: SkMageAI).
		(SkCharacter named: 'Mira' kit: SkKit cleric ai: SkHealerAI) }
```

Rate it on the ladder to see where it stands.

## Examples to read

`SkBruteAI` is the simplest, `SkMageAI` and `SkHealerAI` follow a few rules,
and `SkTacticianAI` tries its plans before it plays one.
