"
A ground a spell laid is gone: its rounds ran out, or it was a trap that sprang.
"
Class {
	#name : 'SkGroundGone',
	#superclass : 'SkEvent',
	#instVars : [
		'mark'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkGroundGone class >> mark: aMark [

	^ self new setMark: aMark
]

{ #category : 'printing' }
SkGroundGone >> describeOn: aStream [

	aStream
		nextPutAll: 'The ';
		nextPutAll: mark ground name;
		nextPutAll: ' at ';
		print: mark cell;
		nextPutAll: ' is gone'
]

{ #category : 'accessing' }
SkGroundGone >> mark [

	^ mark
]

{ #category : 'initialization' }
SkGroundGone >> setMark: aMark [

	mark := aMark
]
