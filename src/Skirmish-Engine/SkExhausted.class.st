"
A fighter tires as its turn starts, late in a fight. The event of the HP it loses follows me.
"
Class {
	#name : 'SkExhausted',
	#superclass : 'SkFighterEvent',
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'printing' }
SkExhausted >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' is exhausted'
]
