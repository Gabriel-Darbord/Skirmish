"
The battle ended in a round: a team won, or, after the last round, it is a draw and there is no winner.
"
Class {
	#name : 'SkBattleEnded',
	#superclass : 'SkEvent',
	#instVars : [
		'winner',
		'round',
		'isOnPoints'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkBattleEnded class >> drawInRound: aNumber [

	^ self new setWinner: nil round: aNumber
]

{ #category : 'instance creation' }
SkBattleEnded class >> onPoints: aTeamOrNil round: aNumber [
	"The end after a round, decided by the points of the beacons: aTeamOrNil has more, or nil when both have the same."

	^ (self new setWinner: aTeamOrNil round: aNumber)
		  beOnPoints;
		  yourself
]

{ #category : 'instance creation' }
SkBattleEnded class >> winner: aTeam round: aNumber [

	^ self new setWinner: aTeam round: aNumber
]

{ #category : 'initialization' }
SkBattleEnded >> beOnPoints [

	isOnPoints := true
]

{ #category : 'printing' }
SkBattleEnded >> describeOn: aStream [
	"A draw comes after the last round, or in any round when a blast leaves nobody alive, or when both teams have the same points."

	self isDraw ifTrue: [
			aStream nextPutAll: 'Draw'.
			isOnPoints ifTrue: [ aStream nextPutAll: ' on points' ].
			aStream
				nextPutAll: ' in round ';
				print: round.
			^ self ].
	aStream
		nextPutAll: 'Team ';
		nextPutAll: winner;
		nextPutAll: ' wins'.
	isOnPoints ifTrue: [ aStream nextPutAll: ' on points' ].
	aStream
		nextPutAll: ' in round ';
		print: round
]

{ #category : 'testing' }
SkBattleEnded >> endsTurn [

	^ true
]

{ #category : 'testing' }
SkBattleEnded >> isDraw [

	^ winner isNil
]

{ #category : 'testing' }
SkBattleEnded >> isOnPoints [
	"Whether the points of the beacons decided the end, not the death of a team."

	^ isOnPoints
]

{ #category : 'accessing' }
SkBattleEnded >> round [

	^ round
]

{ #category : 'initialization' }
SkBattleEnded >> setWinner: aTeam round: aNumber [

	winner := aTeam.
	round := aNumber.
	isOnPoints := false
]

{ #category : 'accessing' }
SkBattleEnded >> winner [
	"The winning team, or nil for a draw."

	^ winner
]
