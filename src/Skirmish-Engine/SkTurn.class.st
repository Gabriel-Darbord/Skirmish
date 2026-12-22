"
I am what an AI plays its fighter's turn through (see SkAI).

My battle is a copy of the real one: ask it anything a battle answers, or try actions on a copy of it to look ahead. After each action, I apply the same action to my copy, so the fighters an AI holds show their new HP and cells.

Reading: me, battle, round, enemies, allies, arrivals, nearest:, weakest:, distanceTo:, distanceToCell:, spellNamed:, canCast:at:, canCast:on:, canMoveTo:, destinations, cellsToCast:, fightersHitBy:at:.
Planning: actionToCast:at: and actionToMoveTo: make actions without playing them; after: answers a copy of the battle as it would be after some actions (see SkTacticianAI). timeLeft says how long the AI may still think: a search can stop before it runs out.
Acting: moveTo:, moveToward:, moveAwayFrom:, cast:at:, cast:on:, act: (an action made as above), endTurn.
Showing what the AI thinks: say: writes in the panel; note:at: and note:on: write a short note on a cell of the board. They change nothing in the battle.

An action is applied to the real battle at once. An illegal one ends the turn: ask canCast:at: or canMoveTo: first. Messages that take a fighter look it up by name in my copy, so a fighter from an earlier turn will do. The battle applies a copy of each action, made of its own objects: an SkCast, an SkMove or an SkEndTurn; any other stops the AI.

My link is the TacAIRunner that applies my actions in the battle's process. It tells me, as I start, how long the AI may think in this turn: its time limit and what is left of its reserve for the battle.
"
Class {
	#name : 'SkTurn',
	#superclass : 'Object',
	#instVars : [
		'fighterName',
		'battle',
		'link',
		'isOver',
		'timeLimit',
		'startedAt'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'instance creation' }
SkTurn class >> fighter: aName battle: aBattle link: aRunner [
	"aBattle is the AI's copy; aRunner applies its actions to the real battle."

	^ self new setFighterName: aName battle: aBattle link: aRunner
]

{ #category : 'acting' }
SkTurn >> act: anAction [
	"Have the battle apply anAction now, then apply it to my copy too. Stop the AI if its turn is over: in fog, the copy may not show whose turn it is. Make anAction with actionToCast:at: or actionToMoveTo:, or as an SkAction."

	| copy |
	self isOver ifTrue: [ ^ TacTurnOver signal ].
	copy := link request: (Message selector: #apply: argument: anAction).
	self catchUp: anAction with: copy.
	(copy isOver or: [ copy currentFighter name ~= fighterName or: [ link isTurnOver ] ]) ifTrue: [
			isOver := true.
			TacTurnOver signal ]
]

{ #category : 'planning' }
SkTurn >> actionToCast: aSpellName at: aCell [

	^ SkCast fighter: fighterName spell: aSpellName at: aCell
]

{ #category : 'planning' }
SkTurn >> actionToMoveTo: aCell [

	^ SkMove fighter: fighterName to: aCell
]

{ #category : 'planning' }
SkTurn >> after: someActions [
	"A copy of the battle as it would be after someActions, applied in order. An illegal one changes nothing. Weigh a plan with it before you act."

	| future |
	future := battle copy.
	someActions do: [ :each | future apply: each ].
	^ future
]

{ #category : 'reading' }
SkTurn >> aims [
	"The ways to win besides being the last team standing: none in the arena (see SkAim). My battle has all it takes to ask them: anAim progressIn: self battle."

	^ battle aims
]

{ #category : 'reading' }
SkTurn >> allies [
	"The living fighters of my team but me, in turn order."

	^ (battle alliesOf: self me) copyWithout: self me
]

{ #category : 'reading' }
SkTurn >> arrivals [
	"The fighters still to come, each with its round, cell and fighter (see SkArrival). In fog, those of my team only."

	^ battle arrivals
]

{ #category : 'reading' }
SkTurn >> battle [
	"A copy of the battle, up to date: read it, or try actions on a copy of it."

	^ battle
]

{ #category : 'reading' }
SkTurn >> beacons [
	"The cells of the map's beacons. Ask my battle who holds each: holderOfBeaconAt:."

	^ battle beacons
]

{ #category : 'reading' }
SkTurn >> beaconsToTake [
	"The beacons my team does not hold: ending my turn on one takes it."

	^ battle beacons reject: [ :each | (battle holderOfBeaconAt: each) = self me team ]
]

{ #category : 'reading' }
SkTurn >> canCast: aSpellName at: aCell [
	"Whether the battle would take this cast now."

	^ battle isLegal: (SkCast fighter: fighterName spell: aSpellName at: aCell)
]

{ #category : 'reading' }
SkTurn >> canCast: aSpellName on: aFighter [
	"Whether aFighter is alive and the battle would take a cast at its cell now."

	| target |
	target := self current: aFighter.
	^ target isAlive and: [ self canCast: aSpellName at: target position ]
]

{ #category : 'reading' }
SkTurn >> canMoveTo: aCell [
	"Whether the battle would take this move now."

	^ battle isLegal: (SkMove fighter: fighterName to: aCell)
]

{ #category : 'acting' }
SkTurn >> cast: aSpellName at: aCell [

	self act: (self actionToCast: aSpellName at: aCell)
]

{ #category : 'acting' }
SkTurn >> cast: aSpellName on: aFighter [

	self cast: aSpellName at: (self current: aFighter) position
]

{ #category : 'private' }
SkTurn >> catchUp: anAction with: aCopy [
	"Apply anAction to my copy, so that the fighters the AI holds show what it did. Take aCopy, the battle as it is now, if mine differs, as when the AI changed it."

	battle apply: anAction.
	(battle hasTheStateOf: aCopy) ifFalse: [ battle := aCopy ]
]

{ #category : 'reading' }
SkTurn >> cellsToCast: aSpellName [
	"The cells I may cast aSpellName at now, in reading order."

	| spell cells |
	spell := self spellNamed: aSpellName.
	cells := OrderedCollection new.
	battle terrain cellsDo: [ :cell |
		((self distanceToCell: cell) <= spell maxRange and: [ self canCast: aSpellName at: cell ]) ifTrue: [ cells add: cell ] ].
	^ cells asArray
]

{ #category : 'reading' }
SkTurn >> current: aFighter [
	"aFighter as my copy has it now, found by its name."

	^ battle fighterNamed: aFighter name
]

{ #category : 'reading' }
SkTurn >> destinations [
	"The cells I may move to now, in reading order."

	^ battle destinationsOf: self me
]

{ #category : 'reading' }
SkTurn >> distanceTo: aFighter [
	"In cells along the grid."

	^ self distanceToCell: (self current: aFighter) position
]

{ #category : 'reading' }
SkTurn >> distanceToCell: aCell [
	"In cells along the grid."

	^ battle terrain distanceFrom: self me position to: aCell
]

{ #category : 'acting' }
SkTurn >> endTurn [

	self act: (SkEndTurn fighter: fighterName)
]

{ #category : 'reading' }
SkTurn >> enemies [
	"The living enemies, in turn order."

	^ battle enemiesOf: self me
]

{ #category : 'reading' }
SkTurn >> fightersHitBy: aSpellName at: aCell [
	"The living fighters a cast of my spell at aCell would hit, in turn order, whether I may cast it there or not."

	^ battle fightersHitBy: (self spellNamed: aSpellName) at: aCell
]

{ #category : 'reading' }
SkTurn >> inReachOf: aSpellName among: someFighters [
	"Those of someFighters I may cast aSpellName on now, in their order."

	^ someFighters select: [ :each | self canCast: aSpellName on: each ]
]

{ #category : 'reading' }
SkTurn >> isOver [
	"Whether my turn is over: I can no longer act."

	link isTurnOver ifTrue: [ isOver := true ].
	^ isOver
]

{ #category : 'reading' }
SkTurn >> me [

	^ battle fighterNamed: fighterName
]

{ #category : 'acting' }
SkTurn >> moveAwayFrom: aFighter [
	"Move to the cell farthest from aFighter along the grid that I can reach, if it is farther than where I stand. Ties go to the shorter walk, then to reading order."

	| from distanceOf farther farthest |
	from := (self current: aFighter) position.
	distanceOf := [ :cell | battle terrain distanceFrom: cell to: from ].
	farther := self destinations select: [ :each | (distanceOf value: each) > (distanceOf value: self me position) ].
	farther ifEmpty: [ ^ self ].
	farthest := (farther collect: distanceOf) max.
	self moveTo: ((farther select: [ :each | (distanceOf value: each) = farthest ]) detectMin: [ :each | self walkTo: each ])
]

{ #category : 'acting' }
SkTurn >> moveTo: aCell [

	self act: (self actionToMoveTo: aCell)
]

{ #category : 'acting' }
SkTurn >> moveToward: aFighter [
	"Walk the shortest path to a cell next to aFighter, as far as my MP go. Do nothing when no path leads there, or when I stand there already."

	battle
		pathFor: self me
		toward: (self current: aFighter)
		ifFound: [ :path | self walkAlong: path ]
		ifNone: [ ]
]

{ #category : 'acting' }
SkTurn >> moveTowardCell: aCell [
	"Walk the shortest path to aCell, as far as my MP go. Do nothing when no path leads there."

	battle
		pathFor: self me
		to: aCell
		ifFound: [ :path | self walkAlong: path ]
		ifNone: [ ]
]

{ #category : 'reading' }
SkTurn >> nearest: someFighters [
	"The fighter nearest to me along the grid. Ties go to the first in someFighters."

	someFighters ifEmpty: [ ^ self error: 'nearest: needs at least one fighter' ].
	^ someFighters detectMin: [ :each | self distanceTo: each ]
]

{ #category : 'acting' }
SkTurn >> note: anObject at: aCell [
	"Write anObject, as a short text, on aCell of the board: what I make of that cell, such as a score or a plan. The board shows it until the next turn starts; it stays out of the log. Once my turn is over, it is dropped."

	self isOver ifTrue: [ ^ self ].
	link post: (Message selector: #note:at: arguments: {
				 anObject asString.
				 aCell })
]

{ #category : 'acting' }
SkTurn >> note: anObject on: aFighter [
	"Write anObject, as a short text, on the cell where aFighter stands now."

	self note: anObject at: (self current: aFighter) position
]

{ #category : 'reading' }
SkTurn >> round [

	^ battle round
]

{ #category : 'acting' }
SkTurn >> say: aString [
	"Show aString in the panel, out of the log: say why I do what I do. Once my turn is over, it is dropped."

	self isOver ifTrue: [ ^ self ].
	link post: (Message selector: #say: argument: aString asString)
]

{ #category : 'reading' }
SkTurn >> seenCells [
	"The cells my team sees: all of them, unless the map has fog. My battle holds only the enemies on them."

	^ battle cellsSeenBy: self me team
]

{ #category : 'initialization' }
SkTurn >> setFighterName: aName battle: aBattle link: aRunner [

	fighterName := aName.
	battle := aBattle.
	link := aRunner.
	isOver := false.
	timeLimit := aRunner thinkingTime.
	startedAt := Time millisecondClockValue
]

{ #category : 'reading' }
SkTurn >> spellNamed: aSpellName [

	^ self me spellNamed: aSpellName ifNone: [
			  self error: ('{1} has no spell named {2}' format: {
						   fighterName.
						   aSpellName }) ]
]

{ #category : 'reading' }
SkTurn >> spells [
	"My spells."

	^ self me spells
]

{ #category : 'reading' }
SkTurn >> timeLeft [
	"How long my AI may still think in this turn, as a Duration: its time limit and what is left of its reserve, less the time since the turn began, and none once the turn is over. It reads a little low, as the battle does not count the time it takes to answer my requests: a search that stops near zero stays in time."

	self isOver ifTrue: [ ^ Duration zero ].
	^ timeLimit - (Time millisecondsSince: startedAt) milliSeconds max: Duration zero
]

{ #category : 'private' }
SkTurn >> walkAlong: aPath [
	"Walk aPath as far as my MP go."

	| steps |
	steps := aPath size min: self me mp.
	steps > 0 ifTrue: [ self moveTo: (aPath at: steps) ]
]

{ #category : 'private' }
SkTurn >> walkTo: aCell [
	"The number of steps of my walk to aCell, which I can reach."

	^ battle
		  pathFor: self me
		  to: aCell
		  ifFound: [ :walk | walk size ]
		  ifNone: [ Float infinity ]
]

{ #category : 'reading' }
SkTurn >> weakest: someFighters [
	"The fighter with the fewest HP. Ties go to the first in someFighters."

	someFighters ifEmpty: [ ^ self error: 'weakest: needs at least one fighter' ].
	^ someFighters detectMin: [ :each | (self current: each) hp ]
]
