"
I am a ground a spell laid on a cell, by a team, for some more rounds. I never change: when a round starts, the battle replaces me with a mark of one round less, or takes me away.
"
Class {
	#name : 'SkMark',
	#superclass : 'Object',
	#instVars : [
		'ground',
		'cell',
		'team',
		'rounds'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkMark class >> ground: aGround cell: aCell team: aTeam rounds: aNumber [
	"I keep a point of my own that nobody can change: a copy of the battle, as an AI has it, shares me."

	^ (self new
		   setGround: aGround
		   cell: (aCell x @ aCell y) beReadOnlyObject
		   team: aTeam
		   rounds: aNumber)
		  beReadOnlyObject;
		  yourself
]

{ #category : 'comparing' }
SkMark >> = anObject [

	^ self class = anObject class and: [
		  ground = anObject ground and: [ cell = anObject cell and: [ team = anObject team and: [ rounds = anObject rounds ] ] ] ]
]

{ #category : 'accessing' }
SkMark >> cell [

	^ cell
]

{ #category : 'accessing' }
SkMark >> ground [

	^ ground
]

{ #category : 'comparing' }
SkMark >> hash [

	^ ground hash bitXor: cell hash
]

{ #category : 'printing' }
SkMark >> printOn: aStream [

	aStream
		print: ground;
		nextPutAll: ' at ';
		print: cell;
		nextPutAll: ' for ';
		print: rounds;
		nextPutAll: ' rounds'
]

{ #category : 'accessing' }
SkMark >> rounds [
	"How many more rounds I last."

	^ rounds
]

{ #category : 'initialization' }
SkMark >> setGround: aGround cell: aCell team: aTeam rounds: aNumber [

	ground := aGround.
	cell := aCell.
	team := aTeam.
	rounds := aNumber
]

{ #category : 'accessing' }
SkMark >> team [
	"The team whose spell laid me."

	^ team
]

{ #category : 'copying' }
SkMark >> withRounds: aNumber [

	^ self class
		  ground: ground
		  cell: cell
		  team: team
		  rounds: aNumber
]
