"
I am met when the team wins in my round or before.
"
Class {
	#name : 'SkWinByRoundGoal',
	#superclass : 'SkGoal',
	#instVars : [
		'round'
	],
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'instance creation' }
SkWinByRoundGoal class >> round: aNumber [

	^ self new setRound: aNumber
]

{ #category : 'testing' }
SkWinByRoundGoal >> isMetBy: aBattle for: aTeam [

	^ (self isWonBy: aTeam in: aBattle) and: [ aBattle round <= round ]
]

{ #category : 'printing' }
SkWinByRoundGoal >> printOn: aStream [

	aStream
		nextPutAll: 'win by round ';
		print: round
]

{ #category : 'initialization' }
SkWinByRoundGoal >> setRound: aNumber [

	round := aNumber
]
