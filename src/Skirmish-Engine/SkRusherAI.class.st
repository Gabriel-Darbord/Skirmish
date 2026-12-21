"
I am a tactician who charges. An enemy's loss is worth half again as much to me as my own team's, so I trade blows rather than heal. With nothing to cast, I walk next to the nearest enemy, whatever my spells' reach.

I change two ideas of the tactician: worthOfEnemy: and cellsAwayOf:in:.
"
Class {
	#name : 'SkRusherAI',
	#superclass : 'SkTacticianAI',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'moving' }
SkRusherAI >> cellsAwayOf: aCell in: aTurn [
	"The steps from aCell to a cell next to the nearest enemy."

	| enemy |
	enemy := (aTurn current: (aTurn nearest: aTurn enemies)) position.
	^ (self stepsFrom: aCell to: enemy on: aTurn battle terrain) - 1
]

{ #category : 'scoring' }
SkRusherAI >> worthOfEnemy: aFighter [
	"An enemy's loss counts half again as much as my team's."

	^ (super worthOfEnemy: aFighter) * 3 / 2
]
