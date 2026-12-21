"
I test the rules of my subject.
"
Class {
	#name : 'SkGroundTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkGroundTest >> battleOn: rows grounds: groundRows annKnowing: someSpells bobAt: aCell [
	"Ann of red at 1@1, who plays first and knows someSpells, against Bob of blue at aCell."

	| ann |
	ann := (self fighter: 'Ann' team: #red at: 1 @ 1) initiative: 2.
	someSpells do: [ :each | ann addSpell: each ].
	^ SkBattle terrain: (SkTerrain rows: rows grounds: groundRows) fighters: {
			  ann.
			  ((self fighter: 'Bob' team: #blue at: aCell)
				   initiative: 1;
				   yourself) }
]

{ #category : 'building' }
SkGroundTest >> spellLaying: aGround [

	^ (SkSpell
		   named: 'Lay'
		   cost: 2
		   range: 1
		   to: 3
		   damage: 0) laying: aGround
]

{ #category : 'tests' }
SkGroundTest >> testABushBlocksSightButNotWalks [

	| battle |
	battle := self
		          battleOn: #( '00000' )
		          grounds: #( '.b...' )
		          annKnowing: { self fireball }
		          bobAt: 5 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 4 @ 1)) because: 'the line of sight is blocked'.
	self
		assert: (self linesOf: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)))
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' ).
	self assert: (battle hasLineOfSightFrom: 5 @ 1 to: 2 @ 1)
]

{ #category : 'tests' }
SkGroundTest >> testALaidGroundLastsItsRounds [

	| battle |
	battle := self
		          battleOn: #( '00000' )
		          grounds: #( '.....' )
		          annKnowing: { (self spellLaying: SkGround fire) }
		          bobAt: 5 @ 1.
	battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 3 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkEndTurn fighter: 'Bob').
	self assert: battle marks first rounds equals: 1.
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob'))) allButFirst first equals: 'The fire at (3@1) is gone'.
	self assertEmpty: battle marks
]

{ #category : 'tests' }
SkGroundTest >> testAPillarBlocksWalksAndSight [

	| battle |
	battle := self
		          battleOn: #( '0000' )
		          grounds: #( '.p..' )
		          annKnowing: { self fireball }
		          bobAt: 3 @ 1.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)) because: 'a pillar stands there'.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 3 @ 1)) because: 'the line of sight is blocked'
]

{ #category : 'tests' }
SkGroundTest >> testAPushThroughLavaBurnsAndATrapStopsIt [

	| battle |
	battle := self
		          battleOn: #( '00000' )
		          grounds: #( '..l..' )
		          annKnowing: { SkSpellEffectTest new shove }
		          bobAt: 2 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 2 HP, 8 left' 'Bob is pushed from (2@1) to (3@1)' 'Bob enters the lava at (3@1)'
			   'Bob loses 5 HP, 3 left' 'Bob is pushed from (3@1) to (4@1)' ).
	battle := self
		          battleOn: #( '00000' '00000' )
		          grounds: #( '.....' '.....' )
		          annKnowing: {
				          SkSpellEffectTest new shove.
				          (self spellLaying: SkGround trap) }
		          bobAt: 2 @ 2.
	battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 3 @ 1).
	battle apply: (SkEndTurn fighter: 'Ann').
	battle apply: (SkMove fighter: 'Bob' to: 2 @ 1).
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkCast fighter: 'Ann' spell: 'Shove' at: 2 @ 1).
	self assert: (battle fighterNamed: 'Bob') position equals: 3 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 2.
	self assertEmpty: battle marks
]

{ #category : 'tests' }
SkGroundTest >> testAShrineGivesMightAndASpringHealsAtTurnStart [
	"Might for 1 turn, given as Ann's turn starts, lasts that turn."

	| battle |
	battle := self
		          battleOn: #( '000' )
		          grounds: #( 'h.s' )
		          annKnowing: #(  )
		          bobAt: 2 @ 1.
	self
		assert: (self linesOf: battle log) allButFirst
		equals: #( 'Ann starts its turn on the shrine at (1@1)' 'Ann gets might 2 for 1 turn' ).
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1))) allButFirst
		equals: #( 'Bob loses 6 HP, 4 left' ).
	self assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Ann'))) allButFirst first equals: 'Ann ends the turn'.
	self deny: ((battle fighterNamed: 'Ann') has: #might).
	battle apply: (SkMove fighter: 'Bob' to: 3 @ 1).
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle fighterNamed: 'Bob') hp equals: 8
]

{ #category : 'tests' }
SkGroundTest >> testATrapSparesTheTeamThatLaidIt [

	| battle |
	battle := self
		          battleOn: #( '000' '000' )
		          grounds: #( '...' '...' )
		          annKnowing: { (self spellLaying: SkGround trap) }
		          bobAt: 3 @ 2.
	battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 2 @ 1).
	self assert: battle marks first ground sparesAllies.
	self deny: SkGround fire sparesAllies.
	self
		assert: (self linesOf: (battle apply: (SkMove fighter: 'Ann' to: 3 @ 1)))
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann steps from (2@1) to (3@1), facing east' ).
	self assert: battle marks size equals: 1
]

{ #category : 'tests' }
SkGroundTest >> testATrapStopsAWalkAndIsSprung [
	"Bob walks into Ann's trap on his turn: it roots him for the rest of it and for his next."

	| battle |
	battle := self
		          battleOn: #( '0000' )
		          grounds: #( '....' )
		          annKnowing: { (self spellLaying: SkGround trap) }
		          bobAt: 4 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 3 @ 1))) allButFirst
		equals: #( 'A trap is laid at (3@1) for 4 rounds' ).
	battle apply: (SkEndTurn fighter: 'Ann').
	self
		assert: (self linesOf: (battle apply: (SkMove fighter: 'Bob' to: 3 @ 1)))
		equals:
			#( 'Bob steps from (4@1) to (3@1), facing west' 'Bob enters the trap at (3@1)' 'Bob loses 6 HP, 4 left'
			   'Bob gets rooted for 2 turns' 'The trap at (3@1) is gone' ).
	self assert: (battle fighterNamed: 'Bob') mp equals: 0.
	self assertEmpty: battle marks.
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle fighterNamed: 'Bob') mp equals: 0.
	battle apply: (SkEndTurn fighter: 'Bob').
	battle apply: (SkEndTurn fighter: 'Ann').
	self assert: (battle fighterNamed: 'Bob') mp equals: 3
]

{ #category : 'tests' }
SkGroundTest >> testAWalkGoesAroundAHarmfulCell [

	| battle |
	battle := self
		          battleOn: #( '000' '000' '000' )
		          grounds: #( '.l.' '...' '...' )
		          annKnowing: #(  )
		          bobAt: 3 @ 3.
	self assertRejected: (battle apply: (SkMove fighter: 'Ann' to: 3 @ 1)) because: 'not enough MP'.
	self assert: (battle destinationsOf: (battle fighterNamed: 'Ann')) asSet equals: (Set withAll: {
				 (2 @ 1).
				 (1 @ 2).
				 (2 @ 2).
				 (3 @ 2).
				 (1 @ 3).
				 (2 @ 3) })
]

{ #category : 'tests' }
SkGroundTest >> testAWalkMayEndOnLava [

	| battle |
	battle := self
		          battleOn: #( '000' '000' )
		          grounds: #( '.l.' '...' )
		          annKnowing: #(  )
		          bobAt: 3 @ 2.
	self
		assert: (self linesOf: (battle apply: (SkMove fighter: 'Ann' to: 2 @ 1)))
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann enters the lava at (2@1)' 'Ann loses 5 HP, 5 left' ).
	battle apply: (SkEndTurn fighter: 'Ann').
	self
		assert: (self linesOf: (battle apply: (SkEndTurn fighter: 'Bob'))) allButFirst
		equals: #( 'Round 2: Ann starts the turn with 6 AP and 3 MP' 'Ann starts its turn on the lava at (2@1)'
			   'Ann loses 5 HP, 0 left' 'Ann dies' 'Team blue wins in round 2' )
]

{ #category : 'tests' }
SkGroundTest >> testAWallNeedsAFreeCellWithoutGround [

	| battle |
	battle := self
		          battleOn: #( '000' '000' )
		          grounds: #( '...' 'b..' )
		          annKnowing: { (self spellLaying: SkGround bramble) }
		          bobAt: 3 @ 1.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 3 @ 1)) because: 'a bramble cannot be laid there'.
	self assertRejected: (battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 1 @ 2)) because: 'a bramble cannot be laid there'.
	battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 2 @ 1).
	battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 2 @ 2).
	battle apply: (SkEndTurn fighter: 'Ann').
	self assertRejected: (battle apply: (SkMove fighter: 'Bob' to: 1 @ 2)) because: 'no path leads there'
]

{ #category : 'tests' }
SkGroundTest >> testAnAreaLaysItsGroundWhereItCan [

	| battle |
	battle := self
		          battleOn: #( '00000' )
		          grounds: #( '.....' )
		          annKnowing: { ((self spellLaying: SkGround bramble) withArea: 1) }
		          bobAt: 4 @ 1.
	self
		assert: (self linesOf: (battle apply: (SkCast fighter: 'Ann' spell: 'Lay' at: 3 @ 1))) allButFirst
		equals: #( 'A bramble is laid at (2@1) for 3 rounds' 'A bramble is laid at (3@1) for 3 rounds' )
]

{ #category : 'tests' }
SkGroundTest >> testEveryMapLetterNamesAGround [

	SkGround mapLetters keysAndValuesDo: [ :letter :name | self assert: (SkGround named: name) name equals: name ].
	self assert: SkGround all size equals: 12.
	self assert: (SkGround named: 'lava') equals: SkGround lava.
	self
		should: [ SkTerrain rows: #( '00' ) grounds: #( '.' ) ]
		raise: Error
		whoseDescriptionIncludes: 'as wide as the map'
		description: 'width'
]

{ #category : 'tests' }
SkGroundTest >> testOnlyAStillSpellLaysAGround [

	self
		should: [ SkSpellEffectTest new shove laying: SkGround fire ]
		raise: Error
		whoseDescriptionIncludes: 'neither leaps, pushes nor pulls'
		description: 'push, then lay'.
	self
		should: [ (self spellLaying: SkGround fire) withPush: 1 ]
		raise: Error
		whoseDescriptionIncludes: 'neither leaps, pushes nor pulls'
		description: 'lay, then push'.
	self assert: (self spellLaying: SkGround trap) printString equals: 'Lay (2 AP, range 1-3, lays trap)'
]
