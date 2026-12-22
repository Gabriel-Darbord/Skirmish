"
A fighter joined the battle, on a cell (see SkArrival).
"
Class {
	#name : 'SkArrived',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'cell',
		'facing'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkArrived class >> fighter: aFighter cell: aCell [

	^ (self fighter: aFighter)
		  setCell: aCell facing: aFighter facing;
		  yourself
]

{ #category : 'accessing' }
SkArrived >> cell [

	^ cell
]

{ #category : 'printing' }
SkArrived >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' arrives at ';
		print: cell;
	nextPutAll: ', facing ';
	nextPutAll: facing
]

{ #category : 'accessing' }
SkArrived >> facing [

	^ facing
]

{ #category : 'initialization' }
SkArrived >> setCell: aCell facing: aDirection [

	cell := aCell.
	facing := aDirection
]
