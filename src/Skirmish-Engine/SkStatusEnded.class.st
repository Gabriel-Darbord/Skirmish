"
A fighter's status of a kind ended: its turns ran out, or its shield was spent.
"
Class {
	#name : 'SkStatusEnded',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'kind'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkStatusEnded class >> fighter: aFighter kind: aKind [

	^ (self fighter: aFighter) setKind: aKind
]

{ #category : 'printing' }
SkStatusEnded >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: '''s ';
		nextPutAll: kind;
		nextPutAll: ' ends'
]

{ #category : 'accessing' }
SkStatusEnded >> kind [

	^ kind
]

{ #category : 'initialization' }
SkStatusEnded >> setKind: aKind [

	kind := aKind
]
