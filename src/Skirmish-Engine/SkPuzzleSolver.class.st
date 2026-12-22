"
I try every way for a team to play a battle until the other team's turn comes, and find those that win. I am a tool for whoever makes a puzzle.

	solver := SkPuzzleSolver on: (SkPuzzle named: 'Over the edge').
	solver run.
	solver solution.	the shortest one, as actions, or nil
	solver winCount.	how many different positions it can win in
	solver stateCount.	how many positions it saw

I go breadth first, a step at a time, and leave out a position I have seen. A spell that hits nobody and lays nothing is not tried.
"
Class {
	#name : 'SkPuzzleSolver',
	#superclass : 'Object',
	#instVars : [
		'start',
		'team',
		'seen',
		'frontier',
		'solution',
		'winCount'
	],
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'instance creation' }
SkPuzzleSolver class >> on: aScenario [

	^ self new setBattle: aScenario newBattle team: aScenario team
]

{ #category : 'private' }
SkPuzzleSolver >> actionsIn: aBattle [
	"What the current fighter may do that changes something, its end of turn last."

	| fighter |
	fighter := aBattle currentFighter.
	^ Array streamContents: [ :stream |
			  (aBattle destinationsOf: fighter) do: [ :cell | stream nextPut: (SkMove fighter: fighter name to: cell) ].
			  fighter spells select: [ :each | each cost <= fighter ap ] thenDo: [ :spell |
					  aBattle terrain cellsDo: [ :cell |
							  (self is: spell worthCastingAt: cell in: aBattle) ifTrue: [
								  stream nextPut: (SkCast fighter: fighter name spell: spell name at: cell) ] ] ].
			  stream nextPut: (SkEndTurn fighter: fighter name) ]
]

{ #category : 'private' }
SkPuzzleSolver >> explore: aPosition [
	"aPosition is a battle -> the actions that led to it."

	(self actionsIn: aPosition key) do: [ :action |
			| next |
			next := aPosition key copy.
			next apply: action.
			self reach: next by: (aPosition value copyWith: action) ]
]

{ #category : 'private' }
SkPuzzleSolver >> is: aSpell worthCastingAt: aCell in: aBattle [
	"Whether the battle takes the cast, and it changes more than AP."

	| fighter |
	fighter := aBattle currentFighter.
	(aSpell reachesDistance: (aBattle terrain distanceFrom: fighter position to: aCell)) ifFalse: [ ^ false ].
	(aSpell isLeap or: [ aSpell laysGround or: [ (aBattle fightersHitBy: aSpell at: aCell) isNotEmpty ] ]) ifFalse: [ ^ false ].
	^ aBattle isLegal: (SkCast fighter: fighter name spell: aSpell name at: aCell)
]

{ #category : 'private' }
SkPuzzleSolver >> keyOf: aBattle [
	"All that tells a position from another within a round."

	^ String streamContents: [ :stream |
			  stream nextPutAll: aBattle currentFighter name.
			  aBattle fighters do: [ :each |
					  stream
						  space;
						  print: each hp;
						  space;
						  print: each position;
						  space;
						  nextPutAll: each facing;
						  space;
						  print: each ap;
						  space;
						  print: each mp.
					  each statuses do: [ :status |
							  stream
								  nextPutAll: status kind;
								  print: status amount;
								  nextPut: $/;
								  print: status turns ] ].
			  aBattle marks do: [ :each |
					  stream
						  nextPutAll: each ground name;
						  print: each cell ] ]
]

{ #category : 'private' }
SkPuzzleSolver >> reach: aBattle by: someActions [
	"Note a win; else keep the position to explore if it is new and my team still has a turn to play."

	aBattle isOver ifTrue: [
			aBattle winner = team ifFalse: [ ^ self ].
			(self sees: (self keyOf: aBattle)) ifFalse: [ ^ self ].
			winCount := winCount + 1.
			solution ifNil: [ solution := someActions ].
			^ self ].
	aBattle currentFighter team = team ifFalse: [ ^ self ].
	(self sees: (self keyOf: aBattle)) ifTrue: [ frontier add: aBattle -> someActions ]
]

{ #category : 'running' }
SkPuzzleSolver >> run [
	"Try everything."

	self reach: start copy by: #(  ).
	[ frontier isEmpty ] whileFalse: [ self explore: frontier removeFirst ]
]

{ #category : 'private' }
SkPuzzleSolver >> sees: aKey [
	"Note aKey. Answer whether it is new."

	(seen includes: aKey) ifTrue: [ ^ false ].
	seen add: aKey.
	^ true
]

{ #category : 'initialization' }
SkPuzzleSolver >> setBattle: aBattle team: aTeam [

	start := aBattle.
	team := aTeam.
	seen := Set new.
	frontier := OrderedCollection new.
	winCount := 0
]

{ #category : 'accessing' }
SkPuzzleSolver >> solution [
	"The actions of a shortest way to win, or nil when there is none, or before I run."

	^ solution
]

{ #category : 'accessing' }
SkPuzzleSolver >> stateCount [

	^ seen size
]

{ #category : 'accessing' }
SkPuzzleSolver >> winCount [
	"How many different positions my team can win in."

	^ winCount
]
