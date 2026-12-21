"
I am met when the team wins with every one of its fighters alive.
"
Class {
	#name : 'SkNoLossGoal',
	#superclass : 'SkGoal',
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'testing' }
SkNoLossGoal >> isMetBy: aBattle for: aTeam [

	^ (self isWonBy: aTeam in: aBattle) and: [
		  (aBattle fighters select: [ :each | each team = aTeam ]) allSatisfy: [ :each | each isAlive ] ]
]

{ #category : 'printing' }
SkNoLossGoal >> printOn: aStream [

	aStream nextPutAll: 'win without losing a fighter'
]
