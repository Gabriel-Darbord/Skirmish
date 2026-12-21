"
A fighter gained an amount of HP, and has hp now. The amount is never more than the HP it lacked, so it may be 0.
"
Class {
	#name : 'SkHealed',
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
SkHealed class >> fighter: aFighter amount: aNumber [

	^ (self fighter: aFighter) setAmount: aNumber hp: aFighter hp
]

{ #category : 'accessing' }
SkHealed >> amount [

	^ amount
]

{ #category : 'printing' }
SkHealed >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' gains ';
		print: amount;
		nextPutAll: ' HP, ';
		print: hp;
		nextPutAll: ' now'
]

{ #category : 'accessing' }
SkHealed >> hp [

	^ hp
]

{ #category : 'initialization' }
SkHealed >> setAmount: aNumber hp: hpNow [

	amount := aNumber.
	hp := hpNow
]
