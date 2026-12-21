"
I am a match played to its end: the match, its finished battle, and its record: for each turn, the fighter's name and the messages its AI's turn was played with (see TacAIRunner>>transcript). newReplay plays the record again without the AIs: the same fight, even if their code changed since.
"
Class {
	#name : 'SkMatchResult',
	#superclass : 'Object',
	#instVars : [
		'match',
		'battle',
		'record'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkMatchResult class >> match: aMatch battle: aBattle record: aRecord [

	^ self new setMatch: aMatch battle: aBattle record: aRecord
]

{ #category : 'accessing' }
SkMatchResult >> battle [
	"The finished battle."

	^ battle
]

{ #category : 'accessing' }
SkMatchResult >> match [

	^ match
]

{ #category : 'playing' }
SkMatchResult >> newReplay [
	"A fresh start of the match, whose fighters do again what their AIs did: no AI runs, so it is the same fight even if their code changed since."

	^ self replay battleAt: 0
]

{ #category : 'accessing' }
SkMatchResult >> outcomeFor: aTeam [
	"#won, #drawn or #lost, for a team of the match."

	battle isDraw ifTrue: [ ^ #drawn ].
	^ (match teamOn: battle winner) == aTeam
		  ifTrue: [ #won ]
		  ifFalse: [ #lost ]
]

{ #category : 'printing' }
SkMatchResult >> printOn: aStream [

	aStream print: match.
	battle isDraw ifTrue: [ ^ aStream nextPutAll: ': draw' ].
	aStream
		nextPutAll: ': ';
		print: (match teamOn: battle winner);
		nextPutAll: ' wins in round ';
		print: battle round
]

{ #category : 'accessing' }
SkMatchResult >> record [
	"For each turn, the fighter's name and the messages its AI's turn was played with, as an association."

	^ record
]

{ #category : 'playing' }
SkMatchResult >> replay [
	"The fight, to play it again from any turn and to branch off it (see TacReplay)."

	^ match replayOf: record
]

{ #category : 'accessing' }
SkMatchResult >> scoreFor: aTeam [
	"1 for a win, 1/2 for a draw, 0 for a loss, for a team of the match."

	battle isDraw ifTrue: [ ^ 1 / 2 ].
	^ (self outcomeFor: aTeam) = #won
		  ifTrue: [ 1 ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
SkMatchResult >> setMatch: aMatch battle: aBattle record: aRecord [

	match := aMatch.
	battle := aBattle.
	record := aRecord
]
