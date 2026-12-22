"
I test the fighters that join a battle after its start (SkArrival).
"
Class {
	#name : 'SkArrivalTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'running' }
SkArrivalTest >> arrival: aName team: aTeam at: aCell round: aNumber [

	^ SkArrival of: (self fighter: aName team: aTeam at: aCell) inRound: aNumber
]

{ #category : 'running' }
SkArrivalTest >> duelOn: rows with: someArrivals [
	"The duel of duelOn:, with fighters still to come."

	| duel |
	duel := {
		        ((self fighter: 'Ann' team: #red at: 1 @ 1)
			         initiative: 2;
			         yourself).
		        ((self fighter: 'Bob' team: #blue at: 3 @ 1)
			         initiative: 1;
			         yourself) }.
	^ SkBattle
		  terrain: (SkTerrain rows: rows)
		  fighters: duel
		  aims: #(  )
		  arrivals: someArrivals
]

{ #category : 'running' }
SkArrivalTest >> passRoundIn: aBattle [
	"End turns until the next round starts, and answer the events of its first."

	| round events |
	round := aBattle round.
	[
		events := aBattle apply: (SkEndTurn fighter: aBattle currentFighter name).
		aBattle round > round or: [ aBattle isOver ] ] whileFalse.
	^ events
]

{ #category : 'tests' }
SkArrivalTest >> testACopyBringsItsOwnFighters [

	| battle copy |
	battle := self duelOn: #( '00000' ) with: { (self
			           arrival: 'Cat'
			           team: #blue
			           at: 5 @ 1
			           round: 2) }.
	copy := battle copy.
	self assert: (copy hasTheStateOf: battle).
	self passRoundIn: copy.
	self assert: copy fighters size equals: 3.
	self deny: (copy hasTheStateOf: battle).
	self assert: battle fighters size equals: 2.
	self assert: battle arrivals size equals: 1.
	self deny: battle arrivals first fighter identicalTo: (copy fighterNamed: 'Cat')
]

{ #category : 'tests' }
SkArrivalTest >> testAFighterComesAsItsRoundStarts [

	| battle |
	battle := self duelOn: #( '00000' ) with: { (self
			           arrival: 'Cat'
			           team: #blue
			           at: 5 @ 1
			           round: 3) }.
	self passRoundIn: battle.
	self assert: battle fighters size equals: 2.
	self assert: battle arrivals size equals: 1.
	self
		assert: (self linesOf: (self passRoundIn: battle))
		equals: #( 'Bob ends the turn' 'Cat arrives at (5@1), facing west' 'Round 3: Ann starts the turn with 6 AP and 3 MP' ).
	self assertEmpty: battle arrivals.
	self assert: (battle turnOrder collect: [ :each | each name ]) equals: #( 'Ann' 'Bob' 'Cat' ).
	self assert: (battle fighterNamed: 'Cat') facing equals: #west
]

{ #category : 'tests' }
SkArrivalTest >> testAScenarioGivesEachArrivalItsController [

	| mission battle pia |
	mission := SkMission named: 'The cinder gate'.
	self assert: (mission fighters anySatisfy: [ :each | each name = 'Pia' ]).
	self assert: (mission startingAIs includesKey: 'Pia').
	pia := [ :aBattle | aBattle controllerOf: (aBattle allFighters detect: [ :each | each name = 'Pia' ]) ].
	self deny: (pia value: mission newBattleForAPerson) isAutomatic.
	battle := mission newBattleWithAIs: (Dictionary with: 'Pia' -> SkIdleAI).
	self assert: (pia value: battle) label equals: (TacAIController ai: SkIdleAI) label
]

{ #category : 'tests' }
SkArrivalTest >> testATakenCellSendsItToTheNearestFreeOne [

	| battle |
	battle := self duelOn: #( '00000' ) with: { (self
			           arrival: 'Cat'
			           team: #red
			           at: 3 @ 1
			           round: 2) }.
	self passRoundIn: battle.
	self assert: (battle fighterNamed: 'Cat') position equals: 2 @ 1
]

{ #category : 'tests' }
SkArrivalTest >> testATeamWithNobodyLeftGetsItsNextArrivalsAtOnce [
	"It has not lost while someone is still to come."

	| battle |
	battle := self duelOn: #( '00000' ) with: {
			          (self
				           arrival: 'Cat'
				           team: #blue
				           at: 5 @ 1
				           round: 6).
			          (self
				           arrival: 'Dan'
				           team: #blue
				           at: 4 @ 1
				           round: 9) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn moveTo: 2 @ 1.
				 2 timesRepeat: [ turn cast: 'Strike' at: 3 @ 1 ] ]).
	battle playTurn.
	self passRoundIn: battle.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1).
	self deny: (battle fighterNamed: 'Bob') isAlive.
	self deny: battle isOver.
	self passRoundIn: battle.
	self assert: (battle fighterNamed: 'Cat') position equals: 5 @ 1.
	self assert: (battle arrivals collect: [ :each | each fighter name ]) equals: #( 'Dan' )
]

{ #category : 'tests' }
SkArrivalTest >> testAnAIReadsWhoComes [

	| battle read |
	battle := self duelOn: #( '00000' ) with: { (self
			           arrival: 'Cat'
			           team: #blue
			           at: 5 @ 1
			           round: 2) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | read := turn arrivals collect: [ :each | each cell -> each round ] ]).
	battle playTurn.
	self assert: read equals: { (5 @ 1 -> 2) }
]

{ #category : 'tests' }
SkArrivalTest >> testAnImpossibleArrivalIsRefused [

	{
		((self
			  arrival: 'Cat'
			  team: #blue
			  at: 5 @ 1
			  round: 1) -> 'Cat arrives in round 2 or later').
		((self
			  arrival: 'Cat'
			  team: #green
			  at: 5 @ 1
			  round: 2) -> 'Cat arrives for a team that does not fight').
		((self
			  arrival: 'Bob'
			  team: #blue
			  at: 5 @ 1
			  round: 2) -> 'Two fighters have the same name').
		((self
			  arrival: 'Cat'
			  team: #blue
			  at: 9 @ 1
			  round: 2) -> 'Cat stands outside the map or on water') } do: [ :each |
			self
				should: [ self duelOn: #( '00000' ) with: { each key } ]
				raise: Error
				whoseDescriptionIncludes: each value
				description: each value ]
]

{ #category : 'tests' }
SkArrivalTest >> testInFogATeamKnowsOnlyItsOwn [

	| battle seen |
	battle := SkBattle
		          terrain: ((SkTerrain rows: #( '0000000000' ))
				           beacons: #(  ) sight: 4;
				           yourself)
		          fighters: {
				          (self fighter: 'Ann' team: #red at: 1 @ 1).
				          (self fighter: 'Bob' team: #blue at: 2 @ 1) }
		          aims: #(  )
		          arrivals: {
				          (self
					           arrival: 'Cat'
					           team: #blue
					           at: 9 @ 1
					           round: 2).
				          (self
					           arrival: 'Dan'
					           team: #red
					           at: 8 @ 1
					           round: 2) }.
	seen := battle copySeenBy: #red.
	self assert: (seen arrivals collect: [ :each | each fighter name ]) equals: #( 'Dan' ).
	self assert: seen unseenTeams equals: #( #blue )
]

{ #category : 'tests' }
SkArrivalTest >> testItTakesItsPlaceInTheTurnOrder [

	| cat battle |
	cat := self
		       arrival: 'Cat'
		       team: #blue
		       at: 5 @ 1
		       round: 2.
	cat fighter initiative: 5.
	battle := self duelOn: #( '00000' ) with: { cat }.
	self passRoundIn: battle.
	self assert: battle currentFighter name equals: 'Cat'.
	self assert: (battle turnOrder collect: [ :each | each name ]) equals: #( 'Cat' 'Ann' 'Bob' )
]

{ #category : 'tests' }
SkArrivalTest >> testOnlyTheBattleChangesThem [

	| battle |
	battle := self duelOn: #( '00000' ) with: { (self
			           arrival: 'Cat'
			           team: #blue
			           at: 5 @ 1
			           round: 2) }.
	self should: [ battle arrivals at: 1 put: nil ] raise: ModificationForbidden.
	self should: [ battle arrivals first fighter maxHp: 99 ] raise: ModificationForbidden.
	self passRoundIn: battle.
	self should: [ (battle fighterNamed: 'Cat') maxHp: 99 ] raise: ModificationForbidden
]

{ #category : 'tests' }
SkArrivalTest >> testWithNoFreeCellItComesLater [

	| battle |
	battle := self duelOn: #( '0~0' ) with: { (self
			           arrival: 'Cat'
			           team: #red
			           at: 3 @ 1
			           round: 2) }.
	self passRoundIn: battle.
	self assert: battle arrivals size equals: 1.
	self assert: battle round equals: 2
]
