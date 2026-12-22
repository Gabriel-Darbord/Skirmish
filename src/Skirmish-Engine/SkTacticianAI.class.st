"
I try plans on copies of the battle and play the one that leaves it best for my team. A plan is a cast, from where I stand, after a walk or after a leap. In a battle with aims, being nearer to one of my team's is worth HP too. When no plan helps, I take my place: where an aim sends me, on a beacon my team does not hold if I can reach one, else at the reach of my damaging spells from the nearest enemy, or near my allies if I heal. A turn where I would do nothing, I walk toward the nearest enemy.

In fog, I remember in lastSeen where I last saw each enemy. When I see none, I go where I last saw one, or I scout.

I use only what SkTurn offers every AI: after: tries actions on a copy of the battle, act: plays one.
"
Class {
	#name : 'SkTacticianAI',
	#superclass : 'SkAI',
	#instVars : [
		'lastSeen'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'scoring' }
SkTacticianAI class >> statusWorths [
	"What a status of each kind is worth to the fighter that has it, in HP, as a block that takes the status and the fighter: a shield as much as it absorbs, poison and regen as what they will take or give (regen no more than the HP the fighter lacks), might and weakness as two hits a turn, haste and slow as a cell a point, and rooted as three cells a turn."

	^ Dictionary newFrom: {
			  (#shield -> [ :status :fighter | status amount ]).
			  (#regen -> [ :status :fighter | status amount * status turns min: fighter maxHp - fighter hp ]).
			  (#poison -> [ :status :fighter | (status amount * status turns min: fighter hp) negated ]).
			  (#might -> [ :status :fighter | 2 * status amount * status turns ]).
			  (#weak -> [ :status :fighter | -2 * status amount * status turns ]).
			  (#haste -> [ :status :fighter | status amount * status turns ]).
			  (#slow -> [ :status :fighter | status amount negated * status turns ]).
			  (#rooted -> [ :status :fighter | -3 * status turns ]) }
]

{ #category : 'scoring' }
SkTacticianAI >> balanceOf: aBattle for: aTeam [
	"How far ahead aTeam is in aBattle, between two turns: the worth of its living fighters minus that of the others, of the beacons the teams hold, and of what is done of the aims."

	^ aBattle beacons
		  inject: (self worthOfFightersIn: aBattle for: aTeam) + (self worthOfAimsIn: aBattle for: aTeam)
		  into: [ :sum :cell | sum + (self worthOfBeaconHeldBy: (aBattle holderOfBeaconAt: cell) for: aTeam) ]
]

{ #category : 'planning' }
SkTacticianAI >> castsIn: aBattle in: aTurn [
	"The casts that aBattle would take from me, other than leaps, at the cells where a cast changes something (see cellsWorthHitting:in:by:)."

	| me |
	me := aBattle fighterNamed: aTurn me name.
	^ Array streamContents: [ :stream |
			  me spells do: [ :spell |
					  (spell isLeap not and: [ spell cost <= me ap ]) ifTrue: [
							  (self cellsWorthHitting: spell in: aBattle by: me) do: [ :cell |
									  | cast |
									  cast := aTurn actionToCast: spell name at: cell.
									  (aBattle isLegal: cast) ifTrue: [ stream nextPut: cast ] ] ] ] ]
]

{ #category : 'moving' }
SkTacticianAI >> cellsAwayOf: aCell in: aTurn [
	"How many cells aCell is from where I would like to stand. A fighter that heals stays within reach of its nearest ally. Any other fighter keeps the nearest enemy at the reach of its damaging spells; a fighter that hits only next to it counts the steps of the walk."

	| terrain heal reach enemy |
	terrain := aTurn battle terrain.
	heal := (aTurn spells select: [ :each | each isHealing ]) inject: 0 into: [ :most :each | most max: each maxRange ].
	(heal > 0 and: [ aTurn allies isNotEmpty ]) ifTrue: [
		^ (terrain distanceFrom: aCell to: (aTurn nearest: aTurn allies) position) - heal max: 0 ].
	reach := (aTurn spells select: [ :each | each isDamaging ]) inject: 1 into: [ :most :each | most max: each maxRange ].
	enemy := (aTurn current: (aTurn nearest: aTurn enemies)) position.
	reach = 1 ifTrue: [ ^ (self stepsFrom: aCell to: enemy on: terrain) - 1 ].
	^ ((terrain distanceFrom: aCell to: enemy) - reach) abs
]

{ #category : 'planning' }
SkTacticianAI >> cellsWorthHitting: aSpell in: aBattle by: aFighter [
	"The cells where aFighter's cast of aSpell changes something: the cells of the living fighters, and their neighbours for a spell with an area."

	| cells |
	cells := OrderedCollection new.
	aBattle livingFighters do: [ :each |
			cells addIfNotPresent: each position.
			aSpell area > 0 ifTrue: [ (aBattle terrain neighboursOf: each position) do: [ :cell | cells addIfNotPresent: cell ] ] ].
	^ cells
]

{ #category : 'moving' }
SkTacticianAI >> closeInAmong: someCells in: aTurn [
	"I did nothing this turn, as when a tree hides an enemy I stand at reach of: walk toward it rather than wait. A fighter that heals stays by its allies."

	| terrain enemy |
	(aTurn isOver or: [ aTurn battle actionsThisTurn > 0 ]) ifTrue: [ ^ self ].
	(aTurn allies isNotEmpty and: [ aTurn spells anySatisfy: [ :each | each isHealing ] ]) ifTrue: [ ^ self ].
	terrain := aTurn battle terrain.
	enemy := (aTurn current: (aTurn nearest: aTurn enemies)) position.
	self
		stand: 'stand'
		among: someCells
		in: aTurn
		by: [ :cell | self stepsFrom: cell to: enemy on: terrain ]
]

{ #category : 'scoring' }
SkTacticianAI >> damagePerTurnOf: aFighter [
	"The damage of its best damaging spell, cast as often as its AP allow. A spell of no cost counts as one of 1 AP."

	^ aFighter spells inject: 0 into: [ :most :each |
			  each isDamaging
				  ifTrue: [ most max: aFighter maxAp // (each cost max: 1) * each damage ]
				  ifFalse: [ most ] ]
]

{ #category : 'moving' }
SkTacticianAI >> goalsIn: aTurn [
	"The cells an aim of my team asks me to reach."

	| me |
	me := aTurn me.
	^ (aTurn aims select: [ :each | each asks: me ]) flatCollect: [ :each | each cells ]
]

{ #category : 'initialization' }
SkTacticianAI >> initialize [

	super initialize.
	lastSeen := OrderedDictionary new
]

{ #category : 'planning' }
SkTacticianAI >> playBestPlanIn: aTurn [
	"Play the plan that leaves the battle best for my team, if it leaves it better than it is now. Note on the board where it casts, and how much better it leaves the battle. Answer whether I played one."

	| now scored best |
	now := self worthOf: aTurn battle in: aTurn.
	scored := (self scoredPlansIn: aTurn) select: [ :each | each value > now ].
	scored ifEmpty: [ ^ false ].
	best := scored detectMax: [ :each | each value ].
	aTurn note: '+' , (best value - now) rounded printString at: best key last cell.
	best key do: [ :each | aTurn act: each ].
	^ true
]

{ #category : 'playing' }
SkTacticianAI >> playTurn: aTurn [

	self rememberEnemiesIn: aTurn.
	[ self playBestPlanIn: aTurn ] whileTrue.
	self takePlaceIn: aTurn
]

{ #category : 'moving' }
SkTacticianAI >> rememberEnemiesIn: aTurn [
	"Note where I see each enemy now. Forget the dead, and the places I see empty."

	| seen |
	seen := aTurn seenCells.
	lastSeen keys do: [ :name |
			((aTurn battle fighters anySatisfy: [ :each | each name = name and: [ each isAlive not ] ]) or: [
				 seen includes: (lastSeen at: name) ]) ifTrue: [ lastSeen removeKey: name ] ].
	aTurn enemies do: [ :each | lastSeen at: each name put: each position ]
]

{ #category : 'planning' }
SkTacticianAI >> scoredPlansIn: aTurn [
	"Each plan, as its actions -> the worth of the battle it leaves."

	^ Array streamContents: [ :stream |
			  self startsIn: aTurn do: [ :ways :start |
					  (self castsIn: start in: aTurn) do: [ :cast |
							  | future |
							  future := start copy.
							  future apply: cast.
							  stream nextPut: ways , { cast } -> (self worthOf: future in: aTurn) ] ] ]
]

{ #category : 'moving' }
SkTacticianAI >> searchIn: aTurn [
	"I see no enemy: walk toward the nearest place where I last saw one, else scout."

	lastSeen ifEmpty: [ ^ self scoutIn: aTurn ].
	(lastSeen values detectMin: [ :each | aTurn distanceToCell: each ]) in: [ :place |
			aTurn note: 'last seen' at: place.
			aTurn moveTowardCell: place ]
]

{ #category : 'moving' }
SkTacticianAI >> stand: aString among: someCells in: aTurn by: aBlock [
	"Move to the one of someCells for which aBlock answers the least, unless it is no better than where I am, and note aString there."

	| best |
	best := { aTurn me position } , someCells detectMin: aBlock.
	best = aTurn me position ifTrue: [ ^ self ].
	aTurn note: aString at: best.
	aTurn moveTo: best
]

{ #category : 'planning' }
SkTacticianAI >> startsIn: aTurn do: aBlock [
	"Give aBlock each place I may cast from: the actions that take me there, and the battle they leave. Where I stand comes first, then each walk, then each leap."

	aBlock value: #(  ) value: aTurn battle.
	aTurn destinations do: [ :cell |
			| walk |
			walk := aTurn actionToMoveTo: cell.
			aBlock value: { walk } value: (aTurn after: { walk }) ].
	aTurn spells select: [ :each | each isLeap ] thenDo: [ :spell |
			(aTurn cellsToCast: spell name) do: [ :cell |
					| leap |
					leap := aTurn actionToCast: spell name at: cell.
					aBlock value: { leap } value: (aTurn after: { leap }) ] ]
]

{ #category : 'moving' }
SkTacticianAI >> stepsFrom: aCell to: anotherCell on: aTerrain [
	"The steps of the shortest walk from aCell to anotherCell, fighters left aside."

	| reached frontier steps |
	reached := Set with: aCell.
	frontier := { aCell }.
	steps := 0.
	[ frontier isEmpty ] whileFalse: [
			(frontier includes: anotherCell) ifTrue: [ ^ steps ].
			frontier := Array streamContents: [ :stream |
					            frontier do: [ :cell |
							            (aTerrain neighboursOf: cell) do: [ :each |
									            ((aTerrain canStepFrom: cell to: each) and: [ (reached includes: each) not ]) ifTrue: [
											            reached add: each.
											            stream nextPut: each ] ] ] ].
			steps := steps + 1 ].
	^ aTerrain distanceFrom: aCell to: anotherCell
]

{ #category : 'moving' }
SkTacticianAI >> stepsFrom: aCell toNearestOf: someCells on: aTerrain [

	^ (someCells collect: [ :each | self stepsFrom: aCell to: each on: aTerrain ]) min
]

{ #category : 'moving' }
SkTacticianAI >> takePlaceIn: aTurn [
	"With MP left, go toward the cells an aim asks me to reach. Else stay on a beacon my team does not hold, or end my turn on one I can reach. Else move to the cell nearest to where I would like to stand (see cellsAwayOf:in:), staying put on a tie. Never go onto a ground that would harm me, be it a beacon's. When I see no enemy, search. With nothing done, close in. Note it on the board."

	| safe goals |
	(aTurn isOver or: [ aTurn me mp = 0 ]) ifTrue: [ ^ self ].
	safe := (aTurn destinations reject: [ :each | aTurn battle isHarmful: each for: aTurn me team ]) asArray.
	goals := self goalsIn: aTurn.
	goals ifNotEmpty: [
			^ self
				  stand: 'goal'
				  among: safe
				  in: aTurn
				  by: [ :cell | self stepsFrom: cell toNearestOf: goals on: aTurn battle terrain ] ].
	(aTurn beaconsToTake includes: aTurn me position) ifTrue: [ ^ self ].
	safe
		detect: [ :each | aTurn beaconsToTake includes: each ]
		ifFound: [ :beacon |
				aTurn note: 'take' at: beacon.
				^ aTurn moveTo: beacon ]
		ifNone: [ ].
	self rememberEnemiesIn: aTurn.
	aTurn enemies ifEmpty: [ ^ self searchIn: aTurn ].
	self
		stand: 'stand'
		among: safe
		in: aTurn
		by: [ :cell | self cellsAwayOf: cell in: aTurn ].
	self closeInAmong: safe in: aTurn
]

{ #category : 'scoring' }
SkTacticianAI >> worthOf: aBattle in: aTurn [
	"How good aBattle is for my team: the worth of its living fighters minus that of the enemies, of the beacons and of the aims, and 1000 more for a win or less for a loss."

	| me worth |
	me := aBattle fighterNamed: aTurn me name.
	worth := (self worthOfFightersIn: aBattle for: me team) + (self worthOfBeaconsIn: aBattle for: me)
	         + (self worthOfAimsIn: aBattle for: me team).
	aBattle winner = me team ifTrue: [ ^ worth + 1000 ].
	(aBattle isOver and: [ aBattle isDraw not ]) ifTrue: [ ^ worth - 1000 ].
	^ worth
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfAimsIn: aBattle for: aTeam [
	"What is done of the aims is worth to aTeam: 30 for a whole one of its own, less for one of the other team's."

	^ aBattle aims inject: 0 into: [ :sum :each |
			  | worth |
			  worth := 30 * (each progressIn: aBattle).
			  each team = aTeam
				  ifTrue: [ sum + worth ]
				  ifFalse: [ sum - worth ] ]
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfAlly: aFighter [
	"What a fighter of my team, me included, is worth to me (see worthOfFighter:)."

	^ self worthOfFighter: aFighter
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfBeaconHeldBy: aTeamOrNil for: aTeam [
	"A beacon is worth 6 to the team that holds it, which is what the other team misses. One that nobody holds is worth nothing."

	aTeamOrNil ifNil: [ ^ 0 ].
	^ aTeamOrNil = aTeam
		  ifTrue: [ 6 ]
		  ifFalse: [ -6 ]
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfBeaconsIn: aBattle for: aFighter [
	"What the beacons are worth to aFighter's team. One that aFighter stands on counts as its team's, since it takes it as its turn ends."

	^ aBattle beacons inject: 0 into: [ :sum :cell |
			  | holder |
			  holder := aFighter position = cell
				            ifTrue: [ aFighter team ]
				            ifFalse: [ aBattle holderOfBeaconAt: cell ].
			  sum + (self worthOfBeaconHeldBy: holder for: aFighter team) ]
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfEnemy: aFighter [
	"What an enemy is worth to its team, so what its loss is worth to me (see worthOfFighter:)."

	^ self worthOfFighter: aFighter
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfFighter: aFighter [
	"Its HP, and more for being alive: 10 and the damage it can deal in a turn, which falls faster as it nears death. So a hit on a wounded enemy is worth more than the same hit on a fresh one, and so is a heal on a wounded ally. Its statuses add to it or take from it."

	| alive |
	alive := 10 + (self damagePerTurnOf: aFighter).
	^ aFighter hp + (alive * (aFighter hp / aFighter maxHp) sqrt) + (self worthOfStatusesOf: aFighter)
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfFightersIn: aBattle for: aTeam [
	"The worth of the living fighters of aTeam minus that of the others."

	^ aBattle livingFighters inject: 0 into: [ :sum :each |
			  each team = aTeam
				  ifTrue: [ sum + (self worthOfAlly: each) ]
				  ifFalse: [ sum - (self worthOfEnemy: each) ] ]
]

{ #category : 'scoring' }
SkTacticianAI >> worthOfStatusesOf: aFighter [
	"What its statuses are worth, in HP (see statusWorths)."

	^ aFighter statuses inject: 0 into: [ :sum :each | sum + ((self class statusWorths at: each kind) value: each value: aFighter) ]
]
