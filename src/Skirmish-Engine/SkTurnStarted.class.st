"
A fighter's turn started, in a round, with its AP and MP refilled.
"
Class {
	#name : 'SkTurnStarted',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'round',
		'ap',
		'mp'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkTurnStarted class >> fighter: aFighter round: aNumber [

	^ (self fighter: aFighter) setRound: aNumber ap: aFighter ap mp: aFighter mp
]

{ #category : 'accessing' }
SkTurnStarted >> ap [

	^ ap
]

{ #category : 'printing' }
SkTurnStarted >> describeOn: aStream [

	aStream
		nextPutAll: 'Round ';
		print: round;
		nextPutAll: ': ';
		nextPutAll: fighter name;
		nextPutAll: ' starts the turn with ';
		print: ap;
		nextPutAll: ' AP and ';
		print: mp;
		nextPutAll: ' MP'
]

{ #category : 'accessing' }
SkTurnStarted >> mp [

	^ mp
]

{ #category : 'accessing' }
SkTurnStarted >> round [

	^ round
]

{ #category : 'initialization' }
SkTurnStarted >> setRound: aNumber ap: anAp mp: anMp [

	round := aNumber.
	ap := anAp.
	mp := anMp
]
