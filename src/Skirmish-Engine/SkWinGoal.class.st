"
I am met when the team wins.
"
Class {
	#name : 'SkWinGoal',
	#superclass : 'SkGoal',
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'testing' }
SkWinGoal >> isMetBy: aBattle for: aTeam [

	^ self isWonBy: aTeam in: aBattle
]

{ #category : 'printing' }
SkWinGoal >> printOn: aStream [

	aStream nextPutAll: 'win'
]
