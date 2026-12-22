Class {
	#name : 'SkMissionTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'helpers' }
SkMissionTest >> knownAIsFor: aMission [
	"AIs that meet every goal of aMission, found by trying many at random. After a change to an AI or to a rule, look for others the same way."

	^ Dictionary newFrom: ((Dictionary newFrom: {
				    ('The ford' -> {
					     ('Odo' -> SkTurtleAI).
					     ('Wyn' -> SkTacticianAI) }).
				    ('The mill hill' -> {
					     ('Odo' -> SkKiterAI).
					     ('Wyn' -> SkRusherAI).
					     ('Nessa' -> SkHealerAI) }).
				    ('The reed road' -> {
					     ('Odo' -> SkTrapperAI).
					     ('Wyn' -> SkTacticianAI).
					     ('Nessa' -> SkTacticianAI).
					     ('Isla' -> SkBruteAI) }).
				    ('The toll tower' -> {
					     ('Odo' -> SkTurtleAI).
					     ('Wyn' -> SkTurtleAI).
					     ('Nessa' -> SkTacticianAI).
					     ('Isla' -> SkMageAI) }).
				    ('Three fires' -> {
					     ('Odo' -> SkBruteAI).
					     ('Wyn' -> SkBruteAI).
					     ('Nessa' -> SkRusherAI).
					     ('Isla' -> SkTrapperAI) }).
				    ('The cinder gate' -> {
					     ('Odo' -> SkTacticianAI).
					     ('Wyn' -> SkTrapperAI).
					     ('Nessa' -> SkTacticianAI).
					     ('Isla' -> SkBruteAI).
					     ('Pia' -> SkMageAI) }) }) at: aMission name)
]

{ #category : 'tests' }
SkMissionTest >> testAPersonPlaysTheCompanyAndAIsTheOthers [

	| battle |
	battle := (SkMission named: 'The ford') newBattleForAPerson.
	battle fighters do: [ :each | self assert: (battle controllerOf: each) isAutomatic equals: each team = #blue ]
]

{ #category : 'tests' }
SkMissionTest >> testDoingNothingLosesEveryMission [

	SkMission all do: [ :each |
			| verdict |
			verdict := self verdictOf: each with: (each startingAIs collect: [ :ai | SkIdleAI ]).
			self assert: verdict metCount = 0 description: each name ]
]

{ #category : 'tests' }
SkMissionTest >> testEveryGoalOfEveryMissionCanBeMet [

	SkMission all do: [ :each |
			| verdict |
			verdict := self verdictOf: each with: (self knownAIsFor: each).
			self assert: verdict isComplete description: each name , ': ' , (', ' join: verdict lines) ]
]

{ #category : 'tests' }
SkMissionTest >> testTheCompanyIsAlwaysTheSmallerSide [

	SkMission all do: [ :each |
			| fighters |
			fighters := each newBattle fighters.
			self
				assert: (fighters count: [ :one | one team = #red ]) < (fighters count: [ :one | one team = #blue ])
				description: each name ]
]

{ #category : 'tests' }
SkMissionTest >> testTheMissionsComeInTheOrderOfTheStory [

	self
		assert: (SkMission all collect: [ :each | each name ] as: Array)
		equals: #( 'The ford' 'The mill hill' 'The reed road' 'The toll tower' 'Three fires' 'The cinder gate' ).
	SkMission all do: [ :each |
			self denyEmpty: each briefing.
			self denyEmpty: each closing ]
]

{ #category : 'tests' }
SkMissionTest >> testTheOrdersAreThoseOfTheCompany [

	self assert: (SkMission named: 'The reed road') orders asArray equals: #( 'bring Nessa to the gate' 'keep Nessa alive' ).
	self assert: (SkMission named: 'The cinder gate') orders asArray equals: #( 'defeat Vesk' 'win before round 12 ends' )
]

{ #category : 'tests' }
SkMissionTest >> testTheStartingAIsMissAGoalOfEveryMission [

	SkMission all do: [ :each | self deny: (each run: Dictionary new) isComplete description: each name ]
]

{ #category : 'helpers' }
SkMissionTest >> verdictOf: aMission with: aDictionary [

	^ aMission run: (aDictionary collect: [ :each | TacAIController ai: each ])
]
