"
Kits, characters, teams, maps, matches and tournaments of the arena.
"
Class {
	#name : 'SkArenaTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'teams for tests' }
SkArenaTest class >> failingTeam [
	"No pragma: only a test reads me."

	^ 1 / 0
]

{ #category : 'teams for tests' }
SkArenaTest class >> fieldAgain [
	"No pragma: only a test reads me."

	^ SkArenaMap field
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapNamed: aName withBeacons: someCells sight: aSight [
	"A meadow with water in its middle cell."

	^ SkArenaMap
		  named: aName
		  biome: #meadow
		  rows: #( '000000000' '000000000' '000000000' '0000~0000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' '.........' '.........' '.........' '.........' '.........' '.........' )
		  beacons: someCells
		  sight: aSight
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithABeaconOffTheMap [
	"No pragma: only a test reads me."

	^ self mapNamed: 'Edge' withBeacons: { (10 @ 4) } sight: nil
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithABeaconOnAStart [
	"No pragma: only a test reads me."

	^ self mapNamed: 'Camp' withBeacons: { (1 @ 2) } sight: nil
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithABeaconOnWater [
	"No pragma: only a test reads me."

	^ self mapNamed: 'Lake' withBeacons: { (5 @ 4) } sight: nil
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAPillarOnAStart [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Columns'
		  biome: #ruins
		  rows: #( '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' '........p' '.........' '.........' '.........' '.........' '.........' )
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithASightOfNoCells [
	"No pragma: only a test reads me."

	^ self mapNamed: 'Blind' withBeacons: #(  ) sight: 0
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAStartOnLava [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Hot'
		  biome: #volcano
		  rows: #( '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' 'l........' '.........' '.........' '.........' '.........' '.........' )
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAStartOnWater [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Wet'
		  rows: #( '~00' '000' '000' )
		  redStarts: {
				  (1 @ 1).
				  (1 @ 2).
				  (1 @ 3) }
		  blueStarts: {
				  (3 @ 1).
				  (3 @ 2).
				  (3 @ 3) }
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAStartTwice [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Crowded'
		  rows: #( '000' '000' '000' )
		  redStarts: {
				  (1 @ 1).
				  (1 @ 2).
				  (1 @ 3) }
		  blueStarts: {
				  (1 @ 1).
				  (3 @ 2).
				  (3 @ 3) }
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAnUnknownBiome [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Moon'
		  biome: #moon
		  rows: #( '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' '.........' '.........' '.........' '.........' '.........' '.........' )
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithAnUnknownGround [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Odd'
		  biome: #meadow
		  rows: #( '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' '.........' '....z....' '.........' '.........' '.........' '.........' )
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithTwoStarts [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Narrow'
		  rows: #( '000' '000' )
		  redStarts: {
				  (1 @ 1).
				  (1 @ 2) }
		  blueStarts: {
				  (3 @ 1).
				  (3 @ 2) }
]

{ #category : 'teams for tests' }
SkArenaTest class >> mapWithUnevenRows [
	"No pragma: only a test reads me."

	^ SkArenaMap
		  named: 'Uneven'
		  rows: #( '000' '00' '000' )
		  redStarts: {
				  (1 @ 1).
				  (1 @ 2).
				  (1 @ 3) }
		  blueStarts: {
				  (3 @ 1).
				  (2 @ 2).
				  (3 @ 3) }
]

{ #category : 'teams for tests' }
SkArenaTest class >> noTeam [
	"No pragma: only a test reads me."

	^ 42
]

{ #category : 'teams for tests' }
SkArenaTest class >> teamOfAIClasses [
	"No pragma: only a test reads me."

	^ SkTeam named: 'Odd' characters: {
			  SkBruteAI.
			  SkMageAI.
			  SkHealerAI }
]

{ #category : 'teams for tests' }
SkArenaTest class >> trioAgain [
	"No pragma: only a test reads me."

	^ SkTeam trio
]

{ #category : 'teams for tests' }
SkArenaTest class >> uncheckableTeam [
	"No pragma: only a test reads me. A character made around its instance creation method, with a number for a build."

	^ SkTeam named: 'Odd' characters: {
			  (SkCharacter new
				   setName: 'Kara'
				   kitName: 'Warrior'
				   build: 42
				   aiClass: SkBruteAI).
			  (SkCharacter named: 'Sol' kit: SkKit mage ai: SkMageAI).
			  (SkCharacter named: 'Mira' kit: SkKit cleric ai: SkHealerAI) }
]

{ #category : 'helpers' }
SkArenaTest >> cellsWalkedFrom: aCell on: aTerrain [
	"Every cell one can walk to from aCell, however long it takes."

	| reached frontier |
	reached := Set with: aCell.
	frontier := OrderedCollection with: aCell.
	[ frontier isEmpty ] whileFalse: [
			| cell |
			cell := frontier removeFirst.
			(aTerrain neighboursOf: cell)
				select: [ :each | (aTerrain canStepFrom: cell to: each) and: [ (reached includes: each) not ] ]
				thenDo: [ :each | frontier add: (reached add: each) ] ].
	^ reached
]

{ #category : 'building' }
SkArenaTest >> teamNamed: aName characters: someCharacters [

	^ SkTeam named: aName characters: someCharacters
]

{ #category : 'tests - matches' }
SkArenaTest >> testABlueNameThatLooksRenamedStaysUnique [
	"Red has Ann, and blue has both Ann and 'Ann (blue)'."

	| team battle |
	team := [ :names |
	        SkTeam named: 'Odd' characters: (names collect: [ :each | SkCharacter named: each kit: SkKit warrior ai: SkBruteAI ]) ].
	battle := (SkMatch
		           red: (team value: #( 'Ann' 'Bob' 'Bob (blue)' ))
		           blue: (team value: #( 'Ann' 'Ann (blue)' 'Bob' ))
		           on: SkArenaMap field) newBattle.
	self
		assert: (battle fighters collect: [ :each | each name ] as: Array)
		equals: #( 'Ann' 'Bob' 'Bob (blue)' 'Ann (blue) (blue)' 'Ann (blue)' 'Bob (blue) (blue)' )
]

{ #category : 'tests - kits' }
SkArenaTest >> testACharacterKeepsOnlyTheNameOfItsKit [
	"A kit made outside SkKit's own methods cannot change the numbers: the arena uses the game's kit of that name."

	| forged character |
	forged := SkKit
		          named: 'Warrior'
		          maxHp: 999
		          initiative: 99
		          maxMp: 9
		          spells: #(  ).
	character := SkCharacter named: 'Kara' kit: forged ai: SkBruteAI.
	self assert: character kit maxHp equals: 20.
	self assertEmpty: character problems
]

{ #category : 'tests - kits' }
SkArenaTest >> testAKitMakesItsFighters [
	"Without a build, a kit makes a fighter with its standard build: Strike, Shove, Charge; vitality 2; power 2."

	| kara |
	kara := SkKit warrior fighterNamed: 'Kara' team: #red at: 2 @ 3.
	self assert: kara name equals: 'Kara'.
	self assert: kara team equals: #red.
	self assert: kara kind equals: 'Warrior'.
	self assert: kara position equals: 2 @ 3.
	self assert: kara maxHp equals: 26.
	self assert: kara hp equals: 26.
	self assert: kara initiative equals: 6.
	self assert: kara maxMp equals: 3.
	self assert: kara maxAp equals: 6.
	self assert: (kara spells collect: [ :each | each name ] as: Array) equals: #( 'Strike' 'Shove' 'Charge' ).
	self assert: (kara spells collect: [ :each | each damage ] as: Array) equals: #( 7 4 0 )
]

{ #category : 'tests - maps' }
SkArenaTest >> testAMapNobodyCanStartOnSaysWhy [

	{
		(#mapWithTwoStarts -> 'Narrow has 2 start cells for red, not 3').
		(#mapWithAStartOnWater -> 'Wet has a start cell where nobody can stand: (1@1)').
		(#mapWithAPillarOnAStart -> 'Columns has a start cell where nobody can stand: (9@2)').
		(#mapWithAStartOnLava -> 'Hot has a start cell on a harmful ground: (1@2)').
		(#mapWithAnUnknownBiome -> 'Moon has no biome of the arena: #moon').
		(#mapWithAnUnknownGround -> 'not z').
		(#mapWithAStartTwice -> 'Crowded has two start cells or beacons on the same cell').
		(#mapWithUnevenRows -> 'Every row must have the same width').
		(#mapWithABeaconOnWater -> 'Lake has a beacon where nobody can stand: (5@4)').
		(#mapWithABeaconOffTheMap -> 'Edge has a beacon where nobody can stand: (10@4)').
		(#mapWithABeaconOnAStart -> 'Camp has two start cells or beacons on the same cell').
		(#mapWithASightOfNoCells -> 'Blind has a sight that is not a number of cells') } do: [ :each |
			| map |
			map := SkArenaMap fromMethod: self class class >> each key.
			self deny: map canBeFoughtOn.
			self assert: map problems size equals: 1.
			self assert: (map problems first includesSubstring: each value) description: map problems first ]
]

{ #category : 'tests' }
SkArenaTest >> testAMapSaysInShortWhatItIs [

	self assert: SkArenaMap field summary equals: '9 by 7 cells, meadow'.
	self assert: SkArenaMap fen summary equals: '9 by 7 cells, marsh, 1 beacon'.
	self assert: SkArenaMap crossroads summary equals: '9 by 7 cells, meadow, 3 beacons'
]

{ #category : 'tests - matches' }
SkArenaTest >> testAMatchGivesTheSameFightEveryTime [

	| match |
	match := SkMatch red: SkTeam trio blue: SkTeam arcane on: SkArenaMap ford.
	self assert: match play battle logString equals: match play battle logString
]

{ #category : 'tests - matches' }
SkArenaTest >> testAMatchNeedsAMapAnyoneCanFightOn [

	| map |
	map := SkArenaMap named: 'Broken' failure: 'it is broken'.
	self
		should: [ (SkMatch red: SkTeam trio blue: SkTeam arcane on: map) newBattle ]
		raise: Error
		whoseDescriptionIncludes: 'Nobody can fight on Broken'
		description: 'match'.
	self
		should: [ SkTournament teams: SkTeam samples maps: { map } ]
		raise: Error
		whoseDescriptionIncludes: 'every map'
		description: 'tournament'
]

{ #category : 'tests - matches' }
SkArenaTest >> testAMatchNeedsTeamsThatCanFight [

	| broken |
	broken := self teamNamed: 'Broken' characters: #(  ).
	self should: [ (SkMatch red: broken blue: SkTeam trio on: SkArenaMap field) newBattle ] raise: Error
]

{ #category : 'tests - matches' }
SkArenaTest >> testAMatchPutsEachTeamOnItsSide [

	| battle |
	battle := (SkMatch red: SkTeam ironWall blue: SkTeam arcane on: SkArenaMap field) newBattle.
	self assert: (battle fighters collect: [ :each | each name ] as: Array) equals: #( 'Bran' 'Hild' 'Oda' 'Vex' 'Ilo' 'Nim' ).
	self assert: (battle fighters collect: [ :each | each team ] as: Array) equals: #( #red #red #red #blue #blue #blue ).
	self assert: (battle fighters collect: [ :each | each position ] as: Array) equals: {
			(1 @ 2).
			(1 @ 4).
			(1 @ 6).
			(9 @ 2).
			(9 @ 4).
			(9 @ 6) }.
	self
		assert: (battle fighters collect: [ :each | (battle controllerOf: each) label ] as: Array)
		equals: #( #SkBruteAI #SkBruteAI #SkHealerAI #SkBruteAI #SkMageAI #SkMageAI )
]

{ #category : 'tests - matches' }
SkArenaTest >> testAPersonPlaysTheChosenSide [

	| battle |
	battle := (SkMatch red: SkTeam ironWall blue: SkTeam arcane on: SkArenaMap field) newBattleWithAPersonFor: #blue.
	self
		assert: (battle fighters collect: [ :each | (battle controllerOf: each) isAutomatic ] as: Array)
		equals: #( true true true false false false )
]

{ #category : 'tests - matches' }
SkArenaTest >> testAResultReplaysItsFightWithoutItsAIs [

	| result replay |
	result := (SkMatch red: SkTeam trio blue: SkTeam arcane on: SkArenaMap ford) play.
	self assert: result record size > 6.
	replay := result newReplay.
	self assert: (replay controllerOf: replay currentFighter) printString equals: 'Replay'.
	replay play.
	self assert: replay isOver.
	self assert: (self linesOf: replay log) equals: (self linesOf: result battle log).
	self assert: (replay hasTheStateOf: result battle)
]

{ #category : 'tests - matches' }
SkArenaTest >> testAResultSaysWhoWon [

	| result |
	result := (SkMatch red: SkTeam ironWall blue: SkTeam arcane on: SkArenaMap field) play.
	self assert: result printString equals: 'Iron wall vs Arcane on Field: Arcane wins in round 6'.
	self assert: (result outcomeFor: result match red) equals: #lost.
	self assert: (result outcomeFor: result match blue) equals: #won
]

{ #category : 'tests - matches' }
SkArenaTest >> testATeamCanMeetItself [

	| match battle |
	match := SkMatch red: SkTeam trio blue: SkTeam trio on: SkArenaMap field.
	battle := match newBattle.
	self
		assert: (battle fighters collect: [ :each | each name ] as: Array)
		equals: #( 'Kara' 'Sol' 'Mira' 'Kara (blue)' 'Sol (blue)' 'Mira (blue)' ).
	self assert: match play battle isOver
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamHasThreeToFiveCharacters [

	| teamOf |
	teamOf := [ :names |
	          self teamNamed: 'Odd' characters: (names collect: [ :each | SkCharacter named: each kit: SkKit warrior ai: SkBruteAI ]) ].
	self assert: (teamOf value: #( 'A' 'B' )) problems equals: #( 'A team has 3 to 5 characters, not 2' ).
	self assertEmpty: (teamOf value: #( 'A' 'B' 'C' )) problems.
	self assertEmpty: (teamOf value: #( 'A' 'B' 'C' 'D' 'E' )) problems.
	self assert: (teamOf value: #( 'A' 'B' 'C' 'D' 'E' 'F' )) problems equals: #( 'A team has 3 to 5 characters, not 6' )
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamMadeOfSomethingElseThanCharactersSaysWhy [

	| team |
	team := SkTeam fromMethod: self class class >> #teamOfAIClasses.
	self deny: team canFight.
	self
		assert: team problems
		equals: #( 'SkArenaTest class>>#teamOfAIClasses failed: Error: A team''s characters are made with SkCharacter named:kit:ai:' )
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamNeedsAName [

	self
		should: [ SkTeam named: nil characters: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'A team''s name is a string'
		description: 'nil'.
	self
		should: [ SkTeam named: '' characters: #(  ) ]
		raise: Error
		whoseDescriptionIncludes: 'A team''s name is a string'
		description: 'empty'
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamSaysWhatKeepsItFromFighting [

	| forged team |
	forged := SkKit
		          named: 'Titan'
		          maxHp: 999
		          initiative: 99
		          maxMp: 9
		          spells: #(  ).
	team := self teamNamed: 'Odd' characters: {
			        (SkCharacter named: 'Kara' kit: SkKit warrior ai: SkBruteAI).
			        (SkCharacter named: 'Kara' kit: forged ai: SkAI).
			        (SkCharacter named: 'Sol' kit: SkKit mage ai: Object).
			        (SkCharacter named: 'Ula' kit: SkKit cleric ai: SkHealerAI) }.
	self deny: team canFight.
	self assert: team problems equals: #( 'Kara has no kit: there is no kit named Titan'
		   'Kara has no AI: SkAI is no class of AI' 'Sol has no AI: Object is no class of AI' 'Two characters are named Kara' )
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamThatCannotBeCheckedSaysWhy [

	| team |
	team := SkTeam fromMethod: self class class >> #uncheckableTeam.
	self deny: team canFight.
	self assert: team problems size equals: 1.
	self assert: (team problems first beginsWith: 'SkArenaTest class>>#uncheckableTeam answers a team that cannot be checked: ')
]

{ #category : 'tests - teams' }
SkArenaTest >> testATeamWhoseMethodFailsSaysWhy [

	| team |
	team := SkTeam fromMethod: self class class >> #failingTeam.
	self deny: team canFight.
	self assert: team problems equals: #( 'SkArenaTest class>>#failingTeam failed: ZeroDivide' ).
	team := SkTeam fromMethod: self class class >> #noTeam.
	self assert: team problems equals: #( 'SkArenaTest class>>#noTeam answers no team' )
]

{ #category : 'tests - tournaments' }
SkArenaTest >> testATournamentCountsEveryMatchOfEachTeam [

	| tournament standings |
	tournament := SkTournament teams: SkTeam samples maps: { SkArenaMap field }.
	tournament run.
	self assert: tournament results size equals: 6.
	standings := tournament standings.
	standings do: [ :each | self assert: each played = 4 ].
	self
		assert: (standings inject: 0 into: [ :sum :each | sum + each won ])
		equals: (standings inject: 0 into: [ :sum :each | sum + each lost ]).
	self assert: (standings first precedes: standings last)
]

{ #category : 'tests - tournaments' }
SkArenaTest >> testATournamentNeedsTeamsThatCanFight [

	self
		should: [
				SkTournament
					teams: {
							SkTeam trio.
							(self teamNamed: 'Broken' characters: #(  )) }
					maps: { SkArenaMap field } ]
		raise: Error.
	self should: [ SkTournament teams: { SkTeam trio } maps: { SkArenaMap field } ] raise: Error
]

{ #category : 'tests - tournaments' }
SkArenaTest >> testATournamentPlaysEveryPairOnEveryMapOnBothSides [

	| tournament |
	tournament := SkTournament teams: SkTeam samples maps: {
			              SkArenaMap field.
			              SkArenaMap ford }.
	self assert: tournament matches size equals: 3 * 2 * 2.
	self
		assert: ((tournament matches first: 6) collect: [ :each | each printString ])
		equals: #( 'Iron wall vs Arcane on Field' 'Iron wall vs Trio on Field' 'Arcane vs Iron wall on Field'
			   'Arcane vs Trio on Field' 'Trio vs Iron wall on Field' 'Trio vs Arcane on Field' )
]

{ #category : 'tests - matches' }
SkArenaTest >> testFogIsAnOptionOfTheMatchAndTheMapGivesItsSight [
	"A match has no fog unless it says so. With fog, a fighter sees as far as the map says: 3 cells on Fen, the usual sight elsewhere."

	| match |
	match := SkMatch red: SkTeam trio blue: SkTeam arcane on: SkArenaMap fen.
	self deny: match hasFog.
	self deny: match newBattle terrain hasFog.
	match := SkMatch
		         red: SkTeam trio
		         blue: SkTeam arcane
		         on: SkArenaMap fen
		         withFog: true.
	self assert: match hasFog.
	self assert: match newBattle terrain sight equals: 3.
	self assert: (match printString endsWith: ' on Fen, in fog').
	match := SkMatch
		         red: SkTeam trio
		         blue: SkTeam arcane
		         on: SkArenaMap field
		         withFog: true.
	self assert: match newBattle terrain sight equals: SkArenaMap usualSight
]

{ #category : 'tests - maps' }
SkArenaTest >> testMapsAreFoundByTheirPragma [

	self assert: (SkArenaMap all collect: [ :each | each name -> each biome ]) equals: {
			('Caldera' -> #volcano).
			('Crossroads' -> #meadow).
			('Fen' -> #marsh).
			('Field' -> #meadow).
			('Ford' -> #meadow).
			('Glade' -> #meadow).
			('Gorge' -> #ruins).
			('Mire' -> #marsh).
			('Ridge' -> #ruins).
			('Temple' -> #ruins).
			('Terrace' -> #meadow) }
]

{ #category : 'tests - maps' }
SkArenaTest >> testMapsOfTheSameNameCannotBeFoughtOn [

	| maps |
	maps := SkArenaMap fromMethods: {
			        (SkArenaMap class >> #field).
			        (self class class >> #fieldAgain).
			        (SkArenaMap class >> #ford) }.
	self assert: (maps collect: [ :each | each name ]) equals: #( 'Field' 'Field' 'Ford' ).
	self assert: (maps collect: [ :each | each canBeFoughtOn ]) equals: #( false false true ).
	self assert: maps first problems equals: #( 'Two maps are named Field' )
]

{ #category : 'tests' }
SkArenaTest >> testNoWalkerIsShutInOnTheGamesMaps [
	"One can walk from any start cell to all cells but the ledges for leapers. Nobody is pushed onto one of those: each is 2 levels or more above the cells around it. Whoever falls or is pushed can thus walk away."

	SkArenaMap all do: [ :map |
			| terrain reached |
			terrain := map terrain.
			reached := self cellsWalkedFrom: (map startsOf: #red) first on: terrain.
			(map startsOf: #red) , (map startsOf: #blue) , map beacons do: [ :each |
				self assert: (reached includes: each) description: map name ].
			terrain cellsDo: [ :cell |
					((terrain isWalkable: cell) and: [ (reached includes: cell) not ]) ifTrue: [
							(terrain neighboursOf: cell)
								select: [ :each | reached includes: each ]
								thenDo: [ :each | self assert: (terrain climbFrom: each to: cell) >= 2 description: map name ] ] ] ]
]

{ #category : 'tests - tournaments' }
SkArenaTest >> testStandingsSortByPointsThenWinsThenName [

	| a b c d |
	a := (TacStanding team: (self teamNamed: 'A' characters: #(  )))
		     add: #won;
		     yourself.
	b := (TacStanding team: (self teamNamed: 'B' characters: #(  )))
		     add: #drawn;
		     add: #drawn;
		     add: #drawn;
		     yourself.
	c := (TacStanding team: (self teamNamed: 'C' characters: #(  )))
		     add: #won;
		     add: #lost;
		     yourself.
	d := (TacStanding team: (self teamNamed: 'D' characters: #(  )))
		     add: #drawn;
		     yourself.
	self
		assert: ((({
				   d.
				   c.
				   b.
				   a } sorted: [ :x :y | x precedes: y ]) collect: [ :each | each team name ]) as: Array)
		equals: #( 'A' 'C' 'B' 'D' ).
	self assert: a printString equals: 'A: 3 points (1 won, 0 drawn, 0 lost)'
]

{ #category : 'tests - teams' }
SkArenaTest >> testTeamsOfTheSameNameCannotFight [
	"A name chooses a team, in the menu and in the standings."

	| teams |
	teams := SkTeam fromMethods: {
			         (SkTeam class >> #trio).
			         (self class class >> #trioAgain).
			         (SkTeam class >> #arcane) }.
	self assert: (teams collect: [ :each | each name ]) equals: #( 'Arcane' 'Trio' 'Trio' ).
	self assert: teams first canFight.
	teams allButFirst do: [ :each |
			self deny: each canFight.
			self assert: each problems equals: #( 'Two teams are named Trio' ) ]
]

{ #category : 'tests - maps' }
SkArenaTest >> testTheGamesMapsAreMirrored [
	"Neither side has the better half: each row of heights and of grounds reads the same both ways, and so do the start cells. Only Terrace is uneven, on purpose: a match of a tournament is played on both sides."

	SkArenaMap all reject: [ :map | map name = 'Terrace' ] thenDo: [ :map |
			| terrain |
			terrain := map terrain.
			terrain cellsDo: [ :cell |
					| mirror |
					mirror := terrain width + 1 - cell x @ cell y.
					self assert: (terrain heightAt: cell) equals: (terrain heightAt: mirror).
					self assert: (terrain isWaterAt: cell) equals: (terrain isWaterAt: mirror).
					self assert: (terrain groundAt: cell) equals: (terrain groundAt: mirror) ].
			self assert: ((map startsOf: #red) collect: [ :each | terrain width + 1 - each x @ each y ]) equals: (map startsOf: #blue) ]
]

{ #category : 'tests - maps' }
SkArenaTest >> testTheGamesMapsCanBeFoughtOn [

	SkArenaMap all do: [ :each | self assert: each canBeFoughtOn description: each name ]
]

{ #category : 'tests' }
SkArenaTest >> testTheGamesMapsHaveCliffs [
	"Mire is flat: its pools and its bog do the work."

	SkArenaMap all reject: [ :map | map name = 'Mire' ] thenDo: [ :map |
			| terrain cliffs |
			terrain := map terrain.
			cliffs := 0.
			terrain cellsDo: [ :cell |
					cliffs := cliffs + ((terrain neighboursOf: cell) count: [ :each |
						           (terrain isWalkable: cell) and: [ (terrain isWalkable: each) and: [ (terrain climbFrom: cell to: each) >= 2 ] ] ]) ].
			self assert: cliffs > 0 description: map name ]
]

{ #category : 'tests - teams' }
SkArenaTest >> testTheSampleTeamsCanFightAndAreFound [

	SkTeam samples do: [ :each | self assert: each canFight ].
	self assertCollection: (SkTeam all collect: [ :each | each name ]) includesAll: #( 'Arcane' 'Iron wall' 'Trio' )
]
