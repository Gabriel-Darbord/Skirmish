"
A fighter's poison or regen acts as its turn starts. The event of what it does follows me.
"
Class {
	#name : 'SkStatusActs',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'kind'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkStatusActs class >> fighter: aFighter kind: aKind [

	^ (self fighter: aFighter) setKind: aKind
]

{ #category : 'printing' }
SkStatusActs >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: '''s ';
		nextPutAll: kind;
		nextPutAll: ' acts'
]

{ #category : 'accessing' }
SkStatusActs >> kind [

	^ kind
]

{ #category : 'initialization' }
SkStatusActs >> setKind: aKind [

	kind := aKind
]
