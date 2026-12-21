Class {
	#name : 'SkGoalTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkGoalTest >> finishedDuelWith: aBlock [
	"A duel Ann wins in round 1 by striking Bob, who has 5 HP, as aBlock leaves the battle to judge."

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 4;
				           yourself) }.
	aBlock value: battle.
	^ battle
]

{ #category : 'tests' }
SkGoalTest >> testADrawMeetsNoGoal [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 5;
				           maxHp: 3;
				           addSpell: self fireball;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 3;
				           yourself) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1).
	self assert: battle log last isDraw.
	{
		SkWinGoal new.
		(SkWinByRoundGoal round: 50).
		SkNoLossGoal new } do: [ :each |
			self deny: (each isMetBy: battle for: #red).
			self deny: (each isMetBy: battle for: #blue) ]
]

{ #category : 'tests' }
SkGoalTest >> testAGoalIsMissedBeforeTheEnd [

	| battle |
	battle := self finishedDuelWith: [ :b |  ].
	self deny: battle isOver.
	self deny: (SkWinGoal new isMetBy: battle for: #red)
]

{ #category : 'tests' }
SkGoalTest >> testAWinInALaterRoundMissesAnEarlierRound [

	| battle |
	battle := self finishedDuelWith: [ :b |
			          b apply: (SkEndTurn fighter: 'Ann').
			          b apply: (SkEndTurn fighter: 'Bob').
			          b apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1) ].
	self assert: battle round equals: 2.
	self assert: ((SkWinByRoundGoal round: 2) isMetBy: battle for: #red).
	self deny: ((SkWinByRoundGoal round: 1) isMetBy: battle for: #red)
]

{ #category : 'tests' }
SkGoalTest >> testAWinMeetsTheGoalsOfTheWinnerOnly [

	| battle |
	battle := self finishedDuelWith: [ :b | b apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1) ].
	self assert: battle isOver.
	self assert: (SkWinGoal new isMetBy: battle for: #red).
	self deny: (SkWinGoal new isMetBy: battle for: #blue).
	self assert: ((SkWinByRoundGoal round: 1) isMetBy: battle for: #red).
	self assert: (SkNoLossGoal new isMetBy: battle for: #red)
]

{ #category : 'tests' }
SkGoalTest >> testAWinWithAFighterLostMissesTheNoLossGoal [
	"Bob blasts himself and Dan; Cid, his ally, wins for blue."

	| battle |
	battle := self battleOn: #( '0000' ) with: {
			          ((self fighter: 'Bob' team: #blue at: 1 @ 1)
				           initiative: 5;
				           maxHp: 3;
				           addSpell: self fireball;
				           yourself).
			          ((self fighter: 'Dan' team: #red at: 2 @ 1)
				           maxHp: 3;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 4 @ 1) }.
	battle apply: (SkCast fighter: 'Bob' spell: 'Fireball' at: 2 @ 1).
	self assert: battle winner equals: #blue.
	self assert: (SkWinGoal new isMetBy: battle for: #blue).
	self deny: (SkNoLossGoal new isMetBy: battle for: #blue)
]

{ #category : 'tests' }
SkGoalTest >> testGoalsPrintAsThePlayerReadsThem [

	self assert: SkWinGoal new printString equals: 'win'.
	self assert: (SkWinByRoundGoal round: 3) printString equals: 'win by round 3'.
	self assert: SkNoLossGoal new printString equals: 'win without losing a fighter'
]
