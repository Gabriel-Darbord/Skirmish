"
I test that fighters tire late in a fight, so that none lasts for ever.
"
Class {
	#name : 'SkExhaustionTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkExhaustionTest >> battle: aBattle inRound: aNumber [
	"aBattle once its fighters did nothing up to round aNumber. Answer it."

	[ aBattle round < aNumber ] whileTrue: [ aBattle apply: (SkEndTurn fighter: aBattle currentFighter name) ].
	^ aBattle
]

{ #category : 'building' }
SkExhaustionTest >> duel [
	"Ann, who plays first, and Bob, 10 HP each, two cells apart."

	^ self duelOn: #( '000' )
]

{ #category : 'tests' }
SkExhaustionTest >> testAFightWhereNobodyActsHasAWinner [
	"Fighters tire one after the other: Ann, who plays first, falls first."

	| battle |
	battle := self duel.
	#( 'Ann' 'Bob' ) do: [ :each | battle control: each with: (TacAIController ai: SkIdleAI) ].
	battle play.
	self assert: battle winner equals: #blue.
	self
		assert: (self linesOf: (battle log last: 4))
		equals: #( 'Ann is exhausted' 'Ann loses 1 HP, 0 left' 'Ann dies' 'Team blue wins in round 17' )
]

{ #category : 'tests' }
SkExhaustionTest >> testAFighterLosesMoreHpEachRound [
	"With 10 HP, half an HP more each round, rounded up: 1, 1, 2."

	| battle first |
	first := SkBattle firstRoundOfExhaustion.
	battle := self battle: self duel inRound: first - 1.
	self assert: (battle fighterNamed: 'Ann') hp equals: 10.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob'))) equals: {
			'Bob ends the turn'.
			('Round {1}: Ann starts the turn with 6 AP and 3 MP' format: { first }).
			'Ann is exhausted'.
			'Ann loses 1 HP, 9 left' }.
	self battle: battle inRound: first + 2.
	self assert: (battle fighterNamed: 'Ann') hp equals: 6.
	self assert: (battle fighterNamed: 'Bob') hp equals: 8
]

{ #category : 'tests' }
SkExhaustionTest >> testAFighterOfALargerTeamWhoDiesOfItEndsItsTurn [

	| battle |
	battle := self
		          battle: (self battleOn: #( '0000' ) with: {
					           ((self fighter: 'Ann' team: #red at: 1 @ 1)
						            maxHp: 1;
						            initiative: 3;
						            yourself).
					           ((self fighter: 'Bob' team: #blue at: 4 @ 1)
						            initiative: 2;
						            yourself).
					           (self fighter: 'Cy' team: #red at: 2 @ 1) })
		          inRound: SkBattle firstRoundOfExhaustion.
	self deny: (battle fighterNamed: 'Ann') isAlive.
	self deny: battle isOver.
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkExhaustionTest >> testAShieldDoesNotAbsorbExhaustion [

	| ward ann battle |
	ward := (SkSpell
		         named: 'Ward'
		         cost: 1
		         range: 0
		         to: 0
		         damage: 0) withStatus: (SkStatus shield: 8 turns: 3).
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       initiative: 2;
		       addSpell: ward;
		       yourself.
	battle := self
		          battle: (self battleOn: #( '000' ) with: {
					           ann.
					           (self fighter: 'Bob' team: #blue at: 3 @ 1) })
		          inRound: SkBattle firstRoundOfExhaustion - 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Ward' at: 1 @ 1).
	self battle: battle inRound: SkBattle firstRoundOfExhaustion.
	self assert: (battle fighterNamed: 'Ann') hp equals: 9.
	self assert: ((battle fighterNamed: 'Ann') amountOf: #shield) equals: 8
]

{ #category : 'tests' }
SkExhaustionTest >> testExhaustionTellsWhatAnyRoundTakesFromAFighter [
	"A twentieth more of its max HP each round, rounded up."

	| battle first big |
	first := SkBattle firstRoundOfExhaustion.
	big := (self fighter: 'Bob' team: #blue at: 3 @ 1)
		       maxHp: 40;
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          big }.
	self assert: (battle exhaustionOf: (battle fighterNamed: 'Ann')) equals: 0.
	{
		('Ann' -> #( 0 0 1 3 )).
		('Bob' -> #( 0 0 2 10 )) } do: [ :expected |
			self
				assert: ({
						 1.
						 (first - 1).
						 first.
						 (first + 4) } collect: [ :each | battle exhaustionOf: (battle fighterNamed: expected key) inRound: each ])
				equals: expected value ]
]

{ #category : 'tests' }
SkExhaustionTest >> testNobodyOutlastsExhaustion [
	"Even healed to its full HP each turn, a fighter falls twenty rounds after the first loss at the latest, however many HP it has."

	| battle |
	battle := self duelOn: #( '000' ).
	battle fighters do: [ :each |
		self assert: (battle exhaustionOf: each inRound: SkBattle firstRoundOfExhaustion + 19) equals: each maxHp ]
]
