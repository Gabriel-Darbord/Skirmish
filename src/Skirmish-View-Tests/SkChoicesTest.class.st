"
I check what the game's dropdowns hold, and what they say of each choice.
"
Class {
	#name : 'SkChoicesTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'tests' }
SkChoicesTest >> testAnAIIsDescribedByTheFirstSentenceOfItsComment [

	| list |
	list := SkChoices ai: SkIdleAI whenChosenDo: [ :each |  ].
	self assert: list label equals: 'SkIdleAI'.
	self assert: list choices equals: SkAI all.
	self assert: (list noteOf: SkIdleAI) equals: 'I end my fighter''s turn at once.'
]

{ #category : 'tests' }
SkChoicesTest >> testAnAIWithoutACommentHasNoNote [

	| ai |
	ai := (SkIdleAI << #SkTestSilentAI)
		      package: self packageOfTeams;
		      install.
	[ self assert: ((SkChoices ai: ai whenChosenDo: [ :each |  ]) noteOf: ai) equals: '' ] ensure: [
			SkEngineTestCase
				removeClassNamed: #SkTestSilentAI;
				removePackageNamed: self packageOfTeams ]
]

{ #category : 'tests' }
SkChoicesTest >> testTeamsMapsAndClassesAreDescribedInShort [

	| maps |
	maps := {
		        SkArenaMap fen.
		        SkArenaMap ford }.
	self assert: ((SkChoices map: maps first among: maps whenChosenDo: [ :each |  ]) noteOf: maps first) equals: maps first summary.
	self assert: ((SkChoices kit: SkKit mage whenChosenDo: [ :each |  ]) noteOf: SkKit mage) equals: SkKit mage summary.
	self
		assert: ((SkChoices team: SkTeam trio among: { SkTeam trio } whenChosenDo: [ :each |  ]) noteOf: SkTeam trio)
		equals: SkTeam trio summary
]
