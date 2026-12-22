"
I test SkCast: AP spent, range, damage, death and the win.
"
Class {
	#name : 'SkCastTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkCastTest >> bolt [
	"A spell that reaches 1 to 4 cells away."

	^ SkSpell
		  named: 'Bolt'
		  cost: 2
		  range: 1
		  to: 4
		  damage: 2
]

{ #category : 'helpers' }
SkCastTest >> mage: aName team: aTeam at: aCell [
	"A fighter who casts Fireball, and plays first."

	^ (self fighter: aName team: aTeam at: aCell)
		  initiative: 5;
		  addSpell: self fireball;
		  yourself
]

{ #category : 'tests' }
SkCastTest >> testABlastThatKillsTheLastEnemyAndAnAllyStillWins [
	"The winner is decided once all are hit, not by the order of the hits."

	| battle |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          (self mage: 'Ann' team: #red at: 1 @ 1).
			          ((self fighter: 'Bob' team: #blue at: 3 @ 1)
				           maxHp: 3;
				           yourself).
			          ((self fighter: 'Dan' team: #red at: 3 @ 2)
				           maxHp: 3;
				           yourself) }.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 3 @ 1)))
		equals: #( 'Ann casts Fireball at (3@1), facing east' 'Bob loses 3 HP, 0 left' 'Bob dies' 'Dan loses 3 HP, 0 left'
			   'Dan dies' 'Team red wins in round 1' ).
	self assert: battle isOver
]

{ #category : 'tests' }
SkCastTest >> testABlastThatLeavesNobodyIsADraw [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          ((self mage: 'Ann' team: #red at: 1 @ 1)
				           maxHp: 3;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 3;
				           yourself) }.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1)))
		equals: #( 'Ann casts Fireball at (2@1), facing east' 'Ann loses 3 HP, 0 left' 'Ann dies' 'Bob loses 3 HP, 0 left'
			   'Bob dies' 'Draw in round 1' ).
	self assert: battle isOver.
	self assert: battle log last isDraw
]

{ #category : 'tests' }
SkCastTest >> testADeadFighterDoesNotBlockTheLine [
	"Ann kills Ben, her ally next to her; then she can bolt Bob over his body."

	| battle |
	battle := self battleOn: #( '0000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: self bolt;
				           maxAp: 30;
				           yourself).
			          ((self fighter: 'Ben' team: #red at: 2 @ 1)
				           maxHp: 4;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 4 @ 1) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 4 @ 1)) because: 'the line of sight is blocked'.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	self deny: (battle fighterNamed: 'Ben') isAlive.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 4 @ 1)) first isRejected
]

{ #category : 'tests' }
SkCastTest >> testAFighterBetweenBlocksTheLine [

	| battle |
	battle := self battleOn: #( '0000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: self bolt;
				           yourself).
			          (self fighter: 'Ben' team: #red at: 2 @ 1).
			          (self fighter: 'Bob' team: #blue at: 4 @ 1) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 4 @ 1)) because: 'the line of sight is blocked'.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 2 @ 1)) first isRejected
]

{ #category : 'tests' }
SkCastTest >> testAHigherCellBetweenBlocksTheLine [
	"A hill of height 2 stands between Ann and Bob, both at height 0. Cy, at height 2 on the hill's far side, sees over it."

	| battle |
	battle := self battleOn: #( '00200' '00002' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: self bolt;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 4 @ 1).
			          (self fighter: 'Cy' team: #blue at: 5 @ 2) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 4 @ 1)) because: 'the line of sight is blocked'.
	self assert: (battle hasLineOfSightFrom: 5 @ 2 to: 1 @ 1)
]

{ #category : 'tests' }
SkCastTest >> testANeighbourOrTheCastersOwnCellIsAlwaysInSight [

	| battle |
	battle := self battleOn: #( '090' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assert: (battle hasLineOfSightFrom: 1 @ 1 to: 1 @ 1).
	self assert: (battle hasLineOfSightFrom: 1 @ 1 to: 2 @ 1).
	self deny: (battle hasLineOfSightFrom: 1 @ 1 to: 3 @ 1)
]

{ #category : 'tests' }
SkCastTest >> testAnAreaSpellAtAnEmptyCellHitsAround [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          (self mage: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 4 @ 1) }.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 3 @ 1)))
		equals: #( 'Ann casts Fireball at (3@1), facing east' 'Bob loses 3 HP, 7 left' )
]

{ #category : 'tests' }
SkCastTest >> testAnAreaSpellHitsEveryFighterAroundInTurnOrder [
	"Bob on the target cell, Cid next to him and Ann's ally Dan are hit. Eve stands two steps away, across a corner, and is not."

	| battle events |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          (self mage: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1).
			          (self fighter: 'Cid' team: #blue at: 4 @ 1).
			          (self fighter: 'Dan' team: #red at: 3 @ 2).
			          (self fighter: 'Eve' team: #blue at: 4 @ 2) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 3 @ 1).
	self
		assert: (self linesOf: events)
		equals:
		#( 'Ann casts Fireball at (3@1), facing east' 'Bob loses 3 HP, 7 left' 'Cid loses 3 HP, 7 left' 'Dan loses 3 HP, 7 left' ).
	self assert: (battle fighterNamed: 'Eve') hp equals: 10
]

{ #category : 'tests' }
SkCastTest >> testAreaMakesANewSpellThatPrintsIt [

	| strike wide |
	strike := self strike.
	wide := strike withArea: 2.
	self assert: strike area equals: 0.
	self assert: wide area equals: 2.
	self assert: wide isReadOnlyObject.
	self assert: wide printString equals: 'Strike (3 AP, range 1-1, 4 damage, area 2)'.
	self assert: strike printString equals: 'Strike (3 AP, range 1-1, 4 damage)'.
	self
		should: [ strike withArea: -1 ]
		raise: Error
		whoseDescriptionIncludes: 'area is a whole number'
		description: 'An area is never negative'
]

{ #category : 'tests' }
SkCastTest >> testCastBelowTheMinimumRangeIsRejected [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Bolt'
				        cost: 2
				        range: 2
				        to: 3
				        damage: 3);
		       yourself.
	battle := self battleOn: #( '0000' '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 1 @ 2) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 1 @ 2)) because: 'the cell is out of range'.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1)) first isRejected.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 4 @ 1)) first isRejected
]

{ #category : 'tests' }
SkCastTest >> testCastBeyondTheMaximumRangeIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1)) because: 'the cell is out of range'
]

{ #category : 'tests' }
SkCastTest >> testCastOfAnUnknownSpellIsRejected [

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	self
		assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1))
		because: 'Ann has no spell named Fireball'
]

{ #category : 'tests' }
SkCastTest >> testCastOnAMalformedCellIsRejected [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Bolt'
				        cost: 4
				        range: 1
				        to: 3
				        damage: 3);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	{
		(2.5 @ 1).
		nil.
		'B1' } do: [ :each |
		self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: each)) because: 'the cell is outside the map' ].
	self assert: ann ap equals: 6
]

{ #category : 'tests' }
SkCastTest >> testCastOnAnEmptyCellSpendsApAndHitsNoOne [

	| ann battle events |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	self assert: (self linesOf: events) equals: #( 'Ann casts Strike at (2@1), facing east' ).
	self assert: ann ap equals: 3
]

{ #category : 'tests' }
SkCastTest >> testCastOutsideTheMapIsRejected [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Bolt'
				        cost: 1
				        range: 1
				        to: 3
				        damage: 3);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 1 @ 0)) because: 'the cell is outside the map'
]

{ #category : 'tests' }
SkCastTest >> testCastSpendsApAndDamagesTheFighterOnTheCell [

	| ann bob battle events |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	bob := self fighter: 'Bob' team: #blue at: 2 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          bob }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	self assert: (self linesOf: events) equals: #( 'Ann casts Strike at (2@1), facing east' 'Bob loses 4 HP, 6 left' ).
	self assert: ann ap equals: 3.
	self assert: ann mp equals: 3.
	self assert: bob hp equals: 6
]

{ #category : 'tests' }
SkCastTest >> testCastTurnsTheCasterTowardTheCell [

	| ann battle |
	ann := self fighter: 'Ann' team: #red at: 2 @ 2.
	battle := self battleOn: #( '000' '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	self assert: ann facing equals: #north
]

{ #category : 'tests' }
SkCastTest >> testCastWithoutEnoughApIsRejectedAndChangesNothing [

	| ann bob battle logSize |
	ann := self fighter: 'Ann' team: #red at: 1 @ 1.
	bob := self fighter: 'Bob' team: #blue at: 2 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          bob }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	logSize := battle log size.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1)) because: 'not enough AP'.
	self assert: ann ap equals: 0.
	self assert: bob hp equals: 2.
	self assert: battle log size equals: logSize
]

{ #category : 'tests' }
SkCastTest >> testCasterKilledByItsOwnSpellEndsItsTurn [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Blast'
				        cost: 1
				        range: 0
				        to: 0
				        damage: 20);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Cat' team: #red at: 2 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Blast' at: 1 @ 1).
	self
		assert: (self linesOf: events)
		equals:
		#( 'Ann casts Blast at (1@1), facing south' 'Ann loses 10 HP, 0 left' 'Ann dies' 'Ann ends the turn' 'Round 1: Cat starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests' }
SkCastTest >> testDamageNeverTakesMoreThanTheHpLeft [

	| ann bob battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 25);
		       yourself.
	bob := self fighter: 'Bob' team: #blue at: 2 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          bob.
			          (self fighter: 'Cy' team: #blue at: 3 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	self assert: (events at: 2) amount equals: 10.
	self assert: (events at: 2) hp equals: 0.
	self assert: bob hp equals: 0
]

{ #category : 'tests' }
SkCastTest >> testDeathFreesTheCellAndLeavesTheFightGoingWhileTheTeamLives [

	| ann bob battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	bob := self fighter: 'Bob' team: #blue at: 2 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          bob.
			          (self fighter: 'Cy' team: #blue at: 3 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	self assert: (self linesOf: events) equals: #( 'Ann casts Smite at (2@1), facing east' 'Bob loses 10 HP, 0 left'
	   'Bob dies' ).
	self deny: bob isAlive.
	self deny: (battle isTaken: 2 @ 1).
	self deny: battle isOver.
	self assert: (battle livingFighters collect: [ :each | each name ]) equals: #( 'Ann' 'Cy' )
]

{ #category : 'tests' }
SkCastTest >> testHealingAFighterWithAllItsHpGivesNothing [

	| battle events |
	battle := self battleOn: #( '000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: self mend;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Mend' at: 2 @ 1).
	self assert: (self linesOf: events) last equals: 'Bob gains 0 HP, 10 now'.
	self assert: (battle fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkCastTest >> testHealingGivesBackHpUpToTheMaximum [
	"Ann strikes Ben, her ally, for 4, then heals him twice: 3 HP, then the 1 he still lacks."

	| ann ben battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: self mend;
		       maxAp: 9;
		       yourself.
	ben := self fighter: 'Ben' team: #red at: 2 @ 1.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          ben.
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1).
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Mend' at: 2 @ 1).
	self assert: (self linesOf: events) equals: #( 'Ann casts Mend at (2@1), facing east' 'Ben gains 3 HP, 9 now' ).
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Mend' at: 2 @ 1).
	self assert: (self linesOf: events) last equals: 'Ben gains 1 HP, 10 now'.
	self assert: ben hp equals: 10.
	self assert: ann ap equals: 2
]

{ #category : 'tests' }
SkCastTest >> testHealingSpellsHealSomething [

	self
		should: [
				SkSpell
					named: 'Soothe'
					cost: 1
					range: 0
					to: 2
					heal: 0 ]
		raise: Error
		whoseDescriptionIncludes: '1 HP or more'
		description: 'Healing nothing, it would be a spell of 0 damage'
]

{ #category : 'tests' }
SkCastTest >> testHealingSpellsPrintWhatTheyHeal [

	self assert: self mend printString equals: 'Mend (2 AP, range 0-3, heals 3)'.
	self assert: self strike printString equals: 'Strike (3 AP, range 1-1, 4 damage)'.
	self assert: self mend isHealing.
	self deny: self strike isHealing
]

{ #category : 'tests' }
SkCastTest >> testHighGroundSeesOverLowerHills [
	"Ann stands at height 2: the hill of height 1 between her and Bob does not hide him, but a hill of height 3 would."

	| battle |
	battle := self battleOn: #( '2100' '2300' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: self bolt;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1).
			          (self fighter: 'Cy' team: #blue at: 3 @ 2) }.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1)) first isRejected.
	self deny: (battle hasLineOfSightFrom: 1 @ 2 to: 3 @ 2)
]

{ #category : 'tests' }
SkCastTest >> testLastEnemyDyingWinsTheBattle [

	| ann battle events |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	self
		assert: (self linesOf: events)
		equals: #( 'Ann casts Smite at (2@1), facing east' 'Bob loses 10 HP, 0 left' 'Bob dies' 'Team red wins in round 1' ).
	self assert: battle isOver.
	self assert: battle winner equals: #red.
	self assert: events last winner equals: #red.
	self deny: events last isDraw
]

{ #category : 'tests' }
SkCastTest >> testNoActionIsLegalOnceTheBattleIsOver [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Smite'
				        cost: 3
				        range: 1
				        to: 1
				        damage: 10);
		       yourself.
	battle := self battleOn: #( '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Smite' at: 2 @ 1).
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) because: 'the battle is over'.
	self assertRejected: (battle apply: (SkEndTurn fighter: 'Ann')) because: 'the battle is over'
]

{ #category : 'tests' }
SkCastTest >> testRangeCountsCellsAlongTheGrid [

	| ann battle |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: (SkSpell
				        named: 'Bolt'
				        cost: 1
				        range: 1
				        to: 2
				        damage: 3);
		       yourself.
	battle := self battleOn: #( '000' '000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 3 @ 2) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 2)) because: 'the cell is out of range'.
	self deny: (battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 2 @ 2)) first isRejected
]

{ #category : 'tests' }
SkCastTest >> testRangeIsCheckedBeforeTheLine [
	"Bob is both out of Strike's range and behind Ben: the range is the reason given."

	| battle |
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Ben' team: #red at: 2 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 3 @ 1)) because: 'the cell is out of range'
]

{ #category : 'tests' }
SkCastTest >> testSpellsNeverChange [

	self
		should: [
				self strike
					setName: 'Nuke'
					cost: 0
					range: 0
					to: 9
					damage: 99
					heal: 0 ]
		raise: ModificationForbidden
]

{ #category : 'tests' }
SkCastTest >> testSpellsRefuseNegativeOrInvertedValues [

	self
		should: [
				SkSpell
					named: 'Heal'
					cost: 1
					range: 1
					to: 1
					damage: -5 ]
		raise: Error
		whoseDescriptionIncludes: '0 or more'
		description: 'Negative damage would heal'.
	self
		should: [
				SkSpell
					named: 'Drain'
					cost: 1
					range: 1
					to: 1
					heal: -5 ]
		raise: Error
		whoseDescriptionIncludes: '0 or more'
		description: 'Negative healing would damage'.
	self
		should: [
				SkSpell
					named: 'Free'
					cost: -1
					range: 1
					to: 1
					damage: 5 ]
		raise: Error
		whoseDescriptionIncludes: '0 or more'
		description: 'A negative cost would add AP'.
	self
		should: [
				SkSpell
					named: 'Odd'
					cost: 1
					range: 3
					to: 2
					damage: 5 ]
		raise: Error
		whoseDescriptionIncludes: 'minimum range is above'
		description: 'Such a spell reaches nothing'
]

{ #category : 'tests' }
SkCastTest >> testTheCasterInItsOwnBlastIsHit [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          (self mage: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1)))
		equals: #( 'Ann casts Fireball at (2@1), facing east' 'Ann loses 3 HP, 7 left' 'Bob loses 3 HP, 7 left' )
]

{ #category : 'tests' }
SkCastTest >> testTheCellsInRangeCountThoseOutOfSight [
	"Bolt reaches 2 cells. The wall at 2@1 hides 3@1, where the battle refuses the cast, though it is in range."

	| ann bolt battle |
	bolt := SkSpell
		        named: 'Bolt'
		        cost: 1
		        range: 2
		        to: 2
		        damage: 3.
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1)
		       addSpell: bolt;
		       yourself.
	battle := self battleOn: #( '0900' '0000' ) with: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 4 @ 2) }.
	self assert: (battle cellsInRangeOf: bolt from: ann) equals: {
			(3 @ 1).
			(2 @ 2) }.
	self deny: (battle isLegal: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1))
]

{ #category : 'tests' }
SkCastTest >> testTheLastOfATeamKillingItselfLosesTheBattle [

	| battle events |
	battle := self battleOn: #( '000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           addSpell: (SkSpell
						            named: 'Blast'
						            cost: 1
						            range: 0
						            to: 0
						            damage: 20);
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	events := battle apply: (SkCast fighter: 'Ann' spell: 'Blast' at: 1 @ 1).
	self
		assert: (self linesOf: events)
		equals: #( 'Ann casts Blast at (1@1), facing south' 'Ann loses 10 HP, 0 left' 'Ann dies' 'Team blue wins in round 1' ).
	self assert: battle winner equals: #blue
]
