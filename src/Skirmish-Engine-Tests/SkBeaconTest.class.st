"
I test the beacons of a map, their holders and the points they score. My duel has a beacon at 2@1, next to Ann.
"
Class {
	#name : 'SkBeaconTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkBeaconTest >> duelWithBeaconsAt: someCells [
	"Ann of red at 1@1 against Bob of blue at 3@1, on two rows with beacons on someCells. Ann plays first."

	| terrain |
	terrain := (SkTerrain rows: #( '00000' '00000' ))
		           beacons: someCells sight: nil;
		           yourself.
	^ SkBattle terrain: terrain fighters: {
			  ((self fighter: 'Ann' team: #red at: 1 @ 1)
				   initiative: 2;
				   yourself).
			  ((self fighter: 'Bob' team: #blue at: 3 @ 1)
				   initiative: 1;
				   yourself) }
]

{ #category : 'building' }
SkBeaconTest >> endTurnsUntilOver: aBattle [

	[ aBattle isOver ] whileFalse: [ aBattle apply: (SkEndTurn fighter: aBattle currentFighter name) ]
]

{ #category : 'tests' }
SkBeaconTest >> testABeaconStaysHeldUntilAnEnemyEndsATurnOnIt [

	| battle |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 2).
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle holderOfBeaconAt: 2 @ 1) equals: #red.
	battle apply: (SkMove fighter: 'Bob' to: 2 @ 1).
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob')))
		equals:
		#( 'Bob takes the beacon at (2@1)' 'Bob ends the turn' 'Team blue scores 1 point, 1 in all' 'Round 3: Ann starts the turn with 6 AP and 3 MP' ).
	self assert: (battle pointsOf: #red) equals: 1.
	self assert: (battle pointsOf: #blue) equals: 1
]

{ #category : 'tests' }
SkBeaconTest >> testACopyHoldsTheSameBeaconsAndPoints [

	| battle copy |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkEndTurn fighter: 'Bob').
	copy := battle copy.
	self assert: (copy holderOfBeaconAt: 2 @ 1) equals: #red.
	self assert: (copy pointsOf: #red) equals: 1.
	self assert: (copy hasTheStateOf: battle).
	copy apply: (SkEndTurn fighter: 'Ann').
	copy apply: (SkEndTurn fighter: 'Bob').
	self assert: (copy pointsOf: #red) equals: 2.
	self assert: (battle pointsOf: #red) equals: 1.
	self deny: (copy hasTheStateOf: battle)
]

{ #category : 'tests' }
SkBeaconTest >> testAFighterThatEndsItsTurnOnABeaconTakesItAndItsTeamScoresAtTheEndOfTheRound [

	| battle |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	self assert: battle beacons asArray equals: { (2 @ 1) }.
	self assert: (battle holderOfBeaconAt: 2 @ 1) isNil.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	self assert: (battle holderOfBeaconAt: 2 @ 1) isNil.
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Ann')))
		equals: #( 'Ann takes the beacon at (2@1)' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: (battle holderOfBeaconAt: 2 @ 1) equals: #red.
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob')))
		equals: #( 'Bob ends the turn' 'Team red scores 1 point, 1 in all' 'Round 2: Ann starts the turn with 6 AP and 3 MP' ).
	self assert: (battle pointsOf: #red) equals: 1.
	self assert: (battle pointsOf: #blue) equals: 0
]

{ #category : 'tests' }
SkBeaconTest >> testAfterTheLastRoundThePointsDecide [
	"Ann takes the beacon in the last rounds: her 6 points win. With nobody holding it, the end is a draw on points."

	| battle |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	[ battle round = (SkBattle maxRounds - 5) ] whileFalse: [ battle apply: (SkEndTurn fighter: battle currentFighter name) ].
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	self endTurnsUntilOver: battle.
	self assert: battle winner equals: #red.
	self assert: battle log last printString equals: 'Team red wins on points in round 50'.
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	self endTurnsUntilOver: battle.
	self assert: battle log last printString equals: 'Draw on points in round 50'
]

{ #category : 'tests' }
SkBeaconTest >> testOutsideApplyBeaconsAndPointsAreReadOnly [

	| battle |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	self should: [ (battle instVarNamed: #points) at: 1 put: 9 ] raise: ModificationForbidden.
	self should: [ (battle instVarNamed: #beaconHolders) at: 1 put: #red ] raise: ModificationForbidden.
	self should: [ battle holderOfBeaconAt: 3 @ 1 ] raise: Error
]

{ #category : 'tests' }
SkBeaconTest >> testTeamsThatReachTheGoalTogetherWithTheSamePointsDraw [

	| battle |
	battle := self duelWithBeaconsAt: {
			          (2 @ 1).
			          (4 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkMove fighter: 'Bob' to: 4 @ 1).
	self endTurnsUntilOver: battle.
	self assert: battle isDraw.
	self assert: battle log last printString equals: 'Draw on points in round 10'
]

{ #category : 'tests' }
SkBeaconTest >> testTheCellsOfTheBeaconsAreLockedInABattleAndTheMapKeepsItsOwn [

	| map battle |
	map := SkArenaMap crossroads.
	battle := (SkMatch red: SkTeam trio blue: SkTeam arcane on: map) newBattle.
	self should: [ battle beacons first setX: 1 setY: 1 ] raise: ModificationForbidden.
	self assert: battle beacons first equals: 5 @ 1.
	self deny: map beacons first isReadOnlyObject.
	self deny: battle beacons first identicalTo: map beacons first
]

{ #category : 'tests' }
SkBeaconTest >> testTheFirstTeamToTheGoalWinsOnPoints [

	| battle |
	battle := self duelWithBeaconsAt: { (2 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	self endTurnsUntilOver: battle.
	self assert: battle winner equals: #red.
	self assert: (battle pointsOf: #red) equals: SkBattle pointsToWin.
	self assert: battle log last printString equals: 'Team red wins on points in round 10'
]
