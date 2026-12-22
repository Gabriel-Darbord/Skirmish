"
I test the report of a match on a match of the house teams. Trio loses to Phalanx on Field, and one turn of the tactician's would have saved it. A change of the balance or of the sample AIs may take that turn away: lostMatch then needs another match, which SkMatchReport>>tryOtherTurnsDo: finds.
"
Class {
	#name : 'SkMatchReportTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkMatchReportTest >> lostMatch [

	^ (SkMatch red: SkTeam trio blue: SkTeam phalanx on: SkArenaMap field) play
]

{ #category : 'tests' }
SkMatchReportTest >> testADrawHasNoTurnThatLostIt [

	| battle report |
	battle := self battleOn: #( '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           maxHp: 3;
				           initiative: 5;
				           addSpell: self fireball;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 3;
				           yourself) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1).
	report := SkMatchReport on: (SkMatchResult match: self lostMatch match battle: battle record: #(  )).
	self deny: report hasLoser.
	self assertEmpty: report costliestTurns.
	self
		should: [ report losingSide ]
		raise: Error
		whoseDescriptionIncludes: 'draw'
		description: 'Neither side lost'
]

{ #category : 'tests' }
SkMatchReportTest >> testAnotherTurnGoesBackToJustBeforeItAndTheAIsPlayOn [
	"The record of the other fight is that of the match up to its turn, and replays as any."

	| result report tries |
	result := self lostMatch.
	report := SkMatchReport on: result.
	self deny: report hasTriedOtherTurns.
	tries := OrderedCollection new.
	report tryOtherTurnsDo: [ :try :total | tries add: try -> total ].
	self assert: tries first equals: 1 -> tries size.
	self assert: tries size equals: (report turns count: [ :each | each side = #red ]).
	self assertEmpty: report changedFighters.
	self assert: (report otherTurns anySatisfy: [ :each | each changesTheOutcome ]).
	report otherTurns do: [ :each |
			| before |
			before := each turn number - 1.
			self assert: each turn side equals: #red.
			self assert: ((each result replay battleAt: before) hasTheStateOf: (result replay battleAt: before)).
			self deny: ((each result replay battleAt: before + 1) hasTheStateOf: (result replay battleAt: before + 1)).
			self assert: (each result replay battleAt: each result record size) logString equals: each result battle logString ]
]

{ #category : 'tests' }
SkMatchReportTest >> testTheBalanceCountsWhatTheTeamsHold [
	"Even when they are alike; 6 for a beacon; and what one side gains, the other loses."

	| battle judge even |
	judge := SkTacticianAI new.
	battle := SkBattle
		          terrain: ((SkTerrain rows: #( '00000' ))
				           beacons: { (3 @ 1) } sight: nil;
				           yourself)
		          fighters: {
				          ((self fighter: 'Ann' team: #red at: 1 @ 1)
					           initiative: 5;
					           yourself).
				          (self fighter: 'Bob' team: #blue at: 5 @ 1) }.
	even := judge balanceOf: battle for: #red.
	self assert: even equals: 0.
	battle
		apply: (SkMove fighter: 'Ann' to: 3 @ 1);
		apply: (SkEndTurn fighter: 'Ann').
	self assert: (judge balanceOf: battle for: #red) equals: 6.
	self assert: (judge balanceOf: battle for: #blue) equals: -6
]

{ #category : 'tests' }
SkMatchReportTest >> testTheBestOtherTurnsComeFirst [
	"A win before a draw before a loss, then the one that ends least behind. None ends as far behind as the match."

	| report |
	report := SkMatchReport on: self lostMatch.
	report tryOtherTurnsDo: [ :try :total |  ].
	report otherTurns overlappingPairsDo: [ :one :next |
		self assert: (one score > next score or: [ one score = next score and: [ one balance >= next balance ] ]) ].
	report otherTurns do: [ :each | self assert: (each changesTheOutcome or: [ (report gainOf: each) >= 1 ]) ]
]

{ #category : 'tests' }
SkMatchReportTest >> testTheReportNamesTheFightersWhoseAIChangedSince [
	"Kara's player gave her another AI since the match."

	| result trio changed report |
	result := self lostMatch.
	trio := SkTeam named: 'Trio' characters: (SkTeam trio characters collect: [ :each |
				         each name = 'Kara'
					         ifTrue: [ SkCharacter named: 'Kara' kit: SkKit warrior ai: SkIdleAI ]
					         ifFalse: [ each ] ]).
	changed := (SkMatch red: trio blue: SkTeam phalanx on: SkArenaMap field) drafted.
	report := SkMatchReport on: (SkMatchResult match: changed battle: result battle record: result record).
	report tryOtherTurnsDo: [ :try :total |  ].
	self assert: report changedFighters equals: #( 'Kara' )
]

{ #category : 'tests' }
SkMatchReportTest >> testTheScoreOfAnotherTurnIsThatOfTheTeamThatPlayedIt [

	| result red blue |
	result := self lostMatch.
	red := (SkMatchReport on: result) turns detect: [ :each | each side = #red ].
	blue := (SkMatchReport on: result) turns detect: [ :each | each side = #blue ].
	self deny: (SkOtherTurn of: red result: result) changesTheOutcome.
	self assert: (SkOtherTurn of: blue result: result) score equals: 1
]

{ #category : 'tests' }
SkMatchReportTest >> testTheTurnsTellHowTheMatchWent [
	"Each starts where the one before left the battle; the last leaves it as the match ended."

	| result report judge |
	result := self lostMatch.
	report := SkMatchReport on: result.
	judge := SkTacticianAI new.
	self assert: (report turns collect: [ :each | each fighterName ] as: Array) equals: (result record collect: [ :each | each key ]).
	self assert: (report turns collect: [ :each | each number ] as: Array) equals: (1 to: result record size) asArray.
	report turns overlappingPairsDo: [ :one :next |
			self assert: next before equals: one after.
			self assert: next round >= one round ].
	self assert: report turns last after equals: (judge balanceOf: result battle for: #red)
]

{ #category : 'tests' }
SkMatchReportTest >> testTheTurnsThatCostTheLoserTheMostComeFirst [

	| report costs |
	report := SkMatchReport on: self lostMatch.
	self assert: report losingSide equals: #red.
	self assert: report losingTeam name equals: 'Trio'.
	costs := report costliestTurns collect: [ :each | each costFor: #red ].
	self assert: costs size equals: 3.
	self assert: costs equals: ((report turns collect: [ :each | each before - each after ] as: Array)
			 sort: [ :a :b | a >= b ];
			 first: 3)
]
