"
I test kits, builds and the characters that use them.
"
Class {
	#name : 'SkBuildTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkBuildTest >> build: someSpellNames with: someAssociations [

	^ SkBuild spells: someSpellNames attributes: someAssociations
]

{ #category : 'building' }
SkBuildTest >> problemsOf: aBuild [

	^ aBuild problemsFor: SkKit warrior
]

{ #category : 'tests' }
SkBuildTest >> testABuildChangesTheFighter [

	| build kara |
	build := self build: #( 'Crush' 'Charge' 'Second Wind' ) with: {
			         (#vitality -> 1).
			         (#agility -> 2).
			         (#reach -> 1) }.
	kara := SkKit warrior
		        fighterNamed: 'Kara'
		        team: #red
		        at: 1 @ 1
		        build: build.
	self assert: kara kind equals: 'Warrior'.
	self assert: kara maxHp equals: 23.
	self assert: kara hp equals: 23.
	self assert: kara initiative equals: 10.
	self assert: kara maxMp equals: 3.
	self
		assert: (kara spells collect: [ :each | each printString ] as: Array)
		equals: #( 'Crush (5 AP, range 1-1, 8 damage)' 'Charge (3 AP, range 2-4, leap)' 'Second Wind (3 AP, range 0-0, heals 5)' )
]

{ #category : 'tests' }
SkBuildTest >> testABuildFollowsTheRules [

	{
		((self build: #( 'Strike' 'Crush' ) with: #(  )) -> #( 'A build has 3 spells, not 2' )).
		((self build: #( 'Strike' 'Strike' 'Crush' ) with: #(  )) -> #( 'A build names a spell twice' )).
		((self build: #( 'Bolt' 'Bolt' 'Strike' ) with: #(  )) -> #( 'A build names a spell twice' 'Warrior has no spell named Bolt' )).
		((self build: #( 'Strike' 'Crush' 'Bolt' ) with: #(  )) -> #( 'Warrior has no spell named Bolt' )).
		((self build: #( 'Strike' 'Crush' 'Shove' ) with: { (#luck -> 1) }) -> #( 'There is no attribute named luck' )).
		((self build: #( 'Strike' 'Crush' 'Shove' ) with: { (#power -> 3) }) -> #( 'power has 3 points, more than 2' )).
		((self build: #( 'Strike' 'Crush' 'Shove' ) with: {
				  (#power -> 2).
				  (#vitality -> 2).
				  (#agility -> 1) }) -> #( 'A build spends 5 points, more than 4' )).
		((self build: #( 'Strike' 'Crush' 'Shove' ) with: {
				  (#power -> 1).
				  (#power -> 1).
				  (#power -> 1) }) -> #( 'power has 3 points, more than 2' )) } do: [ :each |
		self assert: (self problemsOf: each key) equals: each value ]
]

{ #category : 'tests' }
SkBuildTest >> testABuildMaySpendFewerPoints [

	self assertEmpty: (self problemsOf: (self build: #( 'Strike' 'Crush' 'Shove' ) with: #(  )))
]

{ #category : 'tests' }
SkBuildTest >> testABuildPrintsItsChoices [

	self assert: SkKit ranger standardBuild printString equals: 'Arrow, Snipe, Repel; vitality 2; power 1; reach 1'
]

{ #category : 'tests' }
SkBuildTest >> testABuildSpendsNoNegativePoints [

	self
		assert: (self problemsOf: (self build: #( 'Strike' 'Crush' 'Shove' ) with: {
						  (#power -> -1).
						  (#vitality -> 2) }))
		equals: #( 'A build spends no negative points' )
]

{ #category : 'tests' }
SkBuildTest >> testABuildTakesNamesAndWholePoints [

	self
		should: [ self build: 'Strike' with: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'spell names'
		description: 'a string'.
	self
		should: [ self build: #( #(  ) ) with: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'spell names'
		description: 'an array'.
	self
		should: [ self build: #( 'Strike' ) with: { (#power -> '2') } ]
		raise: Error
		whoseDescriptionIncludes: '#power -> 2'
		description: 'a string of points'.
	self
		should: [ self build: #( 'Strike' ) with: { (#power -> (3 / 2)) } ]
		raise: Error
		whoseDescriptionIncludes: '#power -> 2'
		description: 'a fraction of a point'
]

{ #category : 'tests' }
SkBuildTest >> testACharacterFightsWithItsBuild [

	| build kara |
	build := self build: #( 'Strike' 'Crush' 'Shove' ) with: { (#power -> 2) }.
	kara := (SkCharacter
		         named: 'Kara'
		         kit: SkKit warrior
		         build: build
		         ai: SkBruteAI) fighterNamed: 'Kara' team: #red at: 1 @ 1.
	self assert: kara maxHp equals: 20.
	self assert: (kara spells collect: [ :each | each damage ] as: Array) equals: #( 7 10 4 )
]

{ #category : 'tests' }
SkBuildTest >> testACharacterKeepsABuildOfItsOwn [
	"A build made around SkBuild's rules, or changed after the character is made, changes nothing in the character."

	| names build kara |
	names := #( 'Strike' 'Crush' 'Shove' ) copy.
	build := self build: names with: { (#power -> 2) }.
	kara := SkCharacter
		        named: 'Kara'
		        kit: SkKit warrior
		        build: build
		        ai: SkBruteAI.
	names at: 1 put: 'Bolt'.
	build spellNames at: 2 put: 'Bolt'.
	self assert: kara build spellNames equals: #( 'Strike' 'Crush' 'Shove' ).
	self
		should: [
				SkCharacter
					named: 'Kara'
					kit: SkKit warrior
					build: SkBuild new
					ai: SkBruteAI ]
		raise: Error
		whoseDescriptionIncludes: 'spell names'
		description: 'a build made without its rules'.
	self
		should: [
				SkCharacter
					named: 'Kara'
					kit: SkKit warrior
					build: (SkBuild new setSpellNames: #( 'Strike' 'Crush' 'Shove' ) attributes: { (#power -> (3 / 2)) })
					ai: SkBruteAI ]
		raise: Error
		whoseDescriptionIncludes: '#power -> 2'
		description: 'a fraction of a point'
]

{ #category : 'tests' }
SkBuildTest >> testACharacterSaysWhatIsWrongWithItsBuild [

	| kara |
	kara := SkCharacter
		        named: 'Kara'
		        kit: SkKit warrior
		        build: (self build: #( 'Strike' 'Bolt' ) with: #(  ))
		        ai: SkBruteAI.
	self
		assert: kara problems
		equals: #( 'Kara''s build is wrong: A build has 3 spells, not 2' 'Kara''s build is wrong: Warrior has no spell named Bolt' )
]

{ #category : 'tests' }
SkBuildTest >> testACharacterWithoutABuildTakesTheStandardOne [

	| kara |
	kara := SkCharacter named: 'Kara' kit: SkKit warrior ai: SkBruteAI.
	self assert: kara build printString equals: SkKit warrior standardBuild printString.
	self
		should: [
				SkCharacter
					named: 'Kara'
					kit: SkKit warrior
					build: #( 'Strike' )
					ai: SkBruteAI ]
		raise: Error
		whoseDescriptionIncludes: 'an SkBuild'
		description: 'not a build'
]

{ #category : 'tests' }
SkBuildTest >> testAKitSaysInShortWhatItIs [

	self assert: SkKit warrior summary equals: 'HP 20, initiative 6, MP 3; Strike, Crush, Shove, Charge, Second Wind'
]

{ #category : 'tests' }
SkBuildTest >> testEveryKitHasFiveSpellsAndAStandardBuildThatFollowsTheRules [

	self
		assert: (SkKit all collect: [ :each | each name ])
		equals: #( 'Warrior' 'Mage' 'Cleric' 'Ranger' 'Rogue' 'Guardian' 'Sapper' 'Druid' ).
	SkKit all do: [ :each |
			self assert: each spells size equals: 5.
			self assertEmpty: (each standardBuild problemsFor: each).
			self assert: each standardBuild pointsSpent equals: SkBuild points ]
]

{ #category : 'tests' }
SkBuildTest >> testPowerAndWisdomBoostOnlyWhatTheSpellDoes [

	| build sister |
	build := self build: #( 'Mend' 'Smite' 'Rescue' ) with: {
			         (#power -> 2).
			         (#wisdom -> 2) }.
	sister := SkKit cleric
		          fighterNamed: 'Ula'
		          team: #red
		          at: 1 @ 1
		          build: build.
	self
		assert: (sister spells collect: [ :each | each printString ] as: Array)
		equals: #( 'Mend (3 AP, range 0-3, heals 6)' 'Smite (3 AP, range 1-1, 5 damage)' 'Rescue (3 AP, range 2-4, pull 2)' )
]

{ #category : 'tests' }
SkBuildTest >> testTheNewClassesPrintTheirSpells [

	self
		assert: (SkKit rogue spells collect: [ :each | each printString ])
		equals: #( 'Stab (3 AP, range 1-1, 4 damage, backstab 4)' 'Venom (3 AP, range 1-3, 1 damage, poison 3 for 3 turns)'
			   'Shadowstep (2 AP, range 1-3, leap)' 'Cripple (3 AP, range 1-2, 2 damage, slow 2 for 2 turns)'
			   'Ambush (5 AP, range 1-1, 6 damage, backstab 6)' ).
	self
		assert: (SkKit guardian spells collect: [ :each | each printString ])
		equals: #( 'Bash (3 AP, range 1-1, 3 damage, push 1)' 'Ward (3 AP, range 0-3, shield 8 for 2 turns)'
			   'Bulwark (4 AP, range 0-0, area 1, shield 5 for 2 turns)' 'Haul (3 AP, range 2-3, pull 2)' 'Rampart (3 AP, range 1-2, lays rampart)' ).
	self
		assert: (SkKit sapper spells collect: [ :each | each printString ])
		equals:
			#( 'Bomb (4 AP, range 2-4, 3 damage, area 1)' 'Snare (3 AP, range 1-3, lays trap)' 'Firebomb (5 AP, range 2-4, 2 damage, area 1, lays fire)'
			   'Acid (3 AP, range 1-3, 2 damage, weak 2 for 2 turns)' 'Blast (3 AP, range 1-1, 4 damage, push 2)' ).
	self
		assert: (SkKit druid spells collect: [ :each | each printString ])
		equals: #( 'Thorns (3 AP, range 1-4, 3 damage, rooted for 1 turn)' 'Renew (3 AP, range 0-3, regen 3 for 3 turns)'
			   'Bramble (2 AP, range 1-3, lays bramble)' 'Swarm (5 AP, range 2-4, 2 damage, area 1, poison 1 for 2 turns)'
			   'Quicken (2 AP, range 0-3, haste 2 for 1 turn)' )
]

{ #category : 'tests' }
SkBuildTest >> testWisdomStrengthensAGuardiansWard [

	| fighter |
	fighter := (SkCharacter named: 'Gus' kit: SkKit guardian ai: SkAI) fighterNamed: 'Gus' team: #red at: 1 @ 1.
	self assert: fighter maxHp equals: 30.
	self assert: (fighter spells detect: [ :each | each name = 'Ward' ]) status equals: (SkStatus shield: 10 turns: 2)
]
