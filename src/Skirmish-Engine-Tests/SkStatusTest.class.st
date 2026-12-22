"
I test the rules of my subject.
"
Class {
	#name : 'SkStatusTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkStatusTest >> annKnowing: someSpells bobAt: aCell [
	"Ann of red at 1@1, who plays first and knows someSpells, against Bob of blue at aCell, on a row of six cells."

	| ann |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1) initiative: 2.
	someSpells do: [ :each | ann addSpell: each ].
	^ self battleOn: #( '000000' ) with: {
			  ann.
			  ((self fighter: 'Bob' team: #blue at: aCell)
				   initiative: 1;
				   yourself) }
]

{ #category : 'building' }
SkStatusTest >> dart [

	^ (SkSpell
		   named: 'Dart'
		   cost: 2
		   range: 1
		   to: 3
		   damage: 1) withStatus: (SkStatus poison: 2 turns: 2)
]

{ #category : 'building' }
SkStatusTest >> hex: aName giving: aStatus [

	^ (SkSpell
		   named: aName
		   cost: 1
		   range: 1
		   to: 3
		   damage: 0) withStatus: aStatus
]

{ #category : 'building' }
SkStatusTest >> selfSpell: aName giving: aStatus [

	^ (SkSpell
		   named: aName
		   cost: 1
		   range: 0
		   to: 0
		   damage: 0) withStatus: aStatus
]

{ #category : 'tests' }
SkStatusTest >> testABackstabHitsHarderFromBehind [

	| stab |
	stab := (SkSpell
		         named: 'Stab'
		         cost: 3
		         range: 1
		         to: 1
		         damage: 2) withBackstab: 3.
	{
		(#east -> #( 'Bob loses 5 HP, 5 left' )).
		(#west -> #( 'Bob loses 2 HP, 8 left' )) } do: [ :each |
			| battle |
			battle := self battleOn: #( '000' ) with: {
					          ((self fighter: 'Ann' team: #red at: 1 @ 1)
						           initiative: 2;
						           addSpell: stab;
						           yourself).
					          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
						           facing: each key;
						           yourself) }.
			self assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Stab' at: 2 @ 1))) allButFirst equals: each value ].
	self assert: stab printString equals: 'Stab (3 AP, range 1-1, 2 damage, backstab 3)'
]

{ #category : 'tests' }
SkStatusTest >> testACopyOfTheBattleKeepsTheStatuses [

	| battle copy |
	battle := self annKnowing: { self dart } bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Dart' at: 3 @ 1).
	copy := battle copy.
	self assert: ((copy fighterNamed: 'Bob') has: #poison).
	self assert: (copy hasTheStateOf: battle).
	copy apply: (SkEndTurn fighter: 'Ann').
	self deny: (copy hasTheStateOf: battle)
]

{ #category : 'tests' }
SkStatusTest >> testAHitOfNoDamageDoesNothing [

	| battle |
	battle := self annKnowing: { (self selfSpell: 'Faint' giving: (SkStatus weak: 5 turns: 1)) } bobAt: 2 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Faint' at: 1 @ 1).
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1)))
		equals: #( 'Ann casts Strike at (2@1), facing east' ).
	self assert: (battle fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkStatusTest >> testARootedFighterCannotWalk [

	| battle |
	battle := self annKnowing: { (self hex: 'Snag' giving: (SkStatus rootedFor: 1)) } bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Snag' at: 3 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle fighterNamed: 'Bob') mp equals: 0.
	self assertRejected: (battle apply: (SkMove fighter: 'Bob' to: 4 @ 1)) because: 'not enough MP'
]

{ #category : 'tests' }
SkStatusTest >> testAShieldAbsorbsDamageBeforeHp [
	"Ann shields herself for 2 turns: the rest of this one counts as the first, so the shield lasts through Bob's turn and her next."

	| battle |
	battle := self annKnowing: { self ward } bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Ward' at: 1 @ 1))) allButFirst
		equals: #( 'Ann gets shield 5 for 2 turns' ).
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: ((battle fighterNamed: 'Ann') statusOf: #shield ifNone: [ nil ]) equals: (SkStatus shield: 5 turns: 1).
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1))) allButFirst
		equals: #( 'Ann''s shield absorbs 4, 1 left' ).
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1))) allButFirst
		equals: #( 'Ann''s shield absorbs 1, 0 left' 'Ann''s shield ends' 'Ann loses 3 HP, 7 left' )
]

{ #category : 'tests' }
SkStatusTest >> testAStatusReplacesTheOneOfItsKind [

	| fighter |
	fighter := self fighter: 'Ann' team: #red at: 1 @ 1.
	fighter
		give: (SkStatus regen: 1 turns: 3);
		give: (SkStatus poison: 2 turns: 2);
		give: (SkStatus poison: 5 turns: 1).
	self assert: fighter statuses equals: {
			(SkStatus regen: 1 turns: 3).
			(SkStatus poison: 5 turns: 1) }.
	self assert: (fighter amountOf: #poison) equals: 5.
	self assert: (fighter amountOf: #might) equals: 0
]

{ #category : 'tests' }
SkStatusTest >> testHasteAndSlowChangeMpAtOnceAndNextTurn [
	"Haste for 1 turn on Ann's own turn gives her MP now, and ends with her turn. Slow for 1 turn on Bob takes MP from his next turn."

	| battle |
	battle := self
		          annKnowing: {
				          (self selfSpell: 'Hurry' giving: (SkStatus haste: 2 turns: 1)).
				          (self hex: 'Mire' giving: (SkStatus slow: 2 turns: 1)) }
		          bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Hurry' at: 1 @ 1).
	self assert: (battle fighterNamed: 'Ann') mp equals: 5.
	battle apply: (SkCast fighter: 'Ann' spell: 'Mire' at: 3 @ 1).
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Ann'))) last
		equals: 'Round 1: Bob starts the turn with 6 AP and 1 MP'.
	self assertEmpty: (battle fighterNamed: 'Ann') statuses.
	battle apply: (SkEndTurn fighter: 'Bob').
	self assert: (battle fighterNamed: 'Ann') mp equals: 3.
	self assertEmpty: (battle fighterNamed: 'Bob') statuses
]

{ #category : 'tests' }
SkStatusTest >> testHasteOnItsOwnTurnReplacesTheOldAndNeverFreesARootedFighter [

	| battle hurry |
	hurry := self selfSpell: 'Hurry' giving: (SkStatus haste: 2 turns: 1).
	battle := self annKnowing: { hurry } bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Hurry' at: 1 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Hurry' at: 1 @ 1).
	self assert: (battle fighterNamed: 'Ann') mp equals: 5.
	battle := self
		          annKnowing: {
				          hurry.
				          (self selfSpell: 'Freeze' giving: (SkStatus rootedFor: 1)) }
		          bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Freeze' at: 1 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Hurry' at: 1 @ 1).
	self assert: (battle fighterNamed: 'Ann') mp equals: 0.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) because: 'not enough MP'
]

{ #category : 'tests' }
SkStatusTest >> testMightAndWeaknessChangeTheDamageDealt [

	| battle |
	battle := self
		          annKnowing: {
				          (self selfSpell: 'Rally' giving: (SkStatus might: 2 turns: 1)).
				          (self hex: 'Hex' giving: (SkStatus weak: 3 turns: 1)) }
		          bobAt: 2 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Rally' at: 1 @ 1).
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 6 HP, 4 left' ).
	battle apply: (SkCast fighter: 'Ann' spell: 'Hex' at: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1))) allButFirst
		equals: #( 'Ann loses 1 HP, 9 left' )
]

{ #category : 'tests' }
SkStatusTest >> testMightAndWeaknessCountAsTheSpellIsCast [
	"A blast that weakens hits Ann, who comes first in turn order, then Bob: Bob still takes its full damage."

	| battle blast |
	blast := ((SkSpell
		           named: 'Sap'
		           cost: 3
		           range: 1
		           to: 3
		           damage: 3) withArea: 1) withStatus: (SkStatus weak: 2 turns: 1).
	battle := self annKnowing: { blast } bobAt: 3 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Sap' at: 2 @ 1))) allButFirst
		equals: #( 'Ann loses 3 HP, 7 left' 'Ann gets weak 2 for 1 turn' 'Bob loses 3 HP, 7 left' 'Bob gets weak 2 for 1 turn' )
]

{ #category : 'tests' }
SkStatusTest >> testPoisonActsAtTheStartOfEachTurnItLasts [

	| battle |
	battle := self annKnowing: { self dart } bobAt: 3 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Dart' at: 3 @ 1))) allButFirst
		equals: #( 'Bob loses 1 HP, 9 left' 'Bob gets poison 2 for 2 turns' ).
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Ann'))) allButFirst
		equals: #( 'Round 1: Bob starts the turn with 6 AP and 3 MP' 'Bob''s poison acts' 'Bob loses 2 HP, 7 left' ).
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle fighterNamed: 'Bob') hp equals: 5.
	self assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob'))) first equals: 'Bob''s poison ends'.
	self deny: ((battle fighterNamed: 'Bob') has: #poison)
]

{ #category : 'tests' }
SkStatusTest >> testRegenHealsAtTheStartOfATurn [

	| battle |
	battle := self annKnowing: { (self selfSpell: 'Renew' giving: (SkStatus regen: 3 turns: 2)) } bobAt: 2 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Renew' at: 1 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkCast fighter: 'Bob' spell: 'Strike' at: 1 @ 1).
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob'))) allButFirst
		equals: #( 'Round 2: Ann starts the turn with 6 AP and 3 MP' 'Ann''s regen acts' 'Ann gains 3 HP, 9 now' )
]

{ #category : 'tests' }
SkStatusTest >> testStatusesPrintWhatTheyDo [

	self assert: (SkStatus poison: 3 turns: 2) printString equals: 'poison 3 for 2 turns'.
	self assert: (SkStatus rootedFor: 1) printString equals: 'rooted for 1 turn'.
	self assert: self dart printString equals: 'Dart (2 AP, range 1-3, 1 damage, poison 2 for 2 turns)'.
	self assert: (SkStatus poison: 1 turns: 1) isHarmful.
	self deny: (SkStatus shield: 1 turns: 1) isHarmful
]

{ #category : 'tests' }
SkStatusTest >> testTheMpOfTheNextTurnAreKnownBefore [
	"Those a slowed, then a rooted fighter starts its turn with."

	| battle bob |
	battle := self
		          annKnowing: {
				          (self hex: 'Mire' giving: (SkStatus slow: 2 turns: 1)).
				          (self hex: 'Root' giving: (SkStatus rootedFor: 1)) }
		          bobAt: 3 @ 1.
	bob := battle fighterNamed: 'Bob'.
	self assert: bob nextMp equals: 3.
	battle apply: (SkCast fighter: 'Ann' spell: 'Mire' at: 3 @ 1).
	self assert: bob nextMp equals: 1.
	self assert: bob mp equals: 3.
	battle apply: (SkCast fighter: 'Ann' spell: 'Root' at: 3 @ 1).
	self assert: bob nextMp equals: 0.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: bob mp equals: 0
]

{ #category : 'tests' }
SkStatusTest >> testWisdomAddsToShieldsAndRegenOnly [

	self assert: (self ward withBonusDamage: 0 heal: 2 range: 0) status equals: (SkStatus shield: 7 turns: 2).
	self assert: (self dart withBonusDamage: 0 heal: 2 range: 0) status equals: (SkStatus poison: 2 turns: 2)
]

{ #category : 'building' }
SkStatusTest >> ward [

	^ (SkSpell
		   named: 'Ward'
		   cost: 2
		   range: 0
		   to: 2
		   damage: 0) withStatus: (SkStatus shield: 5 turns: 2)
]
