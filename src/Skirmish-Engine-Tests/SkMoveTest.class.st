"
I test SkMove: paths, MP spent, and the moves the battle refuses.
"
Class {
	#name : 'SkMoveTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkMoveTest >> testADetourLongerThanTheMpLeftIsRejected [
	"The cell is 2 cells away, but the water makes the path 4 steps long."

	| battle |
	battle := self battleOn: #( '0~0' '000' '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 3) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 3 @ 1)) because: 'not enough MP'
]

{ #category : 'tests' }
SkMoveTest >> testDeadFightersDoNotBlockTheWay [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 2 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '000' '~0~' '000' ) with: {
			          ann.
			          (self fighter: 'Cat' team: #red at: 2 @ 2).
			          (self fighter: 'Bob' team: #blue at: 1 @ 3) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 2).
	self deny: (battle fighterNamed: 'Cat') isAlive.
	battle apply: (SkMove fighter: 'Ann' to: 2 @ 3).
	self assert: ann position equals: 2 @ 3
]

{ #category : 'tests' }
SkMoveTest >> testDestinationsAreExactlyTheLegalMoves [
	"A pond, a cliff and Bob stand in Ann's way: the cells she may move to are found without checking every cell, but they must be the same."

	| battle ann legal |
	battle := self battleOn: #( '0~000' '0~300' '00000' '0~~00' ) with: {
			          (self fighter: 'Ann' team: #red at: 3 @ 3).
			          (self fighter: 'Bob' team: #blue at: 1 @ 3) }.
	ann := battle fighterNamed: 'Ann'.
	legal := OrderedCollection new.
	battle terrain cellsDo: [ :cell | (battle isLegal: (SkMove fighter: 'Ann' to: cell)) ifTrue: [ legal add: cell ] ].
	self assert: (battle destinationsOf: ann) asArray equals: legal asArray.
	self assert: legal asArray equals: {
			(4 @ 1).
			(4 @ 2).
			(5 @ 2).
			(2 @ 3).
			(4 @ 3).
			(5 @ 3).
			(4 @ 4).
			(5 @ 4) }.
	self assertEmpty: (battle destinationsOf: (battle fighterNamed: 'Bob'))
]

{ #category : 'tests' }
SkMoveTest >> testFightersBlockTheWay [

	| battle |
	battle := self battleOn: #( '000' '~0~' '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 2 @ 1).
			          (self fighter: 'Cat' team: #red at: 2 @ 2).
			          (self fighter: 'Bob' team: #blue at: 1 @ 3) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 3)) because: 'no path leads there'
]

{ #category : 'tests' }
SkMoveTest >> testHeightStepOfTwoBlocksTheWay [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '02' '22' '00' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 2 @ 3) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) because: 'no path leads there'.
	self assert: ann position equals: 1 @ 1.
	self assert: ann mp equals: 3
]

{ #category : 'tests' }
SkMoveTest >> testMoveBeyondTheMpLeftIsRejectedAndChangesNothing [

	| ann battle logSize |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 5 @ 2) }.
	battle apply: (SkMove fighter: 'Ann' to: 3 @ 1).
	logSize := battle log size.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 5 @ 1)) because: 'not enough MP'.
	self assert: ann position equals: 3 @ 1.
	self assert: ann mp equals: 1.
	self assert: battle log size equals: logSize.
	self assert: battle actionsThisTurn equals: 1
]

{ #category : 'tests' }
SkMoveTest >> testMoveClimbsAndDropsOneLevel [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '0121' '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 4 @ 2) }.
	battle apply: (SkMove fighter: 'Ann' to: 4 @ 1).
	self assert: ann position equals: 4 @ 1.
	self assert: ann mp equals: 0
]

{ #category : 'tests' }
SkMoveTest >> testMoveGoesAroundWater [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       maxMp: 4;
		       yourself.
	battle := self battleOn: #( '0~0' '000' '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 3) }.
	events := battle apply: (SkMove fighter: 'Ann' to: 3 @ 1).
	self assert: (events collect: [ :each | each to ]) equals: {
			(1 @ 2).
			(2 @ 2).
			(3 @ 2).
			(3 @ 1) }.
	self assert: ann mp equals: 0
]

{ #category : 'tests' }
SkMoveTest >> testMoveOntoAFighterIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 3 @ 1)) because: 'another fighter stands there'
]

{ #category : 'tests' }
SkMoveTest >> testMoveOntoWaterIsRejected [

	| battle |
	battle := self battleOn: #( '0~0' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) because: 'the cell is water'
]

{ #category : 'tests' }
SkMoveTest >> testMoveOutsideTheMapIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 0 @ 1)) because: 'the cell is outside the map'
]

{ #category : 'tests' }
SkMoveTest >> testMoveSpendsOneMpPerStepAndAnswersEachStep [

	| ann battle events |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '0000' '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 4 @ 2) }.
	events := battle apply: (SkMove fighter: 'Ann' to: 3 @ 1).
	self
		assert: (self linesOf: events)
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann steps from (2@1) to (3@1), facing east' ).
	self assert: ann position equals: 3 @ 1.
	self assert: ann mp equals: 1.
	self assert: ann ap equals: 6
]

{ #category : 'tests' }
SkMoveTest >> testMoveTakesTheSameShortestPathEveryTime [
	"North, east, south, west: the search tries east before south."

	| battle events |
	battle := self battleOn: #( '000' '000' '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 3) }.
	events := battle apply: (SkMove fighter: 'Ann' to: 2 @ 2).
	self assert: (events collect: [ :each | each to ]) equals: {
			(2 @ 1).
			(2 @ 2) }.
	self assert: (events collect: [ :each | each facing ]) equals: #( #east #south )
]

{ #category : 'tests' }
SkMoveTest >> testMoveToAMalformedCellIsRejected [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	{
		(2.5 @ 1).
		nil.
		'B1'.
		2 } do: [ :each |
		self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: each)) because: 'the cell is outside the map' ].
	self assert: ann position equals: 1 @ 1
]

{ #category : 'tests' }
SkMoveTest >> testMoveToItsOwnCellIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 1 @ 1)) because: 'the fighter is already there'
]

{ #category : 'tests' }
SkMoveTest >> testTheCellAFighterLeftStaysReadOnly [
	"An event still holds it: unlocked for the move, it is locked again after."

	| battle moved |
	battle := self duelOn: #( '0000' ).
	moved := (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) first.
	self assert: moved from equals: 1 @ 1.
	self assert: moved from isReadOnlyObject
]

{ #category : 'tests' }
SkMoveTest >> testTheReachIsWithWhatIsLeftOnItsTurnElseWithTheNextTurnsMp [
	"Ann, whose turn it is, has 1 of her 3 MP left. Bob, at the far end, has 3 for his next turn, and stops at Ann."

	| battle ann bob |
	battle := self battleOn: #( '0000000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	ann := battle fighterNamed: 'Ann'.
	bob := battle fighterNamed: 'Bob'.
	battle apply: (SkMove fighter: 'Ann' to: 3 @ 1).
	self assertCollection: (battle reachOf: ann) hasSameElements: {
			(2 @ 1).
			(4 @ 1) }.
	self assertCollection: (battle reachOf: bob) hasSameElements: {
			(4 @ 1).
			(5 @ 1).
			(6 @ 1) }
]
