"
I test the screens of the story and of the puzzles in the game's window: their lists, playing by hand, sending AIs, and what the player's progress keeps.
"
Class {
	#name : 'SkStoryViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkStoryViewTest >> noteOf: aGame at: aName [

	^ (self rowOf: aGame named: aName) children last text asString
]

{ #category : 'helpers' }
SkStoryViewTest >> playTheSolutionOf: aPuzzle in: aGame [
	"As a person would who found it."

	aPuzzle solution do: [ :each | aGame battleView act: each ]
]

{ #category : 'helpers' }
SkStoryViewTest >> rowOf: aGame named: aName [
	"The line whose first child reads aName."

	^ aGame
		  allChildrenBreadthFirstDetect: [ :each |
			  each children isNotEmpty and: [
				  (each children first isKindOf: BlTextElement) and: [ each children first text asString = aName ] ] ]
		  ifFound: [ :row | row ]
		  ifNone: [ self fail: 'No line named ' , aName ]
]

{ #category : 'tests' }
SkStoryViewTest >> testAMissionPlayedByHandGivesTheCompanyToThePerson [

	| game fight |
	game := SkGameView new.
	game showMission: SkMission theMillHill.
	self press: 'Play' in: game.
	fight := game battleView battle.
	self assert: game battleView isWaitingForPerson.
	self assert: fight currentFighter team equals: #red.
	self assert: (game battleView panel statusLines anySatisfy: [ :each | each beginsWith: 'Orders: ' ])
]

{ #category : 'tests' }
SkStoryViewTest >> testAMissionShowsItsTextItsGoalsAndTheCompany [
	"The first mission is a plain fight; the second has orders."

	| game |
	game := SkGameView new.
	game showMission: SkMission theFord.
	self
		assertCollection: (self labelsIn: game)
		includesAll: #( 'The ford' 'Your side' 'Odo' 'Wyn' 'Against you' 'Grim' 'Hob' 'Rusk' ).
	self assert: ((self labelsIn: game) anySatisfy: [ :each | each beginsWith: 'Goals: ' ]).
	self deny: ((self labelsIn: game) anySatisfy: [ :each | each beginsWith: 'Orders: ' ]).
	self assertCollection: (self labelsOfButtonsIn: game) includesAll: #( 'Menu' 'Story' 'Play' 'Send the AIs' 'Browse' ).
	game showMission: SkMission theMillHill.
	self assert: ((self labelsIn: game) anySatisfy: [ :each | each beginsWith: 'Orders: ' ])
]

{ #category : 'tests' }
SkStoryViewTest >> testAMissionTellsWhoArrivesAndWhen [

	| game |
	game := SkGameView new.
	game showMission: SkMission theReedRoad.
	self assert: ((self labelsIn: game) count: [ :each | each = 'Round 3' ]) equals: 2
]

{ #category : 'tests' }
SkStoryViewTest >> testAMissionWonByAIsIsMarkedSoAndShowsItsClosing [

	| game mission ais |
	game := SkGameView new.
	mission := SkMission theFord.
	ais := game aisOf: mission.
	(SkMissionTest new knownAIsFor: mission) keysAndValuesDo: [ :name :ai | ais at: name put: ai ].
	game showMission: mission.
	self press: 'Send the AIs' in: game.
	self assert: game battleView battle winner equals: #red.
	self assert: ((' ' join: game battleView panel statusLines) endsWith: mission closing).
	self assert: game battleView panel buttonNames asArray equals: #( 'Again' 'Mission' 'Next' ).
	self press: 'Next' in: game battleView.
	self assertCollection: (self labelsIn: game) includesAll: { (SkMission all at: 2) name }.
	self press: 'Story' in: game.
	self assert: (self noteOf: game at: '1. The ford') equals: 'By AIs: Solved'.
	self press: 'Menu' in: game.
	self assert: (self noteOf: game at: 'The Lamp Company') equals: ('1/{1} won' format: { SkMission all size })
]

{ #category : 'tests' }
SkStoryViewTest >> testAPuzzleNotSolvedInItsRoundIsLost [

	| game puzzle |
	game := SkGameView new.
	puzzle := SkPuzzle all first.
	game playPuzzle: puzzle.
	[ game battleView isWaitingForPerson ] whileTrue: [ game battleView endTurn ].
	self assert: game battleView battle isOver.
	self assert: game battleView panel statusLines last equals: 'Not solved'.
	self press: 'Again' in: game battleView.
	self assert: game battleView isWaitingForPerson.
	self deny: (SkProgress default isWon: puzzle by: #hand)
]

{ #category : 'tests' }
SkStoryViewTest >> testAPuzzleSaysWhichAISolvesIt [
	"The tactician finds a push into the lava, but no way to get behind Grim."

	| game |
	game := SkGameView new.
	game showPuzzles.
	self press: 'Try it on all' in: game.
	self assert: (self noteOf: game at: 'Over the edge') equals: 'SkTacticianAI solves it'.
	self assert: (self noteOf: game at: 'From behind') equals: ''
]

{ #category : 'tests' }
SkStoryViewTest >> testAPuzzleShowsItsSolution [
	"Seeing it does not mark the puzzle solved."

	| game puzzle |
	game := SkGameView new.
	puzzle := SkPuzzle all first.
	game playPuzzle: puzzle.
	self press: 'Solution' in: game.
	self assert: game battleView battle winner equals: #red.
	self deny: (SkProgress default isWon: puzzle by: #hand).
	self press: 'Play it' in: game.
	self assert: game battleView isWaitingForPerson
]

{ #category : 'tests' }
SkStoryViewTest >> testAPuzzleSolvedByHandIsMarkedSolved [

	| game puzzle |
	game := SkGameView new.
	puzzle := SkPuzzle all first.
	game showPuzzles.
	self press: 'Play' in: (self rowOf: game named: puzzle name).
	self assertCollection: game battleView panel logLines includesAll: { puzzle briefing }.
	self playTheSolutionOf: puzzle in: game.
	self assert: game battleView panel statusLines last equals: 'Solved!'.
	self assert: game battleView panel buttonNames asArray equals: #( 'Again' 'Next' 'Puzzles' ).
	self press: 'Puzzles' in: game battleView.
	self assert: (self noteOf: game at: puzzle name) equals: 'Solved'
]

{ #category : 'tests' }
SkStoryViewTest >> testAPuzzleStartsOverAtAnyTime [

	| game puzzle start |
	game := SkGameView new.
	puzzle := SkPuzzle all first.
	start := puzzle newBattle currentFighter position.
	game playPuzzle: puzzle.
	game battleView act: puzzle solution first.
	self deny: game battleView battle currentFighter position equals: start.
	self press: 'Start over' in: game.
	self assert: game battleView battle currentFighter position equals: start
]

{ #category : 'tests' }
SkStoryViewTest >> testAnAITriesEveryPuzzle [
	"Another AI chosen, what the last one solved shows no more."

	| game verdict |
	game := SkGameView new.
	game showPuzzles.
	self assert: (self chosenIn: game) equals: #( 'SkTacticianAI' ).
	self choose: 'SkIdleAI' at: 1 in: game.
	self press: 'Try it on all' in: game.
	verdict := 'SkIdleAI solves 0 of {1}' format: { SkPuzzle all size }.
	self assert: ((self labelsIn: game) includes: verdict).
	self choose: 'SkBruteAI' at: 1 in: game.
	self deny: ((self labelsIn: game) includes: verdict).
	self assert: (self chosenIn: game) equals: #( 'SkBruteAI' )
]

{ #category : 'tests' }
SkStoryViewTest >> testOnlyThePlayersSideHasAIsToChoose [
	"A list for each of the two of the company, none for the three against them, and the lists come after Play, under their title."

	| game labels |
	game := SkGameView new.
	game showMission: SkMission theFord.
	self assert: (self chosenIn: game) size equals: 2.
	#( 'Odo' 'Wyn' ) do: [ :each | self assert: (self chosenIn: (self rowOf: game named: each)) size equals: 1 ].
	self assert: ((self labelsIn: game) includes: 'Your AIs').
	labels := (self rowOf: game named: 'Odo') parent children collect: [ :each | each class ].
	self assert: labels first equals: BlTextElement.
	self assert: labels last equals: TacButton
]

{ #category : 'tests' }
SkStoryViewTest >> testTheLastMissionLeadsBackToTheStory [

	| game |
	game := SkGameView new.
	self assert: ((game offersAfter: SkMission all last) collect: [ :each | each key ] as: Array) equals: #( 'Mission' 'Story' )
]

{ #category : 'tests' }
SkStoryViewTest >> testTheMenuLeadsToTheStoryAndThePuzzles [

	| game |
	game := SkGameView new.
	self assert: (self noteOf: game at: 'The Lamp Company') equals: ('0/{1} won' format: { SkMission all size }).
	self assert: (self noteOf: game at: 'Win in one round') equals: ('0/{1} solved' format: { SkPuzzle all size }).
	self press: 'Story' in: game.
	SkMission all withIndexDo: [ :each :index |
			self
				assert: (self noteOf: game at: ('{1}. {2}' format: {
								  index.
								  each name }))
				equals: '' ].
	self press: 'Menu' in: game.
	self press: 'Puzzles' in: game.
	SkPuzzle all do: [ :each | self assert: (self noteOf: game at: each name) equals: '' ]
]
