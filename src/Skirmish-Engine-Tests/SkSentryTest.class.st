"
I test the guards of the missions: SkSentryAI and SkWardenAI.
"
Class {
	#name : 'SkSentryTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'running' }
SkSentryTest >> battleWithBobPlaying: anAIClass [
	"Ann of red comes toward Cat of blue, who does nothing. Bob of blue is far behind."

	| battle |
	battle := SkBattle terrain: (SkTerrain rows: #( '00000000000000000000' )) fighters: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 9;
				           yourself).
			          (self fighter: 'Cat' team: #blue at: 9 @ 1).
			          (self fighter: 'Bob' team: #blue at: 20 @ 1) }.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn round > 2 ifTrue: [ turn moveTo: turn me position + (3 @ 0) ] ]).
	battle control: 'Cat' with: (TacAIController ai: SkIdleAI).
	battle control: 'Bob' with: (TacAIController ai: anAIClass).
	^ battle
]

{ #category : 'running' }
SkSentryTest >> cellsOf: aName in: aBattle after: aNumber [
	"Where aName stands at the end of each of aNumber rounds."

	^ (1 to: aNumber) collect: [ :each |
			  | round |
			  round := aBattle round.
			  [ aBattle round > round or: [ aBattle isOver ] ] whileFalse: [ aBattle playTurn ].
			  (aBattle fighterNamed: aName) position ]
]

{ #category : 'tests' }
SkSentryTest >> testASentryPacesUntilAnEnemyComesNearOneOfItsTeam [

	self assert: (self cellsOf: 'Bob' in: (self battleWithBobPlaying: SkSentryAI) after: 4) equals: {
			(19 @ 1).
			(20 @ 1).
			(17 @ 1).
			(14 @ 1) }
]

{ #category : 'tests' }
SkSentryTest >> testAWardenKeepsItsPostWhileTheOthersFight [

	self assert: (self cellsOf: 'Bob' in: (self battleWithBobPlaying: SkWardenAI) after: 4) equals: {
			(19 @ 1).
			(20 @ 1).
			(19 @ 1).
			(20 @ 1) }
]

{ #category : 'tests' }
SkSentryTest >> testAWardenWakesWhenAnEnemyComesNear [

	| battle |
	battle := self duelOn: #( '0000000' ).
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	battle control: 'Bob' with: (TacAIController ai: SkWardenAI).
	self assert: (self cellsOf: 'Bob' in: battle after: 1) equals: { (2 @ 1) }.
	self assert: (battle fighterNamed: 'Ann') isHurt
]
