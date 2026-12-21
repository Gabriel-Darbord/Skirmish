"
A fighter's shield absorbed some damage, and has some left.
"
Class {
	#name : 'SkAbsorbed',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'amount',
		'left'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkAbsorbed class >> fighter: aFighter amount: anAmount left: aLeft [

	^ (self fighter: aFighter) setAmount: anAmount left: aLeft
]

{ #category : 'accessing' }
SkAbsorbed >> amount [

	^ amount
]

{ #category : 'printing' }
SkAbsorbed >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: '''s shield absorbs ';
		print: amount;
		nextPutAll: ', ';
		print: left;
		nextPutAll: ' left'
]

{ #category : 'accessing' }
SkAbsorbed >> left [

	^ left
]

{ #category : 'initialization' }
SkAbsorbed >> setAmount: anAmount left: aLeft [

	amount := anAmount.
	left := aLeft
]
