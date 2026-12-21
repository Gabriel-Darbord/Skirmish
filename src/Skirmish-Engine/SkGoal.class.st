"
I am a goal of a challenge: something a team must do in a finished battle. Every goal asks for a win; some ask for more. I am data, like the pieces of a rule.

	(SkWinByRoundGoal round: 3) isMetBy: aBattle for: #red
"
Class {
	#name : 'SkGoal',
	#superclass : 'Object',
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'testing' }
SkGoal >> isMetBy: aBattle for: aTeam [
	"Whether aTeam did what I ask in aBattle, which is over."

	^ self subclassResponsibility
]

{ #category : 'testing' }
SkGoal >> isWonBy: aTeam in: aBattle [

	^ aBattle isOver and: [ aBattle winner = aTeam ]
]

{ #category : 'printing' }
SkGoal >> printOn: aStream [
	"What I ask, as the player reads it: 'win by round 3'."

	self subclassResponsibility
]
