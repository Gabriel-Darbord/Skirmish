Class {
	#name : 'SkChallengeTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'solutions' }
SkChallengeTest >> medic [
	"Heal the most hurt of the team in reach, while there is one; walk toward the nearest ally; heal again."

	| heal |
	heal := [ :turn |
		        | hurt |
		        [ (hurt := turn inReachOf: 'Mend' among: ((turn allies copyWith: turn me) select: [ :each | each isHurt ])) isNotEmpty ]
			        whileTrue: [ turn cast: 'Mend' on: (hurt detectMin: [ :each | each hp / each maxHp ]) ] ].
	^ self playedBy: [ :turn :ai |
			  heal value: turn.
			  turn moveToward: (turn nearest: turn allies).
			  heal value: turn ]
]

{ #category : 'solutions' }
SkChallengeTest >> solutionOf: aChallenge [
	"A controller for each fighter of aChallenge's team, whose AIs meet every goal."

	aChallenge name = 'First orders' ifTrue: [
			^ Dictionary new
				  at: 'Ann' put: (TacAIController ai: SkBruteAI);
				  yourself ].
	aChallenge name = 'First strike' ifTrue: [
			^ Dictionary new
				  at: 'Ann' put: self waiter;
				  yourself ].
	aChallenge name = 'Healer''s duty' ifTrue: [
			^ Dictionary new
				  at: 'Ann' put: self waiter;
				  at: 'Eve' put: self medic;
				  yourself ].
	^ self fail: 'No known solution for ' , aChallenge name
]

{ #category : 'solutions' }
SkChallengeTest >> strikeAllIn: aTurn [
	"Strike the weakest enemy in reach while there is one."

	[ (aTurn inReachOf: 'Strike' among: aTurn enemies) isNotEmpty ] whileTrue: [
		aTurn cast: 'Strike' on: (aTurn weakest: (aTurn inReachOf: 'Strike' among: aTurn enemies)) ]
]

{ #category : 'tests' }
SkChallengeTest >> testARunNeedsAnAIForEveryFighter [

	| challenge |
	challenge := SkChallenge named: 'First orders'.
	self
		should: [
				challenge run: (Dictionary new
						 at: 'Ann' put: TacHumanController new;
						 yourself) ]
		raise: Error
		whoseDescriptionIncludes: 'has no AI'
		description: 'A run never waits for a person'
]

{ #category : 'tests' }
SkChallengeTest >> testChallengesComeEasiestFirst [

	self
		assert: (SkChallenge all collect: [ :each | each name ] as: Array)
		equals: #( 'First orders' 'First strike' 'Healer''s duty' )
]

{ #category : 'tests' }
SkChallengeTest >> testEachFighterOfTheTeamPlaysTheAIItIsGiven [

	| battle |
	battle := (SkChallenge named: 'Healer''s duty') newBattleWithAIs: (Dictionary new
			           at: 'Eve' put: SkHealerAI;
			           yourself).
	self
		assert: (battle fighters collect: [ :each | (battle controllerOf: each) label ] as: Array)
		equals: #( #SkBruteAI #SkHealerAI #SkBruteAI )
]

{ #category : 'tests' }
SkChallengeTest >> testEveryChallengeIsSolvableButNotFromTheStart [
	"The starting AIs miss a goal; a known solution meets them all."

	SkChallenge all do: [ :each |
			self deny: (each run: Dictionary new) isComplete description: each name , ' is solved from the start'.
			self assert: (each run: (self solutionOf: each)) isComplete description: each name , ' is not solved by its solution' ]
]

{ #category : 'tests' }
SkChallengeTest >> testTheOtherTeamKeepsItsOwnAIs [
	"An AI given for Cid, of the other team, is left out: Cid still walks up as the challenge says."

	| challenge battle |
	challenge := SkChallenge named: 'First strike'.
	battle := challenge newBattleWithAIs: (Dictionary new
			           at: 'Ann' put: SkIdleAI;
			           at: 'Cid' put: SkIdleAI;
			           yourself).
	self
		assert: ((self linesOf: battle play) first: 6)
		equals: #( 'Ann ends the turn' 'Round 1: Cid starts the turn with 6 AP and 3 MP'
			   'Cid steps from (7@3) to (6@3), facing west' 'Cid steps from (6@3) to (5@3), facing west'
			   'Cid steps from (5@3) to (4@3), facing west' 'Cid ends the turn' )
]

{ #category : 'tests' }
SkChallengeTest >> testTheStartingAIsAreTheTeamsOnly [

	| challenge |
	challenge := SkChallenge named: 'Healer''s duty'.
	self assert: challenge startingAIs equals: (Dictionary new
			 at: 'Ann' put: SkBruteAI;
			 at: 'Eve' put: SkIdleAI;
			 yourself).
	self assert: (challenge fighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' 'Eve' ).
	challenge startingAIs at: 'Ann' put: SkMageAI.
	self assert: (challenge startingAIs at: 'Ann') equals: SkBruteAI
]

{ #category : 'tests' }
SkChallengeTest >> testTheVerdictListsEveryGoal [

	| challenge verdict |
	challenge := SkChallenge named: 'First orders'.
	verdict := challenge run: Dictionary new.
	self assert: verdict printString equals: '0 of 2 goals'.
	self assert: verdict lines asArray equals: #( 'Missed: win' 'Missed: win by round 2' ).
	verdict := challenge run: (self solutionOf: challenge).
	self assert: verdict printString equals: '2 of 2 goals'.
	self assert: verdict lines asArray equals: #( 'Met: win' 'Met: win by round 2' )
]

{ #category : 'solutions' }
SkChallengeTest >> waiter [
	"Strike what is in reach. Step in only when an enemy is within 4 cells, so that it walks into reach first."

	^ self playedBy: [ :turn :ai |
			  | foe |
			  self strikeAllIn: turn.
			  foe := turn nearest: turn enemies.
			  (turn distanceTo: foe) <= 4 ifTrue: [
					  turn moveToward: foe.
					  self strikeAllIn: turn ] ]
]
