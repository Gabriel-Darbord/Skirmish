"
Something stopped a push before its end: a wall, the edge of the map, water, a cliff to climb, or another fighter. It hurts, by the cells left to go. The damage follows me.
"
Class {
	#name : 'SkCrashed',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'cells'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkCrashed class >> fighter: aFighter cells: aNumber [

	^ (self fighter: aFighter) setCells: aNumber
]

{ #category : 'accessing' }
SkCrashed >> cells [
	"How many cells the push had left to go."

	^ cells
]

{ #category : 'accessing' }
SkCrashed >> damage [
	"The HP it costs, before a shield: 1 for each cell left."

	^ cells
]

{ #category : 'printing' }
SkCrashed >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' crashes, ';
		print: cells;
		nextPutAll: (cells = 1
				 ifTrue: [ ' cell short' ]
				 ifFalse: [ ' cells short' ])
]

{ #category : 'initialization' }
SkCrashed >> setCells: aNumber [

	cells := aNumber
]
