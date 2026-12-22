"
I check the drafts of the team builder: the rules they keep to, the source they write, and where they save it. A test that saves works in a class and a package of its own, and removes them.
"
Class {
	#name : 'SkTeamDraftTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'helpers' }
SkTeamDraftTest >> descriptionsOf: aTeam [

	^ aTeam characters collect: [ :each | each description ]
]

{ #category : 'helpers' }
SkTeamDraftTest >> newDraft [

	^ SkTeamDraft newIn: self teamsClassName package: self teamsPackageName
]

{ #category : 'helpers' }
SkTeamDraftTest >> teamOf: aSelector [
	"The team of a method of the test's class: a lookup by name could find a player's team."

	^ SkTeam fromMethod: self teamsClass class >> aSelector
]

{ #category : 'helpers' }
SkTeamDraftTest >> teamsClass [

	^ self class environment at: self teamsClassName
]

{ #category : 'helpers' }
SkTeamDraftTest >> teamsClassName [

	^ #SkTestTeams
]

{ #category : 'helpers' }
SkTeamDraftTest >> teamsPackageName [

	^ 'Skirmish-Test-Teams'
]

{ #category : 'running' }
SkTeamDraftTest >> tearDown [

	self class
		removeClassNamed: self teamsClassName;
		removePackageNamed: self teamsPackageName.
	super tearDown
]

{ #category : 'tests' }
SkTeamDraftTest >> testACharacterKeepsToTheRulesOfBuilds [

	| kara |
	kara := self warrior.
	kara toggle: 'Crush'.
	self deny: (kara picks: 'Crush').
	kara
		toggle: 'Strike';
		toggle: 'Crush'.
	self assert: kara spellNames equals: #( 'Shove' 'Charge' 'Crush' ).
	kara raise: #agility.
	self assert: (kara pointsIn: #agility) equals: 0.
	kara
		lower: #power;
		lower: #wisdom;
		raise: #agility;
		raise: #agility.
	self assert: (kara pointsIn: #agility) equals: 1.
	self assert: (kara pointsIn: #wisdom) equals: 0.
	self assert: kara pointsLeft equals: 0.
	kara lower: #vitality.
	kara raise: #vitality.
	kara raise: #vitality.
	self assert: (kara pointsIn: #vitality) equals: 2.
	self assertEmpty: kara character problems.
	self assert: kara fighter initiative equals: SkKit warrior initiative + 2
]

{ #category : 'tests' }
SkTeamDraftTest >> testADraftOfACharacterLeavesOutWhatItsKitLacks [

	| draft stranger |
	draft := SkCharacterDraft of: (SkCharacter
			          named: 'Kara'
			          kit: SkKit warrior
			          build: (SkBuild spells: #( 'Strike' 'Bolt' 'Strike' ) attributes: { (#power -> 1) })
			          ai: Object).
	self assert: draft spellNames equals: #( 'Strike' ).
	self assert: (draft pointsIn: #power) equals: 1.
	self assert: draft aiClass equals: SkCharacterDraft defaultAI.
	stranger := SkKit
		            named: 'Stranger'
		            maxHp: 10
		            initiative: 1
		            maxMp: 1
		            spells: #(  ).
	draft := SkCharacterDraft of: (SkCharacter named: 'Kara' kit: stranger ai: SkBruteAI).
	self assert: draft kitName equals: SkKit all first name.
	self assert: draft spellNames equals: SkKit all first standardBuild spellNames.
	draft := SkCharacterDraft of: (SkCharacter named: 42 kit: SkKit warrior ai: SkBruteAI).
	self assert: draft name equals: ''
]

{ #category : 'tests' }
SkTeamDraftTest >> testAMethodChangedElsewhereIsNotOverwritten [
	"A person edits the team's method in a browser while the builder is open: saving would lose that change."

	| draft |
	draft := self newDraft.
	draft name: 'Night watch'.
	draft save.
	self assertEmpty: draft saveProblems.
	self teamsClass class
		compile: ((self teamsClass class >> #nightWatch) sourceCode copyReplaceAll: 'Kara' with: 'Cora')
		classified: 'teams'.
	self
		assert: draft saveProblems
		equals: { 'SkTestTeams class>>nightWatch was changed elsewhere since: edit the team again from the menu' }.
	self should: [ draft save ] raise: Error.
	self assert: (self teamOf: #nightWatch) characters first name equals: 'Cora'.
	self assertEmpty: (SkTeamDraft editing: (self teamOf: #nightWatch)) saveProblems
]

{ #category : 'tests' }
SkTeamDraftTest >> testANameEmptyOrTakenIsNotSaved [

	| draft |
	draft := self newDraft.
	draft name: '  '.
	self assert: draft saveProblems equals: #( 'The team has no name' ).
	self should: [ draft save ] raise: Error.
	draft name: 'Trio'.
	self assert: draft saveProblems equals: #( 'Another team is named Trio' ).
	self should: [ draft save ] raise: Error.
	self deny: (self class environment includesKey: self teamsClassName)
]

{ #category : 'tests' }
SkTeamDraftTest >> testANewDraftIsATeamThatCanFightUnderAFreeName [

	| draft |
	draft := self newDraft.
	self assert: draft name equals: (SkTeamDraft freeNameAmong: SkTeam all).
	self assertEmpty: draft problems.
	self assert: (draft team characters collect: [ :each | each kitName ]) equals: #( 'Warrior' 'Mage' 'Cleric' ).
	self deny: draft isSaved.
	self
		assert: (SkTeamDraft freeNameAmong: {
					 (SkTeam named: 'My team' characters: #(  )).
					 (SkTeam named: 'My team 2' characters: #(  )) })
		equals: 'My team 3'
]

{ #category : 'tests' }
SkTeamDraftTest >> testANewKitComesWithItsStandardBuildAndTheLastLeadsToTheFirst [

	| kara |
	kara := self warrior.
	kara nextKit.
	self assert: kara kitName equals: 'Mage'.
	self assert: kara spellNames equals: SkKit mage standardBuild spellNames.
	SkKit all size - 1 timesRepeat: [ kara nextKit ].
	self assert: kara kitName equals: 'Warrior'
]

{ #category : 'tests' }
SkTeamDraftTest >> testARemovedAIOrCoachIsNotSaved [
	"Their names would be left undeclared in the method. The draft stays unsaved, and saves once others are chosen."

	| draft ai coach |
	draft := self newDraft.
	ai := (SkIdleAI << #SkTestRemovedAI)
		      package: self teamsPackageName;
		      install.
	coach := (SkCoach << #SkTestRemovedCoach)
		         package: self teamsPackageName;
		         install.
	[ draft characters first aiClass = ai ] whileFalse: [ draft characters first nextAI ].
	draft coach: coach.
	self assertEmpty: draft problems.
	self class
		removeClassNamed: #SkTestRemovedAI;
		removeClassNamed: #SkTestRemovedCoach.
	self assert: draft problems size equals: 2.
	self assert: draft problems first equals: 'The coach was removed: choose another'.
	self assert: (draft problems second beginsWith: 'Kara has no AI: ').
	self should: [ draft save ] raise: Error.
	self deny: draft isSaved.
	draft nextCoach.
	draft characters first nextAI.
	self assertEmpty: draft problems.
	draft save.
	self assert: draft isSaved
]

{ #category : 'tests' }
SkTeamDraftTest >> testASavedDraftSavesBackInItsMethodEvenRenamed [

	| draft |
	draft := self newDraft.
	draft name: 'Night watch'.
	draft save.
	draft name: 'Night owls'.
	draft characters first nextKit.
	draft save.
	self assert: self teamsClass class selectors asArray equals: #( #nightWatch ).
	self assert: (self teamOf: #nightWatch) name equals: 'Night owls'.
	self assert: (self teamOf: #nightWatch) characters first kitName equals: 'Mage'
]

{ #category : 'tests' }
SkTeamDraftTest >> testASelectorComesFromTheNameAndAvoidsWhatTheClassAnswers [

	| draft |
	self assert: (SkTeamDraft selectorFor: 'Night watch') equals: #nightWatch.
	self assert: (SkTeamDraft selectorFor: '3 blades') equals: #team3Blades.
	self assert: (SkTeamDraft selectorFor: 'nil') equals: #teamNil.
	self assert: (SkTeamDraft selectorFor: ' !') equals: #team.
	draft := self newDraft.
	draft name: 'Comment'.
	self assert: draft selector equals: #comment2.
	self assert: draft methodName equals: 'SkTestTeams class>>comment2'
]

{ #category : 'tests' }
SkTeamDraftTest >> testATeamWhoseClassWasRemovedIsNotSaved [

	| draft |
	draft := self newDraft.
	draft save.
	self class removeClassNamed: self teamsClassName.
	self assert: draft saveProblems equals: { ('The class of {1} was removed' format: { draft methodName }) }
]

{ #category : 'tests' }
SkTeamDraftTest >> testEditingATeamKeepsItsChoicesAndItsMethod [

	| draft kara edited |
	draft := self newDraft.
	draft name: 'Night watch'.
	kara := draft characters first.
	kara
		lower: #power;
		raise: #agility;
		toggle: 'Strike';
		toggle: 'Crush';
		nextAI.
	draft save.
	edited := SkTeamDraft editing: (self teamOf: #nightWatch).
	self assert: (self descriptionsOf: edited team) equals: (self descriptionsOf: draft team).
	self assert: edited methodName equals: draft methodName.
	self deny: edited rewritesCode.
	self assertEmpty: edited problems
]

{ #category : 'tests' }
SkTeamDraftTest >> testEditingATeamOfTwoGivesItAThirdCharacterAndSaysSaveRewritesIt [

	| edited |
	(SkTeamDraft newTeamsClassNamed: self teamsClassName in: self teamsPackageName) class compile: 'pair
	"Two of us."
	<skirmishTeam>
	^ SkTeam named: ''Pair'' characters: { SkCharacter named: ''Ann'' kit: SkKit rogue ai: SkBruteAI. SkCharacter named: ''Bob'' kit: SkKit ranger ai: SkBruteAI }'.
	self deny: (self teamOf: #pair) canFight.
	edited := SkTeamDraft editing: (self teamOf: #pair).
	self assert: (edited characters collect: [ :each | each name ]) equals: #( 'Ann' 'Bob' 'Mira' ).
	self assert: edited rewritesCode.
	self assertEmpty: edited problems.
	edited save.
	self deny: edited rewritesCode.
	self assert: (self teamOf: #pair) canFight
]

{ #category : 'tests' }
SkTeamDraftTest >> testOnlyATeamFoundByItsMethodCanBeEdited [

	self assert: (SkTeamDraft canEdit: (SkTeam fromMethod: SkTeam class >> #trio)).
	self deny: (SkTeamDraft canEdit: SkTeam trio)
]

{ #category : 'tests' }
SkTeamDraftTest >> testReservesAreAddedAndRemovedWithinTheRules [

	| draft fourth |
	draft := self newDraft.
	self deny: draft canRemoveCharacter.
	self should: [ draft remove: draft characters first ] raise: Error.
	fourth := draft addReserve.
	self assert: fourth name equals: 'Finn'.
	self assert: draft addReserve name equals: 'Nyx'.
	self deny: draft canAddReserve.
	self should: [ draft addReserve ] raise: Error.
	self assertEmpty: draft problems.
	self assert: draft team hasReserves.
	draft remove: draft characters first.
	self assert: (draft characters collect: [ :each | each name ]) equals: #( 'Sol' 'Mira' 'Finn' 'Nyx' ).
	self assert: draft addReserve name equals: 'Kara'
]

{ #category : 'tests' }
SkTeamDraftTest >> testSaveMakesTheClassAndAMethodThatAnswersTheTeam [

	| draft method |
	draft := self newDraft.
	draft name: 'Night watch'.
	method := draft save.
	self assert: method methodClass equals: self teamsClass class.
	self assert: method package name equals: self teamsPackageName.
	self assert: method selector equals: #nightWatch.
	self assert: draft isSaved.
	self assert: (self descriptionsOf: (self teamOf: #nightWatch)) equals: (self descriptionsOf: draft team).
	self assert: ((SkTeam all collect: [ :each | each method ]) includes: method).
	self assertEmpty: draft problems
]

{ #category : 'tests' }
SkTeamDraftTest >> testTeamsThatShareANameCanBeEditedThoughTheyCannotFight [
	"Renaming one of them is what mends both."

	| twins |
	twins := SkTeam fromMethods: {
			         (SkTeam class >> #trio).
			         (SkArenaTest class >> #trioAgain) }.
	twins do: [ :each |
			self deny: each canFight.
			self assert: (SkTeamDraft canEdit: each) ].
	self deny: (SkTeamDraft canEdit: (SkTeam fromMethod: SkArenaTest class >> #failingTeam))
]

{ #category : 'tests' }
SkTeamDraftTest >> testTheReservesAndTheCoachAreSavedWithTheTeam [

	| draft edited |
	draft := self newDraft.
	draft name: 'Night watch'.
	draft addReserve.
	draft coach: SkTrialCoach.
	draft save.
	self assert: (self teamOf: #nightWatch) coach equals: SkTrialCoach.
	self assert: (self teamOf: #nightWatch) characters size equals: 4.
	edited := SkTeamDraft editing: (self teamOf: #nightWatch).
	self assert: edited coach equals: SkTrialCoach.
	self assert: (self descriptionsOf: edited team) equals: (self descriptionsOf: draft team).
	self deny: edited rewritesCode.
	SkCoach all size timesRepeat: [ edited nextCoach ].
	self assert: edited coach equals: SkTrialCoach
]

{ #category : 'tests' }
SkTeamDraftTest >> testTheSourceNamesEachKitByItsSelector [

	SkKit all do: [ :each | self assert: (SkKit perform: each name asLowercase asSymbol) name equals: each name ]
]

{ #category : 'tests' }
SkTeamDraftTest >> testTheTeamsNameMustBeGivenAndNotTaken [

	| draft |
	draft := self newDraft.
	draft name: 'Trio'.
	self assert: (draft problems includes: 'Another team is named Trio').
	draft name: ''.
	self assert: (draft problems includes: 'The team has no name').
	draft characters second name: 'Kara'.
	self assert: (draft problems includes: 'Two characters are named Kara')
]

{ #category : 'helpers' }
SkTeamDraftTest >> warrior [

	^ SkCharacterDraft named: 'Kara' kit: SkKit warrior ai: SkTacticianAI
]
