"
A fighter's turn ended: it asked to, or it reached the 20 actions of a turn, or it died during its turn.
"
Class {
	#name : 'SkTurnEnded',
	#superclass : 'SkFighterEvent',
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'printing' }
SkTurnEnded >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' ends the turn'
]

{ #category : 'testing' }
SkTurnEnded >> endsTurn [

	^ true
]
