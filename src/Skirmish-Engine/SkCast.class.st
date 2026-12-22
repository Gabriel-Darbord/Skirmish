"
I ask the battle to have a fighter cast one of its spells on a cell. The spell hits the fighter that stands there, if any.

	SkCast fighter: 'Ann' spell: 'Strike' at: 2@1
"
Class {
	#name : 'SkCast',
	#superclass : 'SkAction',
	#instVars : [
		'spellName',
		'cell'
	],
	#category : 'Skirmish-Engine-Actions',
	#package : 'Skirmish-Engine',
	#tag : 'Actions'
}

{ #category : 'instance creation' }
SkCast class >> fighter: aName spell: aSpellName at: aCell [

	^ (self fighter: aName) setSpellName: aSpellName cell: aCell
]

{ #category : 'instance creation' }
SkCast class >> fromFields: someFields [

	^ self fighter: someFields first spell: someFields second at: someFields third
]

{ #category : 'battle' }
SkCast >> applyIn: aBattle [

	aBattle applyCast: self
]

{ #category : 'accessing' }
SkCast >> cell [

	^ cell
]

{ #category : 'battle' }
SkCast >> checkIn: aBattle [

	aBattle checkCast: self
]

{ #category : 'copying' }
SkCast >> copyForBattleIfBroken: aBlock [

	^ self class
		  fighter: (self copyOfName: fighterName ifBroken: aBlock)
		  spell: (self copyOfName: spellName ifBroken: aBlock)
		  at: (self copyOfCell: cell ifBroken: aBlock)
]

{ #category : 'printing' }
SkCast >> describeOn: aStream [

	aStream
		nextPutAll: fighterName;
		nextPutAll: ' casts ';
		nextPutAll: spellName;
		nextPutAll: ' at ';
		print: cell
]

{ #category : 'comparing' }
SkCast >> fields [

	^ {
		  fighterName.
		  spellName.
		  cell }
]

{ #category : 'initialization' }
SkCast >> setSpellName: aString cell: aCell [

	spellName := aString.
	cell := aCell
]

{ #category : 'accessing' }
SkCast >> spellName [

	^ spellName
]
