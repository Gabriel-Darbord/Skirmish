"
I test fog of war: what a team sees, and the copy its AIs get.
"
Class {
	#name : 'SkFogTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkFogTest >> battleOn: rows grounds: groundRows sight: aNumber with: someFighters [

	| terrain |
	terrain := (SkTerrain rows: rows grounds: groundRows)
		           beacons: #(  ) sight: aNumber;
		           yourself.
	^ SkBattle terrain: terrain fighters: someFighters
]

{ #category : 'building' }
SkFogTest >> fighter: aName team: aTeam at: aCell initiative: aNumber [

	^ (self fighter: aName team: aTeam at: aCell)
		  initiative: aNumber;
		  yourself
]

{ #category : 'building' }
SkFogTest >> fourOn: rows sight: aNumber [
	"Ann and Cid of red on the left, Bob and Dan of blue on the right, in the turn order Ann, Dan, Cid, Bob."

	^ self
		  battleOn: rows
		  grounds: (rows collect: [ :each | String new: each size withAll: $. ])
		  sight: aNumber
		  with: {
				  (self
					   fighter: 'Ann'
					   team: #red
					   at: 1 @ 1
					   initiative: 4).
				  (self
					   fighter: 'Cid'
					   team: #red
					   at: 1 @ 2
					   initiative: 2).
				  (self
					   fighter: 'Bob'
					   team: #blue
					   at: 3 @ 1
					   initiative: 1).
				  (self
					   fighter: 'Dan'
					   team: #blue
					   at: 7 @ 2
					   initiative: 3) }
]

{ #category : 'tests' }
SkFogTest >> testACopyWithNoEnemyInSightIsNotWon [
	"Red sees no blue fighter. In Ann's copy blue is still in the fight, so an action there wins nothing; the copy has the battle's teams, in its order."

	| battle copy |
	battle := self fourOn: #( '0000000' '0000000' ) sight: 1.
	copy := battle copyForAIOf: 'Ann'.
	copy livingFighters do: [ :each | self assert: each team equals: #red ].
	self assert: copy unseenTeams asArray equals: #( #blue ).
	self assert: copy teams asArray equals: #( #red #blue ).
	copy apply: (SkMove fighter: 'Ann' to: 2 @ 1).
	self deny: copy isOver.
	self assert: (battle copyForAIOf: 'Bob') teams asArray equals: #( #red #blue ).
	self assertEmpty: battle unseenTeams
]

{ #category : 'tests' }
SkFogTest >> testATeamSeesWithinItsSightAlongClearLines [
	"Ann sees the hill at 4@1 but not past it, and Bob not past it either. A reed bed blocks sight but is seen."

	| battle |
	battle := self
		          battleOn: #( '0002000' )
		          grounds: #( '.......' )
		          sight: 4
		          with: {
				          (self fighter: 'Ann' team: #red at: 1 @ 1).
				          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	self assert: (battle cellsSeenBy: #red) equals: ((1 to: 4) collect: [ :x | x @ 1 ] as: Set).
	self assert: (battle cellsSeenBy: #blue) equals: ((4 to: 7) collect: [ :x | x @ 1 ] as: Set).
	battle := self
		          battleOn: #( '0000000' )
		          grounds: #( '..r....' )
		          sight: 4
		          with: {
				          (self fighter: 'Ann' team: #red at: 1 @ 1).
				          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	self assert: (battle cellsSeenBy: #red) equals: ((1 to: 3) collect: [ :x | x @ 1 ] as: Set)
]

{ #category : 'tests' }
SkFogTest >> testAnAIInFogSeesTheEnemiesItComesToSee [

	| battle seen |
	battle := self
		          battleOn: #( '0000000' )
		          grounds: #( '.......' )
		          sight: 2
		          with: {
				          (self
					           fighter: 'Ann'
					           team: #red
					           at: 1 @ 1
					           initiative: 2).
				          (self
					           fighter: 'Bob'
					           team: #blue
					           at: 5 @ 1
					           initiative: 1) }.
	seen := OrderedCollection new.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 seen add: turn enemies size.
				 turn moveTo: 3 @ 1.
				 seen add: turn enemies size ]).
	battle playTurn.
	self assert: seen asArray equals: #( 0 1 )
]

{ #category : 'tests' }
SkFogTest >> testAnAIStopsWhenTheBattleEndsItsTurnOutOfItsSight [
	"Ann walks into Bob, whom she does not see: the battle rejects it and passes the turn to Bob. Her copy cannot say it is Bob's turn, but her AI stops all the same."

	| battle reached |
	battle := self
		          battleOn: #( '0000000' )
		          grounds: #( '.......' )
		          sight: 1
		          with: {
				          (self
					           fighter: 'Ann'
					           team: #red
					           at: 1 @ 1
					           initiative: 2).
				          (self
					           fighter: 'Bob'
					           team: #blue
					           at: 3 @ 1
					           initiative: 1) }.
	reached := false.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn moveTo: 3 @ 1.
				 reached := true ]).
	battle playTurn.
	self deny: reached
]

{ #category : 'tests' }
SkFogTest >> testTheBattleJudgesWhatIsNotWhatAnAISees [
	"Ann sees one cell: she walks into Bob, whom she did not see, and her turn ends."

	| battle events |
	battle := self
		          battleOn: #( '0000000' )
		          grounds: #( '.......' )
		          sight: 1
		          with: {
				          (self
					           fighter: 'Ann'
					           team: #red
					           at: 1 @ 1
					           initiative: 2).
				          (self
					           fighter: 'Bob'
					           team: #blue
					           at: 3 @ 1
					           initiative: 1) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn enemies ifNotEmpty: [ self error: 'Ann sees Bob' ].
				 turn moveTo: 3 @ 1 ]).
	events := battle playTurn.
	self assert: (events first isKindOf: TacRejected).
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkFogTest >> testTheCopyAnAIGetsLeavesOutTheEnemiesItsTeamDoesNotSee [
	"With a sight of 2, red sees Bob but not Dan, and blue sees Ann but not Cid."

	| battle copy |
	battle := self fourOn: #( '0000000' '0000000' ) sight: 2.
	copy := battle copyForAIOf: 'Ann'.
	self assert: (copy fighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' 'Cid' 'Bob' ).
	self assert: copy currentFighter name equals: 'Ann'.
	self assert: ((battle copyForAIOf: 'Cid') fighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' 'Cid' 'Bob' ).
	self assert: ((battle copyForAIOf: 'Dan') fighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' 'Bob' 'Dan' ).
	self assert: battle fighters size equals: 4
]

{ #category : 'tests' }
SkFogTest >> testWhenAnUnseenEnemyHasTheTurnTheCopyGivesItToTheNextFighterItHolds [

	| battle |
	battle := self fourOn: #( '0000000' '0000000' ) sight: 2.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: battle currentFighter name equals: 'Dan'.
	self assert: (battle copyForAIOf: 'Ann') currentFighter name equals: 'Cid'.
	self assert: (battle copyForAIOf: 'Bob') currentFighter name equals: 'Dan'
]

{ #category : 'tests' }
SkFogTest >> testWithoutFogATeamSeesEverything [

	| battle |
	battle := self fourOn: #( '0000000' '0000000' ) sight: nil.
	self assert: (battle cellsSeenBy: #red) size equals: 14.
	self assert: ((battle copyForAIOf: 'Ann') fighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' 'Cid' 'Bob' 'Dan' )
]
