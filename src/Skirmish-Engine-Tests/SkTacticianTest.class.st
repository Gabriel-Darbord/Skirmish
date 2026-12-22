Class {
	#name : 'SkTacticianTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkTacticianTest >> ann [
	"Ann of red, who plays first, played by a tactician once in a battle."

	^ (SkFighter named: 'Ann' team: #red)
		  initiative: 5;
		  yourself
]

{ #category : 'building' }
SkTacticianTest >> play: aBattle [
	"Ann's turn, as log lines."

	aBattle control: 'Ann' with: (TacAIController ai: SkTacticianAI).
	^ self linesOf: aBattle playTurn
]

{ #category : 'tests' }
SkTacticianTest >> testStatusesAddToAFightersWorthOrTakeFromIt [
	"Regen is worth nothing to a fighter whose HP are full."

	| ai plain worth |
	ai := SkTacticianAI new.
	plain := ai worthOfFighter: (self fighter: 'Ann' team: #red at: 1 @ 1).
	worth := [ :status |
		         (ai worthOfFighter: ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           give: status;
				           yourself)) - plain ].
	self assert: (worth value: (SkStatus shield: 5 turns: 2)) equals: 5.
	self assert: (worth value: (SkStatus poison: 3 turns: 2)) equals: -6.
	self assert: (worth value: (SkStatus might: 2 turns: 1)) equals: 4.
	self assert: (worth value: (SkStatus rootedFor: 1)) equals: -3.
	self assert: (worth value: (SkStatus regen: 3 turns: 3)) equals: 0.
	SkStatus kinds do: [ :kind | self assert: (SkTacticianAI statusWorths includesKey: kind) ]
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianClosesInOnAnEnemyItCannotSee [
	"Ann stands at the reach of her spell, but a rock hides Bob."

	| battle |
	battle := SkBattle terrain: (SkTerrain rows: #( '00000' '00000' ) grounds: #( '..k..' '.....' )) fighters: {
			          (self ann
				           position: 1 @ 1;
				           maxMp: 1;
				           addSpell: self fireball;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 5 @ 1) }.
	self play: battle.
	self deny: (battle fighterNamed: 'Ann') position equals: 1 @ 1
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianDoesNotStandOnAGroundThatHarmsIt [
	"Ann can strike only next to Bob. The lava is the nearest cell she can reach, and walks go round it, so she stays."

	| battle |
	battle := SkBattle terrain: (SkTerrain rows: #( '0000000' ) grounds: #( '.l.....' )) fighters: {
			          ((SkFighter named: 'Ann' team: #red)
				           initiative: 5;
				           position: 1 @ 1;
				           addSpell: self strike;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	self play: battle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: (battle fighterNamed: 'Ann') hp equals: (battle fighterNamed: 'Ann') maxHp
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianDoesNotTakeABeaconOnAGroundThatHarmsIt [
	"The beacon at 2@1 lies on lava, the one at 1@3 on grass, further away."

	| battle terrain |
	terrain := (SkTerrain rows: #( '0000000' '0000000' '0000000' ) grounds: #( '.l.....' '.......' '.......' ))
		           beacons: {
				           (2 @ 1).
				           (1 @ 3) }
		           sight: nil;
		           yourself.
	battle := SkBattle terrain: terrain fighters: {
			          (self ann
				           position: 1 @ 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	self play: battle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3.
	self assert: (battle fighterNamed: 'Ann') hp equals: (battle fighterNamed: 'Ann') maxHp
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianFinishesAWoundedEnemyFirst [

	| battle lines |
	battle := self battleOn: #( '00000' ) with: {
			          (self ann
				           position: 3 @ 1;
				           addSpell: self strike;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 2 @ 1).
			          ((self fighter: 'Dee' team: #blue at: 4 @ 1)
				           loseHp: 6;
				           yourself) }.
	lines := self play: battle.
	self
		assert: (lines select: [ :each | each includesSubstring: 'casts' ])
		equals: #( 'Ann casts Strike at (4@1), facing east' 'Ann casts Strike at (2@1), facing west' ).
	self deny: (battle fighterNamed: 'Dee') isAlive.
	self assert: (battle fighterNamed: 'Cid') hp equals: 6
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianHealsTheMostWoundedAllyFirst [

	| battle lines |
	battle := self battleOn: #( '000000' '000000' ) with: {
			          (self ann
				           position: 1 @ 1;
				           addSpell: self mend;
				           yourself).
			          ((self fighter: 'Bob' team: #red at: 1 @ 2)
				           loseHp: 2;
				           yourself).
			          ((self fighter: 'Cy' team: #red at: 3 @ 1)
				           loseHp: 6;
				           yourself).
			          (self fighter: 'Eve' team: #blue at: 6 @ 2) }.
	lines := self play: battle.
	self assert: (lines detect: [ :each | each includesSubstring: 'casts' ]) equals: 'Ann casts Mend at (3@1), facing east'.
	self assert: (battle fighterNamed: 'Cy') hp equals: 10.
	self assert: (battle fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianLeapsToStrike [

	| battle lines |
	battle := self battleOn: #( '000000' ) with: {
			          (self ann
				           position: 1 @ 1;
				           maxMp: 0;
				           addSpell: self strike;
				           addSpell: (SkSpell
						            leapNamed: 'Charge'
						            cost: 2
						            range: 2
						            to: 3);
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 5 @ 1) }.
	lines := self play: battle.
	self assert: (lines includes: 'Ann leaps from (1@1) to (4@1), facing east').
	self assert: (lines includes: 'Ann casts Strike at (5@1), facing east').
	self assert: (battle fighterNamed: 'Bob') hp equals: 6
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianSparesItsOwnTeam [
	"A fireball at Cid would burn Bob too: Ann aims next to Cid instead."

	| battle |
	battle := self battleOn: #( '000000' '000000' '000000' ) with: {
			          (self ann
				           position: 1 @ 2;
				           addSpell: self fireball;
				           yourself).
			          (self fighter: 'Bob' team: #red at: 4 @ 1).
			          (self fighter: 'Cid' team: #blue at: 4 @ 2) }.
	self play: battle.
	self assert: (battle fighterNamed: 'Cid') hp equals: 7.
	self assert: (battle fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianWalksAroundWaterToReachItsEnemy [
	"Counted in cells, the shore is the nearest to Bob; counted in steps, the ford is."

	| battle |
	battle := self battleOn: #( '00~00' '00~00' '00000' ) with: {
			          (self ann
				           position: 1 @ 1;
				           addSpell: self strike;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 5 @ 1) }.
	self play: battle.
	self assert: (battle fighterNamed: 'Ann') position equals: 2 @ 3
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianWalksUpToTheReachOfItsSpells [

	| battle |
	battle := self battleOn: #( '0000000000' ) with: {
			          (self ann
				           position: 1 @ 1;
				           addSpell: (SkSpell
						            named: 'Bolt'
						            cost: 3
						            range: 2
						            to: 4
						            damage: 3);
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 10 @ 1) }.
	self play: battle.
	self assert: (battle fighterNamed: 'Ann') position equals: 4 @ 1
]

{ #category : 'tests' }
SkTacticianTest >> testTheTacticianWeighsASpellOfNoCost [

	| battle lines |
	battle := self battleOn: #( '0000' ) with: {
			          (self ann
				           position: 1 @ 1;
				           addSpell: self strike;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           addSpell: (SkSpell
						            named: 'Wave'
						            cost: 0
						            range: 0
						            to: 0
						            damage: 1);
				           yourself) }.
	lines := self play: battle.
	self assert: (lines includes: 'Ann casts Strike at (2@1), facing east').
	self deny: (lines anySatisfy: [ :each | each includesSubstring: 'stopped' ])
]
