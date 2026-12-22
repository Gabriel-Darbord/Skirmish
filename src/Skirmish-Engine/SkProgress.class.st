"
I am how far a player got in the challenges, the puzzles and the story: the best verdict of each scenario, apart for the fights a person played by hand (#hand) and those their AIs played (#ais).

SkProgress default is the player's. It lasts as long as the image, when it is saved. A test puts its own in its place (default:), then puts the player's back.
"
Class {
	#name : 'SkProgress',
	#superclass : 'Object',
	#instVars : [
		'bests'
	],
	#classInstVars : [
		'default'
	],
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'accessing' }
SkProgress class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
SkProgress class >> default: aProgress [
	"Put aProgress in the place of the player's, or start afresh with nil."

	default := aProgress
]

{ #category : 'accessing' }
SkProgress >> bestOf: aScenario by: aWay ifNone: aBlock [
	"The best verdict of aScenario played #hand or #ais, or the value of aBlock when it was not played so."

	^ bests at: (self keyOf: aScenario by: aWay) ifAbsent: aBlock
]

{ #category : 'initialization' }
SkProgress >> initialize [

	super initialize.
	bests := Dictionary new
]

{ #category : 'testing' }
SkProgress >> isWon: aScenario by: aWay [
	"Whether aScenario was won once: every goal asks for a win, so one goal met is enough."

	^ (self bestOf: aScenario by: aWay ifNone: [ ^ false ]) metCount > 0
]

{ #category : 'private' }
SkProgress >> keyOf: aScenario by: aWay [

	^ {
		  aScenario class name.
		  aScenario name.
		  aWay }
]

{ #category : 'recording' }
SkProgress >> note: aVerdict of: aScenario by: aWay [
	"Keep aVerdict if it meets as many goals as the best so far, or more."

	| best |
	best := self bestOf: aScenario by: aWay ifNone: [ aVerdict ].
	best metCount <= aVerdict metCount ifTrue: [ bests at: (self keyOf: aScenario by: aWay) put: aVerdict ]
]

{ #category : 'printing' }
SkProgress >> summaryOf: aScenario by: aWay [
	"How far the player got, for a person to read: 'Best: 1 of 2 goals', 'Solved', or nothing before a first try."

	| best |
	best := self bestOf: aScenario by: aWay ifNone: [ ^ '' ].
	^ best isComplete
		  ifTrue: [ 'Solved' ]
		  ifFalse: [ 'Best: ' , best printString ]
]
