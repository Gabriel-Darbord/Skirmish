"
I ask the battle to walk a fighter to a cell along the shortest path. Each step costs 1 MP.

	SkMove fighter: 'Ann' to: 3@1
"
Class {
	#name : 'SkMove',
	#superclass : 'SkAction',
	#instVars : [
		'destination'
	],
	#category : 'Skirmish-Engine-Actions',
	#package : 'Skirmish-Engine',
	#tag : 'Actions'
}

{ #category : 'instance creation' }
SkMove class >> fighter: aName to: aCell [

	^ (self fighter: aName) setDestination: aCell
]

{ #category : 'instance creation' }
SkMove class >> fromFields: someFields [

	^ self fighter: someFields first to: someFields second
]

{ #category : 'battle' }
SkMove >> applyIn: aBattle [

	aBattle applyMove: self
]

{ #category : 'battle' }
SkMove >> checkIn: aBattle [

	aBattle checkMove: self
]

{ #category : 'copying' }
SkMove >> copyForBattleIfBroken: aBlock [

	^ self class fighter: (self copyOfName: fighterName ifBroken: aBlock) to: (self copyOfCell: destination ifBroken: aBlock)
]

{ #category : 'printing' }
SkMove >> describeOn: aStream [

	aStream
		nextPutAll: fighterName;
		nextPutAll: ' moves to ';
		print: destination
]

{ #category : 'accessing' }
SkMove >> destination [

	^ destination
]

{ #category : 'comparing' }
SkMove >> fields [

	^ {
		  fighterName.
		  destination }
]

{ #category : 'initialization' }
SkMove >> setDestination: aCell [

	destination := aCell
]
