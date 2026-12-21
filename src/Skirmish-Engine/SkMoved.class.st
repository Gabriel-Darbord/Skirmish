"
A fighter took one step, from a cell to a neighbouring one, and now faces the way it went.
"
Class {
	#name : 'SkMoved',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'from',
		'to',
		'facing'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkMoved class >> fighter: aFighter from: aCell to: anotherCell facing: aDirection [

	^ (self fighter: aFighter) setFrom: aCell to: anotherCell facing: aDirection
]

{ #category : 'printing' }
SkMoved >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' steps from ';
		print: from;
		nextPutAll: ' to ';
		print: to;
		nextPutAll: ', facing ';
		nextPutAll: facing
]

{ #category : 'accessing' }
SkMoved >> facing [

	^ facing
]

{ #category : 'accessing' }
SkMoved >> from [

	^ from
]

{ #category : 'initialization' }
SkMoved >> setFrom: aCell to: anotherCell facing: aDirection [

	from := aCell.
	to := anotherCell.
	facing := aDirection
]

{ #category : 'accessing' }
SkMoved >> to [

	^ to
]
