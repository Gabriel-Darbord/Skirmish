"
I am a fighter still to come in a battle, as round number `round` starts.

	SkArrival of: aFighter inRound: 3

The position of my fighter is the cell where it comes, or the nearest free one. It comes sooner, as the next round starts, when its team has nobody left on the board. A battle takes me at its start and drops me once my fighter is there.
"
Class {
	#name : 'SkArrival',
	#superclass : 'Object',
	#instVars : [
		'fighter',
		'round'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkArrival class >> of: aFighter inRound: aNumber [
	"aFighter comes where its position says, as round aNumber starts."

	^ self new setFighter: aFighter round: aNumber
]

{ #category : 'accessing' }
SkArrival >> cell [
	"Where my fighter comes, or the nearest free cell."

	^ fighter position
]

{ #category : 'accessing' }
SkArrival >> fighter [

	^ fighter
]

{ #category : 'copying' }
SkArrival >> postCopy [
	"A copy brings its own fighter: the one it brings changes nothing in mine."

	super postCopy.
	fighter := fighter copy
]

{ #category : 'printing' }
SkArrival >> printOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' arrives at ';
		print: self cell;
		nextPutAll: ' in round ';
		print: round
]

{ #category : 'accessing' }
SkArrival >> round [

	^ round
]

{ #category : 'initialization' }
SkArrival >> setFighter: aFighter round: aNumber [

	fighter := aFighter.
	round := aNumber
]

{ #category : 'accessing' }
SkArrival >> team [

	^ fighter team
]
