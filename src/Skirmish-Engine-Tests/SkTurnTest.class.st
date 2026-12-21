"
I test the turns: the start of a battle, the turn order, refills, rounds, the 20 actions of a turn and the draw after 50 rounds.
"
Class {
	#name : 'SkTurnTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkTurnTest >> testABattleNeedsTwoTeams [

	self
		should: [
				self battleOn: #( '00' ) with: {
						(self fighter: 'Ann' team: #red at: 1 @ 1).
						(self fighter: 'Cat' team: #red at: 2 @ 1) } ]
		raise: Error
		whoseDescriptionIncludes: 'two teams'
		description: 'One team is no battle'
]

{ #category : 'tests' }
SkTurnTest >> testAFighterIsInOneBattleOnly [

	| ann bob |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	bob := self fighter: 'Bob' team: #blue at: 2 @ 1.
	self battleOn: #( '00' ) with: {
			ann.
			bob }.
	self
		should: [
				self battleOn: #( '00' ) with: {
						ann.
						(self fighter: 'Cy' team: #blue at: 2 @ 1) } ]
		raise: Error
		whoseDescriptionIncludes: 'Ann is already in a battle'
		description: 'A fighter is in one battle only'
]

{ #category : 'tests' }
SkTurnTest >> testANewRoundStartsAfterTheLastFighter [

	| battle events |
	battle := self battleOn: #( '00' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	battle apply: (SkEndTurn fighter: 'Ann').
	events := battle apply: (SkEndTurn fighter: 'Bob').
	self assert: (self linesOf: events) equals: #( 'Bob ends the turn' 'Round 2: Ann starts the turn with 6 AP and 3 MP' ).
	self assert: battle round equals: 2
]

{ #category : 'tests' }
SkTurnTest >> testARoundStillEndsWhenTheFirstFighterIsDead [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 2 @ 1)
		       initiative: 3;
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '0000' ) with: {
			          ((self fighter: 'Bob' team: #blue at: 1 @ 1)
				           initiative: 5;
				           yourself).
			          ann.
			          ((self fighter: 'Cy' team: #blue at: 4 @ 1)
				           initiative: 1;
				           yourself) }.
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 1 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	events := battle apply: (SkEndTurn fighter: 'Cy').
	self assert: (self linesOf: events) equals: #( 'Cy ends the turn' 'Round 2: Ann starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests' }
SkTurnTest >> testATurnEndsByItselfAfterTwentyActions [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Wave'
				        cost: 0
				        range: 1
				        to: 1
				        damage: 0);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	19 timesRepeat: [ self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Wave' at: 2 @ 1)) first isRejected ].
	self assert: battle actionsThisTurn equals: 19.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Wave' at: 2 @ 1).
	self
		assert: (self linesOf: events)
		equals: #( 'Ann casts Wave at (2@1), facing east' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: battle actionsThisTurn equals: 0
]

{ #category : 'tests' }
SkTurnTest >> testATurnEndsByItselfAfterTwentyMoves [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       maxMp: 30;
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	10 timesRepeat: [
			events := battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
			events := battle apply: (SkMove fighter: 'Ann' to: 1 @ 1) ].
	self
		assert: (self linesOf: events)
		equals: #( 'Ann steps from (2@1) to (1@1), facing west' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: ann mp equals: 10
]

{ #category : 'tests' }
SkTurnTest >> testActionOfAnUnknownFighterIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkEndTurn fighter: 'Zed')) because: 'no fighter is named Zed'
]

{ #category : 'tests' }
SkTurnTest >> testActionOutOfTurnIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Bob' to: 2 @ 1)) because: 'it is not Bob''s turn'.
	self assertRejected: (battle apply: (SkEndTurn fighter: 'Bob')) because: 'it is not Bob''s turn'
]

{ #category : 'tests' }
SkTurnTest >> testAnAITriesActionsOnACopy [

	| battle future refused |
	battle := self duelOn: #( '0000' ).
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 future := turn after: { (turn actionToMoveTo: 2 @ 1) }.
				 refused := turn after: {
						            (turn actionToMoveTo: 9 @ 9).
						            (turn actionToCast: 'Strike' at: 3 @ 1) } ]).
	battle playTurn.
	self assert: (future fighterNamed: 'Ann') position equals: 2 @ 1.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: (refused fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: (refused fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkTurnTest >> testDeadFightersLoseTheirTurns [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 2 @ 1).
			          (self fighter: 'Cy' team: #blue at: 4 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: battle currentFighter name equals: 'Cy'.
	self assertRejected: (battle apply: (SkEndTurn fighter: 'Bob')) because: 'it is not Bob''s turn'
]

{ #category : 'tests' }
SkTurnTest >> testEndTurnGivesTheTurnToTheNextFighter [

	| battle events |
	battle := self battleOn: #( '00' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	events := battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (self linesOf: events) equals: #( 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkTurnTest >> testFighterNamesAreUnique [

	self
		should: [
				self battleOn: #( '00' ) with: {
						(self fighter: 'Ann' team: #red at: 1 @ 1).
						(self fighter: 'Ann' team: #blue at: 2 @ 1) } ]
		raise: Error
		whoseDescriptionIncludes: 'same name'
		description: 'Actions name their fighter'
]

{ #category : 'tests' }
SkTurnTest >> testFighterNamesNeverChange [
	"Copies of the battle, which AIs get, share the names."

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' copy team: #red at: 1 @ 1).
			          (self fighter: 'Bob' copy team: #blue at: 3 @ 1) }.
	self should: [ battle copy currentFighter name at: 1 put: $X ] raise: ModificationForbidden.
	self assert: battle currentFighter name equals: 'Ann'
]

{ #category : 'tests' }
SkTurnTest >> testFightersStartOnTheirOwnWalkableCells [

	self
		should: [
				self battleOn: #( '00' ) with: {
						(self fighter: 'Ann' team: #red at: 1 @ 1).
						(self fighter: 'Bob' team: #blue at: 1 @ 1) } ]
		raise: Error
		whoseDescriptionIncludes: 'same cell'
		description: 'Two fighters on one cell'.
	self
		should: [
				self battleOn: #( '0~' ) with: {
						(self fighter: 'Ann' team: #red at: 1 @ 1).
						(self fighter: 'Bob' team: #blue at: 2 @ 1) } ]
		raise: Error
		whoseDescriptionIncludes: 'on water'
		description: 'A fighter on water'
]

{ #category : 'tests' }
SkTurnTest >> testOutsideCodeCannotChangeTheBattle [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self should: [ ann maxHp: 0 ] raise: ModificationForbidden.
	self should: [ ann position setX: 2 setY: 1 ] raise: ModificationForbidden.
	self
		should: [
				ann addSpell: (SkSpell
						 named: 'Nuke'
						 cost: 0
						 range: 0
						 to: 9
						 damage: 99) ]
		raise: ModificationForbidden.
	self should: [ battle perform: #passTurn ] raise: ModificationForbidden.
	self should: [ battle turnOrder swap: 1 with: 2 ] raise: ModificationForbidden.
	self should: [ battle terrain beWaterAt: 2 @ 1 ] raise: ModificationForbidden.
	self should: [ battle log first setFighter: nil ] raise: ModificationForbidden.
	battle log removeAll.
	self assert: battle log size equals: 1.
	self assert: battle currentFighter identicalTo: ann.
	self assert: ann hp equals: 10.
	self assert: ann position equals: 1 @ 1
]

{ #category : 'tests' }
SkTurnTest >> testRejectedActionsDoNotCountTowardTheTwenty [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Wave'
				        cost: 0
				        range: 1
				        to: 1
				        damage: 0);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	30 timesRepeat: [ battle apply: (SkCast fighter: 'Ann' spell: 'Wave' at: 3 @ 1) ].
	self assert: battle actionsThisTurn equals: 0.
	self assert: battle currentFighter identicalTo: ann
]

{ #category : 'tests' }
SkTurnTest >> testRejectionsStayOutOfTheLog [

	| battle log |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	log := battle log.
	battle apply: (SkMove fighter: 'Bob' to: 2 @ 1).
	self assert: battle log equals: log
]

{ #category : 'tests' }
SkTurnTest >> testTheFightIsADrawAfterFiftyRounds [

	| battle events |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	battle control: 'Bob' with: (TacAIController ai: SkIdleAI).
	events := battle play.
	self assert: (self linesOf: (events last: 2)) equals: #( 'Bob ends the turn' 'Draw in round 50' ).
	self assert: (events count: [ :each | each class = SkTurnStarted ]) equals: 99.
	self assert: (battle log count: [ :each | each class = SkTurnStarted ]) equals: 100.
	self assert: battle isOver.
	self assert: battle isDraw.
	self assert: battle round equals: 50.
	self assert: battle winner equals: nil.
	self assert: events last isDraw
]

{ #category : 'tests' }
SkTurnTest >> testTheLastRoundEndsWithTheLastLivingFighter [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '0000' ) with: {
			          ann.
			          (self fighter: 'Cy' team: #blue at: 4 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	49 timesRepeat: [
			battle apply: (SkEndTurn fighter: 'Ann').
			battle apply: (SkEndTurn fighter: 'Cy') ].
	self assert: battle round equals: 50.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Cy'))) equals: #( 'Cy ends the turn' 'Draw in round 50' )
]

{ #category : 'tests' }
SkTurnTest >> testTheLogOpensWithTheFirstTurn [

	| battle |
	battle := self battleOn: #( '00' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	self assert: (self linesOf: battle log) equals: #( 'Round 1: Ann starts the turn with 6 AP and 3 MP' ).
	self assert: battle round equals: 1
]

{ #category : 'tests' }
SkTurnTest >> testTheTwentyActionLimitStopsAnAIThatNeverEndsItsTurn [
	"A spell of 0 damage hurts nobody, so its cast is the last event before the turn ends."

	| wave battle events |
	wave := SkSpell
		        named: 'Wave'
		        cost: 0
		        range: 0
		        to: 0
		        damage: 0.
	battle := self battleOn: #( '000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: wave;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 3 @ 1)
				           addSpell: wave;
				           yourself) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | [ true ] whileTrue: [ turn cast: 'Wave' at: turn me position ] ]).
	battle control: 'Bob' with: (self playedBy: [ :turn :ai | [ true ] whileTrue: [ turn cast: 'Wave' at: turn me position ] ]).
	events := battle play.
	self assert: (events count: [ :each | each class = SkSpellCast ]) equals: 2 * 50 * 20.
	self
		assert: (self linesOf: (events last: 3))
		equals: #( 'Bob casts Wave at (3@1), facing south' 'Bob ends the turn' 'Draw in round 50' )
]

{ #category : 'tests' }
SkTurnTest >> testTurnOrderSortsByInitiativeAndKeepsTheGivenOrderOnTies [

	| battle |
	battle := self battleOn: #( '0000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 5;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           initiative: 9;
				           yourself).
			          ((self fighter: 'Cat' team: #red at: 3 @ 1)
				           initiative: 5;
				           yourself).
			          ((self fighter: 'Dan' team: #blue at: 4 @ 1)
				           initiative: 7;
				           yourself) }.
	self assert: (battle turnOrder collect: [ :each | each name ]) equals: #( 'Bob' 'Dan' 'Ann' 'Cat' ).
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkTurnTest >> testTurnStartRefillsApAndMp [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 4 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 3 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 4 @ 1).
	self assert: ann ap equals: 3.
	self assert: ann mp equals: 1.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: ann ap equals: 3.
	self assert: ann mp equals: 1.
	battle apply: (SkEndTurn fighter: 'Bob').
	self assert: ann ap equals: 6.
	self assert: ann mp equals: 3
]
