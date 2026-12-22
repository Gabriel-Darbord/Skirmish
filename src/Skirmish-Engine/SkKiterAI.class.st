"
I am a tactician who hits from afar and keeps out of reach. With nothing to cast, I stand where the fewest enemies can hit me next turn, then at the reach of my spells from the nearest enemy. As the tactician tries casting from where I stand first, I keep my MP to step back after. Like the tactician, I still go for a beacon my team does not hold before I look for a place to stand.

I change two ideas of the tactician: cellsAwayOf:in:, and closeInAmong:in:, since I may wait where I stand.
"
Class {
	#name : 'SkKiterAI',
	#superclass : 'SkTacticianAI',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'moving' }
SkKiterAI >> cellsAwayOf: aCell in: aTurn [
	"Ten for each enemy that can hit aCell next turn, plus how far aCell is from where a tactician would stand."

	^ 10 * (self threatsTo: aCell in: aTurn) + (super cellsAwayOf: aCell in: aTurn)
]

{ #category : 'moving' }
SkKiterAI >> closeInAmong: someCells in: aTurn [
	"I wait for the enemy, out of its reach."
]

{ #category : 'moving' }
SkKiterAI >> reachOf: aFighter [
	"The longest range of aFighter's damaging spells."

	^ aFighter spells inject: 0 into: [ :most :each |
			  each isDamaging
				  ifTrue: [ most max: each maxRange ]
				  ifFalse: [ most ] ]
]

{ #category : 'moving' }
SkKiterAI >> threatsTo: aCell in: aTurn [
	"How many enemies can hit aCell next turn: they have a damaging spell, and their walk and its range cover the distance."

	^ aTurn enemies count: [ :each |
			  | reach |
			  reach := self reachOf: each.
			  reach > 0 and: [ (aTurn battle terrain distanceFrom: each position to: aCell) <= (each maxMp + reach) ] ]
]
