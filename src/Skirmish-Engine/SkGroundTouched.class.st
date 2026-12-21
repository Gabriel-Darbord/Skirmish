"
A ground acts on a fighter, who entered its cell or starts its turn there. The events of what it does follow me.
"
Class {
	#name : 'SkGroundTouched',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'ground',
		'cell',
		'entering'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkGroundTouched class >> fighter: aFighter ground: aGround cell: aCell entering: aBoolean [

	^ (self fighter: aFighter) setGround: aGround cell: aCell entering: aBoolean
]

{ #category : 'accessing' }
SkGroundTouched >> cell [

	^ cell
]

{ #category : 'printing' }
SkGroundTouched >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: (entering
				 ifTrue: [ ' enters the ' ]
				 ifFalse: [ ' starts its turn on the ' ]);
		nextPutAll: ground name;
		nextPutAll: ' at ';
		print: cell
]

{ #category : 'accessing' }
SkGroundTouched >> ground [

	^ ground
]

{ #category : 'testing' }
SkGroundTouched >> isEntering [
	"Whether the fighter entered the cell, rather than starts its turn there."

	^ entering
]

{ #category : 'initialization' }
SkGroundTouched >> setGround: aGround cell: aCell entering: aBoolean [

	ground := aGround.
	cell := aCell.
	entering := aBoolean
]
