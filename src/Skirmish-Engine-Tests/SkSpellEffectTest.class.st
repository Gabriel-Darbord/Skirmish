"
I test the spells that move fighters: push, pull and leap.
"
Class {
	#name : 'SkSpellEffectTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkSpellEffectTest >> battleOn: rows annCasting: aSpell bobAt: aCell [
	"Ann of red at 1@1, who plays first and knows aSpell, against Bob of blue at aCell."

	^ self battleOn: rows with: {
			  ((self fighter: 'Ann' team: #red at: 1 @ 1)
				   initiative: 2;
				   addSpell: aSpell;
				   yourself).
			  ((self fighter: 'Bob' team: #blue at: aCell)
				   initiative: 1;
				   yourself) }
]

{ #category : 'building' }
SkSpellEffectTest >> charge [

	^ SkSpell
		  leapNamed: 'Charge'
		  cost: 3
		  range: 2
		  to: 3
]

{ #category : 'building' }
SkSpellEffectTest >> gust [

	^ (SkSpell
		   named: 'Gust'
		   cost: 2
		   range: 1
		   to: 3
		   damage: 1) withPush: 2
]

{ #category : 'building' }
SkSpellEffectTest >> hook [

	^ (SkSpell
		   named: 'Hook'
		   cost: 3
		   range: 2
		   to: 4
		   damage: 1) withPull: 2
]

{ #category : 'building' }
SkSpellEffectTest >> shove [

	^ (SkSpell
		   named: 'Shove'
		   cost: 2
		   range: 1
		   to: 1
		   damage: 2) withPush: 2
]

{ #category : 'tests' }
SkSpellEffectTest >> testACliffStopsAPullWithoutDamage [

	| battle |
	battle := self battleOn: #( '0200' ) annCasting: self hook bobAt: 4 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Hook' at: 4 @ 1)) because: 'the line of sight is blocked'.
	battle := self battleOn: #( '2200' ) annCasting: self hook bobAt: 4 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Hook' at: 4 @ 1))) allButFirst
		equals: #( 'Bob loses 1 HP, 9 left' 'Bob is pulled from (4@1) to (3@1)' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testACliffStopsAPushAsAWallDoes [

	| battle |
	battle := self battleOn: #( '0002' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (3@1)' 'Bob crashes, 1 cell short' 'Bob loses 1 HP, 7 left' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testACollisionCanKillAndWin [

	| battle |
	battle := self battleOn: #( '00' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 3;
				           yourself) }.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals:
		#( 'Bob loses 2 HP, 1 left' 'Bob crashes, 2 cells short' 'Bob loses 1 HP, 0 left' 'Bob dies' 'Team red wins in round 1' ).
	self assert: battle isOver
]

{ #category : 'tests' }
SkSpellEffectTest >> testAFallCanKill [

	| battle |
	battle := SkBattle terrain: (SkTerrain rows: #( '2200' ) grounds: #( '..l.' )) fighters: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 4;
				           yourself) }.
	self
		assert: ((self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst: 3)
		equals: #( 'Bob falls 2 levels' 'Bob loses 2 HP, 0 left' 'Bob dies' 'Team red wins in round 1' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testAFighterStopsAPush [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1).
			          (self fighter: 'Cid' team: #blue at: 4 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1).
	self assert: (battle fighterNamed: 'Bob') position equals: 3 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 7.
	self assert: (battle fighterNamed: 'Cid') hp equals: 10
]

{ #category : 'tests' }
SkSpellEffectTest >> testALeapClimbsTwoLevelsAtMost [

	| battle |
	battle := self battleOn: #( '00200' ) annCasting: self charge bobAt: 5 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 3 @ 1).
	self assert: (battle fighterNamed: 'Ann') position equals: 3 @ 1.
	battle := self battleOn: #( '00300' ) annCasting: self charge bobAt: 5 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 3 @ 1)) because: 'the cell is too high to leap to'
]

{ #category : 'tests' }
SkSpellEffectTest >> testALeapComesDownFromAnyHeightUnharmed [

	| battle |
	battle := self battleOn: #( '90000' ) annCasting: self charge bobAt: 5 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 3 @ 1)))
		equals: #( 'Ann casts Charge at (3@1), facing east' 'Ann leaps from (1@1) to (3@1), facing east' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testALeapMovesTheCasterWithoutSpendingMp [

	| battle ann |
	battle := self battleOn: #( '00000' ) annCasting: self charge bobAt: 5 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 4 @ 1)))
		equals: #( 'Ann casts Charge at (4@1), facing east' 'Ann leaps from (1@1) to (4@1), facing east' ).
	ann := battle fighterNamed: 'Ann'.
	self assert: ann position equals: 4 @ 1.
	self assert: ann mp equals: 3.
	self assert: ann ap equals: 3
]

{ #category : 'tests' }
SkSpellEffectTest >> testALeapNeedsAFreeCellToLandOn [

	| battle |
	battle := self battleOn: #( '0~00' ) annCasting: self charge bobAt: 3 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 3 @ 1)) because: 'nobody can land there'.
	battle := self battleOn: #( '00~0' ) annCasting: self charge bobAt: 4 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Charge' at: 3 @ 1)) because: 'nobody can land there'.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPullOffACliffIsAFall [

	| battle |
	battle := self battleOn: #( '00022' ) annCasting: self hook bobAt: 4 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Hook' at: 4 @ 1))) allButFirst
		equals: #( 'Bob loses 1 HP, 9 left' 'Bob is pulled from (4@1) to (3@1)' 'Bob falls 2 levels' 'Bob loses 2 HP, 7 left' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPullStopsNextToTheCasterWithoutDamage [

	| battle |
	battle := self battleOn: #( '000000' ) annCasting: self hook bobAt: 4 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Hook' at: 4 @ 1))) allButFirst
		equals: #( 'Bob loses 1 HP, 9 left' 'Bob is pulled from (4@1) to (2@1)' ).
	battle := self battleOn: #( '000000' ) annCasting: self hook bobAt: 3 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Hook' at: 3 @ 1).
	self assert: (battle fighterNamed: 'Bob') position equals: 2 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 9
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPushClimbsAStep [

	| battle |
	battle := self battleOn: #( '0012' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (4@1)' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPushMovesTheTargetAwayAlongTheLine [

	| battle |
	battle := self battleOn: #( '000000' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1)))
		equals: #( 'Ann casts Shove at (2@1), facing east' 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (4@1)' ).
	self assert: (battle fighterNamed: 'Bob') position equals: 4 @ 1.
	self assert: (battle fighterNamed: 'Bob') facing equals: #south
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPushOffACliffIsAFallThatEndsIt [

	| battle |
	battle := self battleOn: #( '33000' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (3@1)' 'Bob falls 3 levels' 'Bob loses 4 HP, 4 left' ).
	battle := self battleOn: #( '22000' ) annCasting: self shove bobAt: 2 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1).
	self assert: (battle fighterNamed: 'Bob') position equals: 3 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 6
]

{ #category : 'tests' }
SkSpellEffectTest >> testAPushStoppedEarlyDealsADamageForEachCellLeft [
	"The edge of the map, water and a rock stop it alike."

	| battle |
	battle := self battleOn: #( '000' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (3@1)' 'Bob crashes, 1 cell short' 'Bob loses 1 HP, 7 left' ).
	battle := self battleOn: #( '00~0' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob crashes, 2 cells short' 'Bob loses 2 HP, 6 left' ).
	self assert: (battle fighterNamed: 'Bob') position equals: 2 @ 1.
	battle := SkBattle terrain: (SkTerrain rows: #( '0000' ) grounds: #( '..k.' )) fighters: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1).
	self assert: (battle fighterNamed: 'Bob') hp equals: 6
]

{ #category : 'tests' }
SkSpellEffectTest >> testAStepDownIsNoFall [

	| battle |
	battle := self battleOn: #( '2210' ) annCasting: self shove bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (4@1)' )
]

{ #category : 'tests' }
SkSpellEffectTest >> testATargetOutOfLineIsNotPushed [

	| battle |
	battle := self battleOn: #( '0000' '0000' ) annCasting: self gust bobAt: 2 @ 2.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Gust' at: 2 @ 2))) allButFirst
		equals: #( 'Bob loses 1 HP, 9 left' ).
	self assert: (battle fighterNamed: 'Bob') position equals: 2 @ 2
]

{ #category : 'tests' }
SkSpellEffectTest >> testMovingSpellsPrintWhatTheyDo [

	self assert: self shove printString equals: 'Shove (2 AP, range 1-1, 2 damage, push 2)'.
	self assert: self hook printString equals: 'Hook (3 AP, range 2-4, 1 damage, pull 2)'.
	self assert: self charge printString equals: 'Charge (3 AP, range 2-3, leap)'.
	self
		assert: ((SkSpell
				  named: 'Rescue'
				  cost: 3
				  range: 2
				  to: 4
				  damage: 0) withPull: 2) printString
		equals: 'Rescue (3 AP, range 2-4, pull 2)'
]

{ #category : 'tests' }
SkSpellEffectTest >> testNobodyFallsOnAnybody [

	| battle |
	battle := self battleOn: #( '2200' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1).
			          (self fighter: 'Cid' team: #blue at: 3 @ 1) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1).
	self assert: (battle fighterNamed: 'Bob') position equals: 2 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 6
]

{ #category : 'tests' }
SkSpellEffectTest >> testOnlySpellsWithoutAnAreaPushOrPull [

	self
		should: [ self fireball withPush: 1 ]
		raise: Error
		whoseDescriptionIncludes: 'neither pushes nor pulls'
		description: 'push'.
	self
		should: [ self shove withArea: 1 ]
		raise: Error
		whoseDescriptionIncludes: 'neither pushes nor pulls'
		description: 'area'.
	self
		should: [ self charge withPull: 1 ]
		raise: Error
		whoseDescriptionIncludes: 'A leap neither'
		description: 'leap'.
	self
		should: [ self strike withPush: 0 ]
		raise: Error
		whoseDescriptionIncludes: '1 or more'
		description: 'zero'.
	self
		should: [
				SkSpell
					leapNamed: 'Hop'
					cost: 1
					range: 0
					to: 2 ]
		raise: Error
		whoseDescriptionIncludes: '1 cell or more'
		description: 'leap range'
]

{ #category : 'tests' }
SkSpellEffectTest >> testTheGroundAtTheFootOfACliffActsAfterTheFall [

	| battle |
	battle := SkBattle terrain: (SkTerrain rows: #( '2200' ) grounds: #( '..l.' )) fighters: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 2;
				           addSpell: self shove;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	self
		assert: ((self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) copyFrom: 3 to: 6)
		equals: #( 'Bob is pushed from (2@1) to (3@1)' 'Bob falls 2 levels' 'Bob loses 2 HP, 6 left' 'Bob enters the lava at (3@1)' )
]
