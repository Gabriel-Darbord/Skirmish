"
I check the team builder as a person uses it: clicks and typing change the draft, and the cards and the status show it. A test that saves works in a class and a package of its own, and removes them.
"
Class {
	#name : 'SkTeamBuilderTest',
	#superclass : 'SkViewTestCase',
	#instVars : [
		'builder'
	],
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkTeamBuilderTest >> card: anIndex [

	^ builder cards at: anIndex
]

{ #category : 'helpers' }
SkTeamBuilderTest >> enabled: aLabel in: anElement [

	^ ((self buttonsIn: anElement) detect: [ :each | each label = aLabel ]) isEnabled
]

{ #category : 'helpers' }
SkTeamBuilderTest >> fields [

	^ builder allChildrenBreadthFirstSelect: [ :each | each isKindOf: TacTextField ]
]

{ #category : 'helpers' }
SkTeamBuilderTest >> retype: aString in: aField [

	[ aField text isEmpty ] whileFalse: [ aField erase ].
	aField type: aString
]

{ #category : 'helpers' }
SkTeamBuilderTest >> rowOf: aLabel in: anElement [
	"The row whose first child shows aLabel."

	^ (anElement allChildrenBreadthFirstSelect: [ :each |
		   each children isNotEmpty and: [ (self labelsIn: each children first) includes: aLabel ] ]) first
]

{ #category : 'helpers' }
SkTeamBuilderTest >> selectedIn: anElement [

	^ ((self buttonsIn: anElement) select: [ :each | each isSelected ]) collect: [ :each | each label ] as: Array
]

{ #category : 'running' }
SkTeamBuilderTest >> setUp [

	super setUp.
	builder := SkTeamBuilder on: (SkTeamDraft newIn: self classOfTeams package: self packageOfTeams)
]

{ #category : 'running' }
SkTeamBuilderTest >> tearDown [

	self removeClassOfTeams.
	super tearDown
]

{ #category : 'tests' }
SkTeamBuilderTest >> testAClickOnTheClassShowsTheNextKitWithItsStandardBuild [

	self press: 'Warrior' in: (self card: 1).
	self assert: ((self labelsOfButtonsIn: (self card: 1)) includes: 'Mage').
	self assert: (self selectedIn: (self card: 1)) equals: #( 'Bolt' 'Fireball' 'Blink' ).
	self assert: builder draft characters first kitName equals: 'Mage'
]

{ #category : 'tests' }
SkTeamBuilderTest >> testAClickOnTheCoachShowsTheNextAndSaveKeepsIt [

	| next |
	next := SkCoach all second.
	self press: 'SkCoach' in: builder.
	self assert: ((self labelsOfButtonsIn: builder) includes: next name).
	self press: 'Save' in: builder.
	self assert: (SkTeam all detect: [ :each | each name = builder draft name ]) coach equals: next
]

{ #category : 'tests' }
SkTeamBuilderTest >> testANewTeamShowsWhereSaveWritesItAndThatItCanFight [

	self assertCollection: (self labelsIn: builder) includesAll: {
			('Save writes {1}.' format: { builder draft methodName }).
			'The team can fight.' }.
	self assert: (self fields collect: [ :each | each text ] as: Array) equals: {
			builder draft name.
			'Kara'.
			'Sol'.
			'Mira' }
]

{ #category : 'tests' }
SkTeamBuilderTest >> testAReserveIsAddedAndRemovedWhileTheTeamHasRoom [

	self deny: ((self labelsOfButtonsIn: builder) includes: 'Remove').
	self press: 'Add a reserve' in: builder.
	self assert: builder cards size equals: 4.
	self assert: ((self labelsOfButtonsIn: builder) count: [ :each | each = 'Remove' ]) equals: 4.
	self press: 'Add a reserve' in: builder.
	self deny: ((self labelsOfButtonsIn: builder) includes: 'Add a reserve').
	self assert: ((self labelsIn: builder) includes: 'The team can fight.').
	self press: 'Remove' in: (self card: 1).
	self assert: (builder draft characters collect: [ :each | each name ]) equals: #( 'Sol' 'Mira' 'Finn' 'Nyx' ).
	self assert: builder cards size equals: 4.
	self assert: ((self labelsOfButtonsIn: builder) includes: 'Add a reserve')
]

{ #category : 'tests' }
SkTeamBuilderTest >> testASpellIsDroppedThenAnotherPickedButNoMoreThanThree [

	| card |
	card := self card: 1.
	self deny: (self enabled: 'Crush' in: card).
	self press: 'Strike' in: card.
	self assert: ((self labelsIn: card) includes: 'Spells: 2 of 3 picked').
	self assert: (self enabled: 'Crush' in: card).
	self press: 'Crush' in: card.
	self assert: (self selectedIn: card) equals: #( 'Crush' 'Shove' 'Charge' ).
	self deny: (self enabled: 'Strike' in: card).
	self assert: builder draft characters first spellNames equals: #( 'Shove' 'Charge' 'Crush' )
]

{ #category : 'tests' }
SkTeamBuilderTest >> testEditingCodeTheBuilderDidNotWriteSaysSaveRewritesIt [

	| teams |
	teams := SkTeamDraft newTeamsClassNamed: self classOfTeams in: self packageOfTeams.
	teams class compile: 'blades
	"Made by hand."
	<skirmishTeam>
	^ SkTeam named: ''Blades'' characters: { SkCharacter named: ''Ann'' kit: SkKit rogue ai: SkBruteAI. SkCharacter named: ''Bob'' kit: SkKit rogue ai: SkBruteAI. SkCharacter named: ''Cid'' kit: SkKit rogue ai: SkBruteAI }'.
	builder := SkTeamBuilder on: (SkTeamDraft editing: (SkTeam fromMethod: teams class >> #blades)).
	self assert: ((self labelsIn: builder) includes:
			 'Save rewrites this method its own way: its comments, and what the builder cannot show, will be lost.').
	self press: 'Save' in: builder.
	self deny: ((self labelsIn: builder) anySatisfy: [ :each | each beginsWith: 'Save rewrites' ])
]

{ #category : 'tests' }
SkTeamBuilderTest >> testPointsChangeTheFighterAsTheCardShowsIt [

	| card |
	card := self card: 1.
	self press: '-' in: (self rowOf: 'Vitality' in: card).
	self assertCollection: (self labelsIn: card) includesAll: #( 'HP 23, initiative 6, MP 3' 'Points: 1 of 4 left' ).
	self press: '+' in: (self rowOf: 'Agility' in: card).
	self assert: ((self labelsIn: card) includes: 'HP 23, initiative 8, MP 3').
	self deny: (self enabled: '+' in: (self rowOf: 'Vitality' in: card))
]

{ #category : 'tests' }
SkTeamBuilderTest >> testSaveWithoutANameSaysWhyAndWritesNothing [

	self retype: '' in: self fields first.
	self press: 'Save' in: builder.
	self assert: ((self labelsIn: builder) includes: 'Not saved: The team has no name.').
	self deny: builder draft isSaved
]

{ #category : 'tests' }
SkTeamBuilderTest >> testSaveWritesTheTeamAndSaysWhereUntilTheNextChange [

	self press: 'Save' in: builder.
	self assert: ((self labelsIn: builder) includes: ('Saved in {1}.' format: { builder draft methodName })).
	self assert: (SkTeam all anySatisfy: [ :each | each name = builder draft name ]).
	self press: 'Mage' in: (self card: 2).
	self assert: ((self labelsIn: builder) includes: ('Save writes {1}.' format: { builder draft methodName }))
]

{ #category : 'tests' }
SkTeamBuilderTest >> testTypingANameShowsTheProblemsAndKeepsTheField [

	| teamField solField |
	teamField := self fields first.
	solField := self fields third.
	self retype: '' in: teamField.
	self assert: ((self labelsIn: builder) includes: 'The team has no name').
	self retype: 'Kara' in: solField.
	self assert: ((self labelsIn: builder) includes: 'Two characters are named Kara').
	self assert: builder draft characters second name equals: 'Kara'.
	self assert: (self fields includes: solField)
]
