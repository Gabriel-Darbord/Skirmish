"
A fighter fell to 0 HP. It leaves its cell free and loses its turns.
"
Class {
	#name : 'SkDied',
	#superclass : 'SkFighterEvent',
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'printing' }
SkDied >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' dies'
]
