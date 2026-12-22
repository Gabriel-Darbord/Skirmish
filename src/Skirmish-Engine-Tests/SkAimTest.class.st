Class {
	#name : 'SkAimTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'helpers' }
SkAimTest >> battleOn: rows sized: aNumber [

	^ self battleOn: rows with: {
			  (self fighter: 'Ann' team: #red at: 1 @ 1).
			  (self fighter: 'Bob' team: #blue at: aNumber @ 1) }
]

{ #category : 'helpers' }
SkAimTest >> duelOn: rows aims: someAims [
	"Ann of red at 1@1, who plays first, against Bob of blue at 3@1. Both have 10 HP, 6 AP, 3 MP and a Strike of 4 damage."

	^ self duelOn: rows aims: someAims more: #(  )
]

{ #category : 'helpers' }
SkAimTest >> duelOn: rows aims: someAims more: moreFighters [

	^ SkBattle
		  terrain: (SkTerrain rows: rows)
		  fighters: {
				  ((self fighter: 'Ann' team: #red at: 1 @ 1)
					   initiative: 9;
					   yourself).
				  ((self fighter: 'Bob' team: #blue at: 3 @ 1)
					   initiative: 8;
					   yourself) } , moreFighters
		  aims: someAims
]

{ #category : 'helpers' }
SkAimTest >> endTurnsOf: aBattle times: aNumber [

	aNumber timesRepeat: [ aBattle apply: (SkEndTurn fighter: aBattle currentFighter name) ]
]

{ #category : 'tests - battles' }
SkAimTest >> testABattleWithoutAimsEndsAsBefore [

	| battle |
	battle := self duelOn: #( '000' ).
	self assertEmpty: battle aims.
	self endTurnsOf: battle times: 4.
	self deny: battle isOver
]

{ #category : 'tests - reach' }
SkAimTest >> testAPushOntoTheGoalCounts [

	| battle shove |
	shove := (SkSpell
		          named: 'Shove'
		          cost: 2
		          range: 1
		          to: 1
		          damage: 0) withPush: 2.
	battle := self
		          duelOn: #( '00000' '00000' )
		          aims: { (SkReachAim
				           team: #red
				           fighter: 'Dee'
				           cells: { (4 @ 2) }
				           place: 'the gate') }
		          more: {
				          (self fighter: 'Dee' team: #red at: 2 @ 2).
				          ((self fighter: 'Eve' team: #red at: 1 @ 2)
					           initiative: 10;
					           addSpell: shove;
					           yourself) }.
	battle apply: (SkCast fighter: 'Eve' spell: 'Shove' at: 2 @ 2).
	self assert: battle winner equals: #red
]

{ #category : 'tests - AIs' }
SkAimTest >> testASentryWaitsForAnEnemyToComeNear [

	| battle cells |
	battle := SkBattle terrain: (SkTerrain rows: #( '0000000000' )) fighters: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 9;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 10 @ 1) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn round > 1 ifTrue: [ turn moveTo: turn me position + (3 @ 0) ] ]).
	battle control: 'Bob' with: (TacAIController ai: SkSentryAI).
	cells := (1 to: 3) collect: [ :each |
			         2 timesRepeat: [ battle playTurn ].
			         (battle fighterNamed: 'Bob') position ].
	self assert: cells equals: {
			(10 @ 1).
			(10 @ 1).
			(8 @ 1) }
]

{ #category : 'tests - fall' }
SkAimTest >> testATeamLosesWithTheFighterItMustProtect [

	| battle |
	battle := self
		          duelOn: #( '00000' )
		          aims: { (SkFallAim team: #blue fighter: 'Ann') }
		          more: { (self fighter: 'Dee' team: #red at: 5 @ 1) }.
	self endTurnsOf: battle times: 1.
	battle apply: (SkMove fighter: 'Bob' to: 2 @ 1).
	2 timesRepeat: [ battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1) ].
	self endTurnsOf: battle times: 3.
	battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1).
	self assert: battle winner equals: #blue.
	self assert: battle livingFighters size equals: 2
]

{ #category : 'tests - reach' }
SkAimTest >> testATeamWinsAsSoonAsItsFighterStandsOnTheGoal [

	| battle |
	battle := self duelOn: #( '0000' '0000' ) aims: { (SkReachAim
			           team: #red
			           fighter: 'Ann'
			           cells: { (3 @ 2) }
			           place: 'the gate') }.
	battle apply: (SkMove fighter: 'Ann' to: 3 @ 2).
	self assert: battle winner equals: #red.
	self assert: battle log last printString equals: 'Team red wins in round 1: Ann reached the gate'
]

{ #category : 'tests - hold out' }
SkAimTest >> testATeamWinsWhenItHoldsOutUntilTheRoundEnds [

	| battle |
	battle := self duelOn: #( '000' ) aims: { (SkHoldOutAim team: #blue round: 2) }.
	self endTurnsOf: battle times: 3.
	self deny: battle isOver.
	self endTurnsOf: battle times: 1.
	self assert: battle winner equals: #blue.
	self assert: battle log last printString equals: 'Team blue wins in round 2: round 2 is over'
]

{ #category : 'tests - fall' }
SkAimTest >> testATeamWinsWhenItsTargetFallsThoughOthersStand [

	| battle |
	battle := self
		          duelOn: #( '00000' )
		          aims: { (SkFallAim team: #red fighter: 'Bob') }
		          more: { (self fighter: 'Cid' team: #blue at: 5 @ 1) }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1).
	self deny: battle isOver.
	self endTurnsOf: battle times: 3.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1).
	self assert: battle winner equals: #red.
	self assert: battle log last printString equals: 'Team red wins in round 2: Bob fell'
]

{ #category : 'tests - battles' }
SkAimTest >> testATeamWithNobodyLeftLosesThoughItsAimIsMet [
	"Ann's blast kills Bob, whom she must defeat, and herself; Cid of blue still stands."

	| battle blast |
	blast := (SkSpell
		          named: 'Blast'
		          cost: 2
		          range: 1
		          to: 1
		          damage: 20) withArea: 1.
	battle := SkBattle
		          terrain: (SkTerrain rows: #( '00000' ))
		          fighters: {
				          ((self fighter: 'Ann' team: #red at: 1 @ 1)
					           initiative: 9;
					           addSpell: blast;
					           yourself).
				          (self fighter: 'Bob' team: #blue at: 2 @ 1).
				          (self fighter: 'Cid' team: #blue at: 5 @ 1) }
		          aims: { (SkFallAim team: #red fighter: 'Bob') }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Blast' at: 2 @ 1).
	self assert: battle winner equals: #blue
]

{ #category : 'tests - AIs' }
SkAimTest >> testAnAIReadsTheAimsAndSeesThatAPlanWins [

	| battle aims wins |
	battle := self duelOn: #( '0000' '0000' ) aims: { (SkReachAim
			           team: #red
			           fighter: 'Ann'
			           cells: { (3 @ 2) }
			           place: 'the gate') }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 aims := turn aims collect: [ :each | each printString ].
				 wins := (turn after: { (turn actionToMoveTo: 3 @ 2) }) winner ]).
	battle playTurn.
	self assert: aims equals: #( 'Team red: bring Ann to the gate' ).
	self assert: wins equals: #red
]

{ #category : 'tests - reading' }
SkAimTest >> testAnAimTellsHowNearItsEndIs [

	| battle fall reach |
	fall := SkFallAim team: #red fighter: 'Bob'.
	reach := SkReachAim
		         team: #red
		         fighter: 'Ann'
		         cells: { (4 @ 2) }
		         place: 'the gate'.
	battle := self duelOn: #( '0000' '0000' ) aims: {
			          fall.
			          reach.
			          (SkHoldOutAim team: #blue round: 9) }.
	self assert: (battle aims collect: [ :each | each progressIn: battle ]) equals: {
			0.
			(1 / 3).
			0 }.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1).
	self assert: (battle aims collect: [ :each | each progressIn: battle ]) equals: {
			(2 / 5).
			(1 / 2).
			0 }
]

{ #category : 'tests - battles' }
SkAimTest >> testAnAimThatMakesNoSenseIsRefusedAtTheStart [

	{
		((SkFallAim team: #red fighter: 'Ann') -> 'no enemy has that name').
		((SkFallAim team: #green fighter: 'Bob') -> 'its team does not fight').
		((SkReachAim
			  team: #red
			  fighter: 'Zed'
			  cells: { (2 @ 1) }
			  place: 'the gate') -> 'no fighter of the team has that name').
		((SkReachAim
			  team: #red
			  fighter: 'Ann'
			  cells: #(  )
			  place: 'the gate') -> 'it has no cell to reach').
		((SkReachAim
			  team: #red
			  fighter: 'Ann'
			  cells: { (4 @ 1) }
			  place: 'the gate') -> 'nobody can stand on one of its cells').
		((SkReachAim
			  team: #red
			  fighter: 'Ann'
			  cells: { (1 @ 1) }
			  place: 'the gate') -> 'it is met before the battle starts') } do: [ :each |
			self
				should: [ self duelOn: #( '000~' ) aims: { each key } ]
				raise: Error
				whoseDescriptionIncludes: each value
				description: each value ]
]

{ #category : 'tests - reach' }
SkAimTest >> testAnyFighterOfTheTeamReachesAGoalWithoutAName [

	| battle aim |
	aim := SkReachAim
		       team: #blue
		       fighter: nil
		       cells: { (1 @ 2) }
		       place: 'the well'.
	battle := self duelOn: #( '0000' '0000' ) aims: { aim }.
	self endTurnsOf: battle times: 1.
	battle apply: (SkMove fighter: 'Bob' to: 1 @ 2).
	self assert: battle winner equals: #blue.
	self assert: (aim orderFor: #blue) equals: 'bring a fighter to the well'.
	self assert: (aim orderFor: #red) equals: 'keep every enemy away from the well'
]

{ #category : 'tests - battles' }
SkAimTest >> testBothTeamsMeetingAnAimAtOnceIsADraw [

	| battle |
	battle := self duelOn: #( '000' ) aims: {
			          (SkHoldOutAim team: #blue round: 1).
			          (SkHoldOutAim team: #red round: 1) }.
	self endTurnsOf: battle times: 2.
	self assert: battle isDraw
]

{ #category : 'tests - maps' }
SkAimTest >> testExhaustionStartsLaterOnALargerMap [

	self assert: (self battleOn: #( '000000000' ) sized: 9) firstRoundOfExhaustion equals: 12.
	self assert: (self battleOn: #( '00000000000' ) sized: 11) firstRoundOfExhaustion equals: 12.
	self assert: (self battleOn: #( '000000000000000' ) sized: 15) firstRoundOfExhaustion equals: 14
]

{ #category : 'tests - reach' }
SkAimTest >> testOnlyTheNamedFighterReachesTheGoal [

	| battle |
	battle := self
		          duelOn: #( '0000' '0000' )
		          aims: { (SkReachAim
				           team: #red
				           fighter: 'Dee'
				           cells: { (3 @ 2) }
				           place: 'the gate') }
		          more: { (self fighter: 'Dee' team: #red at: 1 @ 2) }.
	battle apply: (SkMove fighter: 'Ann' to: 3 @ 2).
	self deny: battle isOver
]

{ #category : 'tests - AIs' }
SkAimTest >> testTheTacticianHitsTheTargetFirst [
	"Bob and Cid are alike and both in reach. Only the aim tells them apart."

	#( 'Bob' 'Cid' ) do: [ :target |
			| battle |
			battle := SkBattle
				          terrain: (SkTerrain rows: #( '000' '000' '000' ))
				          fighters: {
						          ((self fighter: 'Ann' team: #red at: 2 @ 2)
							           initiative: 9;
							           yourself).
						          (self fighter: 'Bob' team: #blue at: 1 @ 2).
						          (self fighter: 'Cid' team: #blue at: 3 @ 2) }
				          aims: { (SkFallAim team: #red fighter: target) }.
			battle control: 'Ann' with: (TacAIController ai: SkTacticianAI).
			battle playTurn.
			self assert: (battle fighterNamed: target) hp equals: 2 ]
]

{ #category : 'tests - AIs' }
SkAimTest >> testTheTacticianWalksToItsGoal [
	"Bob stands far from the way: without the aim, Ann would walk to him."

	| battle |
	battle := SkBattle
		          terrain: (SkTerrain rows: #( '000000000' '000000000' '000000000' ))
		          fighters: {
				          ((self fighter: 'Ann' team: #red at: 5 @ 2)
					           initiative: 9;
					           yourself).
				          (self fighter: 'Bob' team: #blue at: 9 @ 2) }
		          aims: { (SkReachAim
				           team: #red
				           fighter: 'Ann'
				           cells: { (1 @ 2) }
				           place: 'the gate') }.
	battle control: 'Ann' with: (TacAIController ai: SkTacticianAI).
	battle control: 'Bob' with: (TacAIController ai: SkIdleAI).
	battle play.
	self assert: battle winner equals: #red.
	self assert: battle round equals: 2
]
