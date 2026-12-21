"
I am a tactician who lays traps, fire and bramble on the way of the enemies. I try my ground spells on the cells enemies will cross, and I count each ground of my team that an enemy can reach, within its walk and one cell more, as worth the damage it deals on entering, and 2 more if it stops or blocks a walk. A ground that hurts my allies is worth nothing while one of them stands on it.

I change two ideas of the tactician: cellsWorthHitting:in:by: and worthOf:in:.
"
Class {
	#name : 'SkTrapperAI',
	#superclass : 'SkTacticianAI',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'planning' }
SkTrapperAI >> cellsOnTheWayOf: aFighter in: aBattle [
	"The free cells an enemy of aFighter can walk to next turn that are nearer to aFighter's team than the enemy is: where it steps when it comes for them. None once aFighter is down, as after a walk into a deadly trap. In reading order, so that I try my casts in the same order every time."

	| terrain friends |
	aFighter isAlive ifFalse: [ ^ #(  ) ].
	terrain := aBattle terrain.
	friends := aBattle livingFighters reject: [ :each | each isEnemyOf: aFighter ].
	^ ((aBattle livingFighters select: [ :each | each isEnemyOf: aFighter ])
		   flatCollect: [ :enemy |
				   | target |
				   target := (friends detectMin: [ :each | terrain distanceFrom: each position to: enemy position ]) position.
				   (self cellsWithinWalkOf: enemy in: aBattle) select: [ :cell |
						   (terrain distanceFrom: cell to: target) < (terrain distanceFrom: enemy position to: target) and: [
							   aBattle livingFighters noneSatisfy: [ :each | each position = cell ] ] ] ]
		   as: Array) sort: [ :a :b | a y < b y or: [ a y = b y and: [ a x <= b x ] ] ]
]

{ #category : 'planning' }
SkTrapperAI >> cellsWithinWalkOf: aFighter in: aBattle [
	"The cells aFighter can walk to with all its MP, fighters left aside."

	| terrain |
	terrain := aBattle terrain.
	^ terrain
		  cellsWithin: aFighter maxMp
		  of: aFighter position
		  stepsFrom: [ :cell | (terrain neighboursOf: cell) select: [ :each | terrain canStepFrom: cell to: each ] ]
]

{ #category : 'planning' }
SkTrapperAI >> cellsWorthHitting: aSpell in: aBattle by: aFighter [
	"For a spell that lays a ground, the cells aFighter's enemies will cross too."

	| cells |
	cells := super cellsWorthHitting: aSpell in: aBattle by: aFighter.
	aSpell ground ifNotNil: [ (self cellsOnTheWayOf: aFighter in: aBattle) do: [ :each | cells addIfNotPresent: each ] ].
	^ cells
]

{ #category : 'scoring' }
SkTrapperAI >> does: aMark hurtOneOf: someAllies [
	"Whether aMark's ground acts on one of someAllies that stands on it."

	^ someAllies anySatisfy: [ :each | each position = aMark cell and: [ aMark ground touches: each team laidBy: aMark team ] ]
]

{ #category : 'scoring' }
SkTrapperAI >> worthOf: aBattle in: aTurn [
	"The tactician's worth, and that of the grounds my team laid on the enemies' way."

	^ (super worthOf: aBattle in: aTurn) + (self worthOfGroundsIn: aBattle for: (aBattle fighterNamed: aTurn me name))
]

{ #category : 'scoring' }
SkTrapperAI >> worthOfGround: aGround [
	"The damage aGround deals on entering, and 2 more if it stops a walk or blocks it."

	^ aGround enterDamage + ((aGround stopsMoves or: [ aGround isWalkable not ])
		   ifTrue: [ 2 ]
		   ifFalse: [ 0 ])
]

{ #category : 'scoring' }
SkTrapperAI >> worthOfGroundsIn: aBattle for: aFighter [
	"Each ground of aFighter's team that an enemy can reach, within its walk and one cell more, is worth the damage it deals on entering, and 2 more if it stops or blocks a walk. Walks go round harmful cells, so this is mostly the worth of ground the enemies must go round. A ground that hurts allies is worth nothing while one of them stands on it."

	| enemies allies |
	enemies := aBattle livingFighters select: [ :each | each isEnemyOf: aFighter ].
	allies := aBattle livingFighters reject: [ :each | each isEnemyOf: aFighter ].
	^ aBattle marks inject: 0 into: [ :sum :mark |
			  (mark team = aFighter team and: [
					   (self does: mark hurtOneOf: allies) not and: [
						   enemies anySatisfy: [ :each | (aBattle terrain distanceFrom: each position to: mark cell) <= (each maxMp + 1) ] ] ])
				  ifTrue: [ sum + (self worthOfGround: mark ground) ]
				  ifFalse: [ sum ] ]
]
