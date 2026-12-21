"
A spell laid a ground on a cell, for some rounds (an SkMark).
"
Class {
	#name : 'SkGroundLaid',
	#superclass : 'SkEvent',
	#instVars : [
		'mark'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkGroundLaid class >> mark: aMark [

	^ self new setMark: aMark
]

{ #category : 'printing' }
SkGroundLaid >> describeOn: aStream [

	aStream
		nextPutAll: 'A ';
		nextPutAll: mark ground name;
		nextPutAll: ' is laid at ';
		print: mark cell;
		nextPutAll: ' for ';
		print: mark rounds;
		nextPutAll: ' rounds'
]

{ #category : 'accessing' }
SkGroundLaid >> mark [

	^ mark
]

{ #category : 'initialization' }
SkGroundLaid >> setMark: aMark [

	mark := aMark
]
