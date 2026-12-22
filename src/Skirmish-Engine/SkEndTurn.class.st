"
I ask the battle to end a fighter's turn.

	SkEndTurn fighter: 'Ann'
"
Class {
	#name : 'SkEndTurn',
	#superclass : 'SkAction',
	#category : 'Skirmish-Engine-Actions',
	#package : 'Skirmish-Engine',
	#tag : 'Actions'
}

{ #category : 'instance creation' }
SkEndTurn class >> fromFields: someFields [

	^ self fighter: someFields first
]

{ #category : 'battle' }
SkEndTurn >> applyIn: aBattle [

	aBattle applyEndTurn: self
]

{ #category : 'battle' }
SkEndTurn >> checkIn: aBattle [

	aBattle checkEndTurn: self
]

{ #category : 'copying' }
SkEndTurn >> copyForBattleIfBroken: aBlock [

	^ self class fighter: (self copyOfName: fighterName ifBroken: aBlock)
]

{ #category : 'printing' }
SkEndTurn >> describeOn: aStream [

	aStream
		nextPutAll: fighterName;
		nextPutAll: ' ends the turn'
]
