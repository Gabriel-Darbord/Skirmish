"
I am a turn of the team that lost a match, played by the tactician instead, and the fight that followed (see SkMatchReport>>tryOtherTurnsDo:). My result is that whole fight, the turns before mine included: it can be replayed as any match. My score is that of the team that had lost: 1 when it wins now, 1/2 for a draw, 0 when it still loses.
"
Class {
	#name : 'SkOtherTurn',
	#superclass : 'Object',
	#instVars : [
		'turn',
		'result'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkOtherTurn class >> of: aReportedTurn result: aMatchResult [
	"The turn that takes the place of aReportedTurn in the fight of aMatchResult."

	^ self new setTurn: aReportedTurn result: aMatchResult
]

{ #category : 'accessing' }
SkOtherTurn >> balance [
	"How far ahead the team of my turn is at the end of my fight, as the tactician sees it."

	^ SkTacticianAI new balanceOf: result battle for: turn side
]

{ #category : 'testing' }
SkOtherTurn >> changesTheOutcome [
	"Whether the team that had lost wins or draws."

	^ self score > 0
]

{ #category : 'printing' }
SkOtherTurn >> printOn: aStream [

	aStream
		print: turn;
		nextPutAll: ', otherwise: ';
		print: result battle log last
]

{ #category : 'accessing' }
SkOtherTurn >> result [
	"The fight in which my turn was played, from its start to its end."

	^ result
]

{ #category : 'accessing' }
SkOtherTurn >> score [
	"What the team that had lost gets from my fight: 1 for a win, 1/2 for a draw, 0 for a loss."

	| end |
	end := result battle.
	end isDraw ifTrue: [ ^ 1 / 2 ].
	^ end winner = turn side
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
SkOtherTurn >> setTurn: aReportedTurn result: aMatchResult [

	turn := aReportedTurn.
	result := aMatchResult
]

{ #category : 'accessing' }
SkOtherTurn >> turn [
	"The turn of the match that mine replaces."

	^ turn
]
