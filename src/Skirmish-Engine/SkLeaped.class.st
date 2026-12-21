"
A fighter jumped to a cell with a spell, over whatever lay between, and now faces the way it jumped.
"
Class {
	#name : 'SkLeaped',
	#superclass : 'SkMoved',
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'printing' }
SkLeaped >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' leaps from ';
		print: from;
		nextPutAll: ' to ';
		print: to;
		nextPutAll: ', facing ';
		nextPutAll: facing
]
