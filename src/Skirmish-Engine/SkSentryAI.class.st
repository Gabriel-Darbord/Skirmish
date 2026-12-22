"
I stand guard: I stay where I am until I see an enemy within 5 cells, or until I am hurt. Then I play as the tactician, to the end of the battle. On a large map, a person can so choose which of us to meet first.
"
Class {
	#name : 'SkSentryAI',
	#superclass : 'SkTacticianAI',
	#instVars : [
		'isAwake'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'initialization' }
SkSentryAI >> initialize [

	super initialize.
	isAwake := false
]

{ #category : 'playing' }
SkSentryAI >> playTurn: aTurn [

	isAwake := isAwake or: [ self wakesIn: aTurn ].
	isAwake ifTrue: [ super playTurn: aTurn ]
]

{ #category : 'playing' }
SkSentryAI >> wakesIn: aTurn [
	"Whether I am hurt, or see an enemy within my watch."

	^ aTurn me isHurt or: [ aTurn enemies anySatisfy: [ :each | (aTurn distanceTo: each) <= self watch ] ]
]

{ #category : 'accessing' }
SkSentryAI >> watch [
	"How many cells around me I watch."

	^ 5
]
