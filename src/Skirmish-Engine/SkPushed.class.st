"
A spell pushed or pulled a fighter along a row or a column, one or more cells. It still faces the way it did.
"
Class {
	#name : 'SkPushed',
	#superclass : 'SkMoved',
	#instVars : [
		'pulled'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkPushed class >> fighter: aFighter from: aCell to: anotherCell pulled: aBoolean [

	^ (self
		   fighter: aFighter
		   from: aCell
		   to: anotherCell
		   facing: aFighter facing) setPulled: aBoolean
]

{ #category : 'printing' }
SkPushed >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: (pulled
				 ifTrue: [ ' is pulled from ' ]
				 ifFalse: [ ' is pushed from ' ]);
		print: from;
		nextPutAll: ' to ';
		print: to
]

{ #category : 'testing' }
SkPushed >> isPull [

	^ pulled
]

{ #category : 'initialization' }
SkPushed >> setPulled: aBoolean [

	pulled := aBoolean
]
