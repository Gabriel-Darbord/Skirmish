"
A block plays my turns, with the turn and me as arguments; my notes keep what it wants from one turn to the next. Tests give each fighter its own block. A block runs in the AI's process: record what it sees in variables of the test, and assert after the turn.
"
Class {
	#name : 'SkBlockAI',
	#superclass : 'SkAI',
	#instVars : [
		'block',
		'notes'
	],
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'testing' }
SkBlockAI class >> isAbstract [
	"I play only with a block, which a test gives me: the game must not offer me."

	^ true
]

{ #category : 'instance creation' }
SkBlockAI class >> on: aBlock [

	^ self new setBlock: aBlock
]

{ #category : 'accessing' }
SkBlockAI >> notes [

	^ notes
]

{ #category : 'playing' }
SkBlockAI >> playTurn: aTurn [

	block value: aTurn value: self
]

{ #category : 'initialization' }
SkBlockAI >> setBlock: aBlock [

	block := aBlock.
	notes := Dictionary new
]
