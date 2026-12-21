"
A fighter cast a spell on a cell, and now faces it.
"
Class {
	#name : 'SkSpellCast',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'spellName',
		'cell',
		'facing'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkSpellCast class >> fighter: aFighter spell: aString at: aCell facing: aDirection [

	^ (self fighter: aFighter) setSpellName: aString cell: aCell facing: aDirection
]

{ #category : 'accessing' }
SkSpellCast >> cell [

	^ cell
]

{ #category : 'printing' }
SkSpellCast >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' casts ';
		nextPutAll: spellName;
		nextPutAll: ' at ';
		print: cell;
		nextPutAll: ', facing ';
		nextPutAll: facing
]

{ #category : 'accessing' }
SkSpellCast >> facing [

	^ facing
]

{ #category : 'initialization' }
SkSpellCast >> setSpellName: aString cell: aCell facing: aDirection [

	spellName := aString.
	cell := aCell.
	facing := aDirection
]

{ #category : 'accessing' }
SkSpellCast >> spellName [

	^ spellName
]
