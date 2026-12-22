"
I am a tactician who holds together and lets the enemies come. My team's HP are worth half again an enemy's to me, so I heal and shield more. With nothing to cast, I stay by my allies.

I change three ideas of the tactician: worthOfAlly:, cellsAwayOf:in: and closeInAmong:in:.
"
Class {
	#name : 'SkTurtleAI',
	#superclass : 'SkTacticianAI',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'rules' }
SkTurtleAI class >> roundsToWait [
	"How many rounds I wait by my allies for the enemies to come. Two turtles would otherwise wait for each other until the round limit."

	^ 3
]

{ #category : 'moving' }
SkTurtleAI >> cellsAwayOf: aCell in: aTurn [
	"How far aCell is from a cell next to my nearest ally. Alone, or once the enemies have not come for three rounds, I stand as a tactician would."

	(self isWaitingIn: aTurn) ifFalse: [ ^ super cellsAwayOf: aCell in: aTurn ].
	^ (aTurn battle terrain distanceFrom: aCell to: (aTurn nearest: aTurn allies) position) - 1 max: 0
]

{ #category : 'moving' }
SkTurtleAI >> closeInAmong: someCells in: aTurn [

	(self isWaitingIn: aTurn) ifFalse: [ super closeInAmong: someCells in: aTurn ]
]

{ #category : 'testing' }
SkTurtleAI >> isWaitingIn: aTurn [
	"Whether I let the enemies come: I have an ally to stay by, and they had less than three rounds."

	^ aTurn allies isNotEmpty and: [ aTurn round <= self class roundsToWait ]
]

{ #category : 'scoring' }
SkTurtleAI >> worthOfAlly: aFighter [
	"My team's HP count half again as much as an enemy's."

	^ (super worthOfAlly: aFighter) * 3 / 2
]
