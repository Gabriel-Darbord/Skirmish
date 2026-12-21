"
I test the house AIs with a personality: each plays Ann's turn where a tactician would play otherwise.
"
Class {
	#name : 'SkPersonalityTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkPersonalityTest >> ann [
	"Ann of red, who plays first."

	^ (SkFighter named: 'Ann' team: #red)
		  initiative: 5;
		  yourself
]

{ #category : 'building' }
SkPersonalityTest >> boltBattle [
	"Ann can bolt Bob after two steps, and keeps one MP. Bob can walk 3 cells and strike."

	^ self boltBattleAgainst: (self fighter: 'Bob' team: #blue at: 7 @ 1)
]

{ #category : 'building' }
SkPersonalityTest >> boltBattleAgainst: aBob [
	"Ann can bolt aBob after two steps, and keeps one MP."

	^ self battleOn: #( '0000000' '0000000' ) with: {
			  (self ann
				   position: 1 @ 1;
				   addSpell: (SkSpell
						    named: 'Bolt'
						    cost: 3
						    range: 2
						    to: 4
						    damage: 3);
				   yourself).
			  (self fighter: 'Cy' team: #red at: 1 @ 2).
			  (aBob
				   position: 7 @ 1;
				   yourself) }
]

{ #category : 'building' }
SkPersonalityTest >> play: aBattle by: anAIClass [
	"Play Ann's turn with anAIClass, and answer where she ends it."

	aBattle control: 'Ann' with: (TacAIController ai: anAIClass).
	aBattle playTurn.
	^ (aBattle fighterNamed: 'Ann') position
]

{ #category : 'tests' }
SkPersonalityTest >> testTheKiterDoesNotFleeAnEnemyThatCannotHurtIt [
	"Bob has no spell: the kiter stands where the tactician does."

	self assert: (self play: (self boltBattleAgainst: (SkFighter named: 'Bob' team: #blue)) by: SkKiterAI) equals: 3 @ 1
]

{ #category : 'tests' }
SkPersonalityTest >> testTheKiterStepsBackOutOfTheEnemysReach [
	"Bob walks 3 cells and strikes next to him: from (3@1), the tactician's place, he could hit Ann."

	self assert: (self play: self boltBattle by: SkKiterAI) equals: 2 @ 1
]

{ #category : 'tests' }
SkPersonalityTest >> testTheRusherStepsInWhereTheTacticianKeepsItsReach [

	self assert: (self play: self boltBattle by: SkTacticianAI) equals: 3 @ 1.
	self assert: (self play: self boltBattle by: SkRusherAI) equals: 4 @ 1
]

{ #category : 'tests' }
SkPersonalityTest >> testTheTrapperLaysTrapsOnTheEnemysWayWhereTheTacticianOnlyWalks [

	| battle trapsBy |
	battle := [
		          self battleOn: #( '000000000' ) with: {
				          (self ann
					           position: 1 @ 1;
					           addSpell: (SkKit sapper spells detect: [ :each | each name = 'Snare' ]);
					           yourself).
				          (self fighter: 'Bob' team: #blue at: 9 @ 1) } ].
	trapsBy := [ :anAIClass |
		           | fight |
		           fight := battle value.
		           self play: fight by: anAIClass.
		           fight marks collect: [ :each | each cell ] ].
	self assertEmpty: (trapsBy value: SkTacticianAI).
	self assert: (trapsBy value: SkTrapperAI) equals: {
			(6 @ 1).
			(7 @ 1) }
]

{ #category : 'tests' }
SkPersonalityTest >> testTheTrapperPlaysOnWhenAWalkItTriesWouldKillIt [
	"Ann, the last of her team, dies if she walks into the lava. In the battles she tries where she did, she has no cast to look for. And she does not stand in it to come nearer to Bob."

	| ann battle lines |
	ann := self ann
		       position: 1 @ 1;
		       addSpell: (SkKit sapper spells detect: [ :each | each name = 'Snare' ]);
		       yourself.
	ann loseHp: ann hp - 1.
	battle := SkBattle terrain: (SkTerrain rows: #( '0000000' ) grounds: #( '.l.....' )) fighters: {
			          ann.
			          (self fighter: 'Bob' team: #blue at: 7 @ 1) }.
	battle control: 'Ann' with: (TacAIController ai: SkTrapperAI).
	lines := self linesOf: battle playTurn.
	self assert: (lines noneSatisfy: [ :each | each includesSubstring: 'stopped' ]) description: lines printString.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1
]

{ #category : 'tests' }
SkPersonalityTest >> testTheTurtleGoesToTheEnemiesOnceTheyHaveNotComeForThreeRounds [

	| battle ann |
	battle := self turtleBattle.
	battle control: 'Ann' with: (TacAIController ai: SkTurtleAI).
	#( 'Cy' 'Bob' ) do: [ :each | battle control: each with: (TacAIController ai: SkIdleAI) ].
	ann := battle fighterNamed: 'Ann'.
	[ battle round > SkTurtleAI roundsToWait ] whileFalse: [ battle playTurn ].
	self assert: ann position equals: 1 @ 1.
	battle playTurn.
	self assert: ann position equals: 4 @ 1
]

{ #category : 'tests' }
SkPersonalityTest >> testTheTurtleStaysByItsAllyWhereTheTacticianWalksToTheEnemy [

	self assert: (self play: self turtleBattle by: SkTacticianAI) equals: 4 @ 1.
	self assert: (self play: self turtleBattle by: SkTurtleAI) equals: 1 @ 1
]

{ #category : 'building' }
SkPersonalityTest >> turtleBattle [
	"Ann can strike, by Cy, and Bob is far."

	^ self battleOn: #( '000000000' '000000000' ) with: {
			  (self ann
				   position: 1 @ 1;
				   addSpell: self strike;
				   yourself).
			  (self fighter: 'Cy' team: #red at: 1 @ 2).
			  (self fighter: 'Bob' team: #blue at: 9 @ 1) }
]
