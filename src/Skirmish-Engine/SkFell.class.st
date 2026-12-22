"
A push or a pull threw a fighter off a cliff: it fell 2 levels or more, and landed at the foot. The damage of the fall follows me.
"
Class {
	#name : 'SkFell',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'levels'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkFell class >> fighter: aFighter levels: aNumber [

	^ (self fighter: aFighter) setLevels: aNumber
]

{ #category : 'accessing' }
SkFell >> damage [
	"The HP the fall costs, before a shield: 2 for each level past the first."

	^ levels - 1 * 2
]

{ #category : 'printing' }
SkFell >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' falls ';
		print: levels;
		nextPutAll: ' levels'
]

{ #category : 'accessing' }
SkFell >> levels [
	"How high the cliff was, in height levels."

	^ levels
]

{ #category : 'initialization' }
SkFell >> setLevels: aNumber [

	levels := aNumber
]
