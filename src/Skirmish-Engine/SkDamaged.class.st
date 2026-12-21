"
A fighter lost an amount of HP, and has hp left. The amount is never more than the HP it had.
"
Class {
	#name : 'SkDamaged',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'amount',
		'hp'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkDamaged class >> fighter: aFighter amount: aNumber [

	^ (self fighter: aFighter) setAmount: aNumber hp: aFighter hp
]

{ #category : 'accessing' }
SkDamaged >> amount [

	^ amount
]

{ #category : 'printing' }
SkDamaged >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' loses ';
		print: amount;
		nextPutAll: ' HP, ';
		print: hp;
		nextPutAll: ' left'
]

{ #category : 'accessing' }
SkDamaged >> hp [

	^ hp
]

{ #category : 'initialization' }
SkDamaged >> setAmount: aNumber hp: hpLeft [

	amount := aNumber.
	hp := hpLeft
]
