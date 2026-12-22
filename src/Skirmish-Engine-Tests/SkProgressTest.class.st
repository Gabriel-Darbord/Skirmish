Class {
	#name : 'SkProgressTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkProgressTest >> testItKeepsTheBestVerdictOfEachWay [

	| progress mission |
	progress := SkProgress new.
	mission := SkMission named: 'The ford'.
	self assert: (progress summaryOf: mission by: #hand) equals: 'Not tried'.
	self deny: (progress isWon: mission by: #hand).
	progress note: (self verdictMeeting: 1 of: mission) of: mission by: #hand.
	progress note: (self verdictMeeting: 0 of: mission) of: mission by: #hand.
	self assert: (progress summaryOf: mission by: #hand) equals: 'Best: 1 of 2 goals'.
	self assert: (progress isWon: mission by: #hand).
	self assert: (progress summaryOf: mission by: #ais) equals: 'Not tried'.
	progress note: (self verdictMeeting: 2 of: mission) of: mission by: #ais.
	self assert: (progress summaryOf: mission by: #ais) equals: 'Solved'
]

{ #category : 'helpers' }
SkProgressTest >> verdictMeeting: aNumber of: aScenario [

	^ SkVerdict goals: aScenario goals met: (aScenario goals first: aNumber)
]
