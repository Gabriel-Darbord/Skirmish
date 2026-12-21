"
I test the game's menu, and how it starts and ends a fight. A game not added to the space plays its slides at once.
"
Class {
	#name : 'SkGameViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkGameViewTest >> fighting [

	^ SkTeam all select: [ :each | each canFight ]
]

{ #category : 'helpers' }
SkGameViewTest >> menuRowOf: aGame named: aName [
	"The menu's line for the fight or challenge named aName: the first child of each line is its name."

	^ (aGame allChildrenBreadthFirstSelect: [ :each |
		   each children isNotEmpty and: [
			   (each children first isKindOf: BlTextElement) and: [ each children first text asString = aName ] ] ]) first
]

{ #category : 'helpers' }
SkGameViewTest >> progressIn: aGame of: aChallengeName [
	"What the menu says of the player's progress in the challenge named aChallengeName: its line ends with it."

	^ (self menuRowOf: aGame named: aChallengeName) children last text asString
]

{ #category : 'helpers' }
SkGameViewTest >> section: aTitle of: aGame [
	"The menu's section under the heading aTitle."

	^ self menuRowOf: aGame named: aTitle
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testAChallengePlayedOnWithTheSameCodeStillCounts [
	"The AIs relive the record as it was: the fight is still one run of their code."

	| game view |
	game := SkGameView new.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'Run' in: game.
	view := game battleView.
	self press: 'Back' in: view bar.
	self press: 'Play on' in: view bar.
	self assert: view battle isOver.
	self assert: view isOneRun.
	self assert: view panel statusLines asArray equals: #( 'Team blue wins in round 3' 'Missed: win' 'Missed: win by round 2' )
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testAChallengeShowsThePlayersFightersAndTheirAIs [

	| game |
	game := SkGameView new.
	self press: 'Try' in: (self menuRowOf: game named: 'Healer''s duty').
	self assertCollection: (self labelsIn: game) includesAll: #( 'Ann (red)' 'Eve (red)' ).
	self deny: ((self labelsIn: game) includes: 'Cid (blue)').
	self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: 'Ann (red)')) equals: #( 'SkBruteAI' 'Browse' ).
	self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: 'Eve (red)')) equals: #( 'SkIdleAI' 'Browse' )
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testAChallengeWithADebuggedTurnDoesNotCount [
	"Its code may have changed in the debugger: the verdict shows, with a note."

	| game view |
	game := SkGameView new.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'Run' in: game.
	view := game battleView.
	view debugTurnsWith: [ :ai :turn | ai playTurn: turn ].
	self press: 'Back' in: view bar.
	self press: 'Debug' in: view bar.
	self press: 'Run' in: view bar.
	self assert: view battle isOver.
	self deny: view isOneRun.
	self
		assert: view panel statusLines asArray
		equals: #( 'Team blue wins in round 3' 'Missed: win' 'Missed: win by round 2' 'Not counted: the AIs changed during the fight.' )
]

{ #category : 'tests - arena' }
SkGameViewTest >> testAClickOnAChoiceOfTheArenaShowsTheNext [

	| game fighting row |
	game := SkGameView new.
	fighting := self fighting.
	row := self menuRowOf: game named: 'Red'.
	self assert: (self labelsOfButtonsIn: row) equals: {
			fighting first name.
			fighting second name.
			SkArenaMap all first name.
			'Fog: off'.
			'Watch'.
			'Play red'.
			'Play blue' }.
	self press: fighting first name in: row.
	self press: SkArenaMap all first name in: (self menuRowOf: game named: 'Red').
	self assert: ((self labelsOfButtonsIn: (self menuRowOf: game named: 'Red')) first: 3) equals: {
			fighting second name.
			fighting second name.
			SkArenaMap all second name }
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testAClickOnAnAIShowsTheNextAndItLastsUntilTheGameCloses [

	| game all next |
	game := SkGameView new.
	all := SkAI all.
	next := all at: (all indexOf: SkIdleAI) \\ all size + 1.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'SkIdleAI' in: game.
	self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: 'Ann (red)')) first equals: next name.
	self press: 'Menu' in: game.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: 'Ann (red)')) first equals: next name
]

{ #category : 'tests - windows' }
SkGameViewTest >> testAFightPopsOutIntoAWindowOfItsOwn [
	"Popped out, the fight offers nothing once over: Again would act on the game's window."

	| game window fight |
	game := SkGameView new.
	game whenOpeningWindowDo: [ :each |
			window := each.
			each
				host: BlHeadlessHost default;
				open ].
	game watch: (SkMatch red: SkTeam trio blue: SkTeam brawlers on: SkArenaMap glade).
	fight := game battleView.
	self press: 'Pop out' in: game.
	self assert: fight parent identicalTo: window space root.
	self assert: window title equals: 'Trio vs Brawlers on Glade'.
	self assert: game battleView isNil.
	self deny: (fight allParentsInclude: game).
	fight showEndOffers.
	self assertEmpty: (self labelsOfButtonsIn: fight panel).
	window close
]

{ #category : 'tests - jobs' }
SkGameViewTest >> testAJobThatFailsSaysWhy [

	| game |
	game := SkGameView new.
	space root addChild: game.
	game runJob: 'Failing' doing: [ :say | self error: 'no map' ] then: [ :result | self fail ].
	space waitUntilTrue: [ (self labelsIn: game) includes: 'Stopped: Error: no map' ].
	space waitUntilTrue: [ game isRunningAJob not ]
]

{ #category : 'tests - arena' }
SkGameViewTest >> testAPersonPlayingASideSeesWhatItSees [

	| game map |
	game := SkGameView new.
	game play: #blue in: (SkMatch
			 red: SkTeam trio
			 blue: SkTeam arcane
			 on: SkArenaMap fen
			 withFog: true).
	map := game battleView board map.
	self assert: map viewer equals: #blue.
	self assert: map isFogged.
	self assert: game battleView isWaitingForPerson
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testARunEndsWithItsVerdict [

	| game |
	game := SkGameView new.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'Run' in: game.
	self assert: game battleView battle isOver.
	self
		assert: game battleView panel statusLines asArray
		equals: #( 'Team blue wins in round 3' 'Missed: win' 'Missed: win by round 2' ).
	self assert: game battleView panel buttonNames asArray equals: #( 'Again' 'AIs' ).
	self press: 'AIs' in: game battleView.
	self assertCollection: (self labelsIn: game) includesAll: #( 'Goals: win, win by round 2. Best: 0 of 2 goals.' )
]

{ #category : 'tests - ladder' }
SkGameViewTest >> testATeamShowsItsCharactersWithTheirBuilds [

	| game |
	game := SkGameView new.
	game showTeam: SkTeam hunters.
	self assertCollection: (self labelsIn: game) includesAll: (SkTeam hunters characters collect: [ :each | each description ]).
	self assert: ((self labelsIn: game) includes: 'Rook, Ranger (Arrow, Volley, Hook; power 2; reach 2), played by SkMageAI').
	self assert: ((self labelsOfButtonsIn: game) count: [ :each | each = 'Browse' ]) equals: 3
]

{ #category : 'tests - tournament' }
SkGameViewTest >> testATournamentShowsTheStandingsThenEachMatchToWatch [
	"Three teams on two maps: the whole tournament of the menu's Run button plays every team of the image on every map, some 1500 matches."

	| game teams maps labels replay |
	game := SkGameView new.
	teams := {
		         SkTeam recruits.
		         SkTeam brawlers.
		         SkTeam trio }.
	maps := (SkArenaMap all select: [ :each | each canBeFoughtOn ]) first: 2.
	game runTournamentOf: (SkTournament teams: teams maps: maps).
	labels := self labelsIn: game.
	self assertCollection: labels includesAll: #( 'Tournament' 'Standings' 'Matches' ).
	self assert: (labels count: [ :each | each first isDigit and: [ each includesSubstring: ' points (' ] ]) equals: teams size.
	self assert: ((self labelsOfButtonsIn: game) count: [ :each | each = 'Watch' ]) equals: teams size * (teams size - 1) * maps size.
	self press: 'Watch' in: game.
	replay := game battleView battle.
	self assert: replay isOver.
	self assert: (replay controllerOf: replay currentFighter) printString equals: 'Replay'
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testBrowseOpensTheCodeOfTheFightersAI [

	| game browsed |
	game := SkGameView new.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'Browse' in: game.
	self assert: browsed equals: SkIdleAI.
	self press: 'Menu' in: game.
	self press: 'Browse the API' in: game.
	self assert: browsed equals: SkTurn
]

{ #category : 'tests - arena' }
SkGameViewTest >> testFogIsOffUntilTheMenuTurnsItOn [

	| game |
	game := SkGameView new.
	self press: 'Watch' in: (self menuRowOf: game named: 'Red').
	self deny: game battleView battle terrain hasFog.
	game showMenu.
	self press: 'Fog: off' in: (self menuRowOf: game named: 'Red').
	self assert: ((self labelsOfButtonsIn: (self menuRowOf: game named: 'Red')) includes: 'Fog: on').
	self press: 'Watch' in: (self menuRowOf: game named: 'Red').
	self assert: game battleView battle terrain hasFog
]

{ #category : 'tests - jobs' }
SkGameViewTest >> testInAWindowAJobRunsBelowItSaysHowItGoesThenShowsWhatItGives [

	| game go jobProcess shown |
	game := SkGameView new.
	space root addChild: game.
	go := Semaphore new.
	game
		runJob: 'Counting'
		doing: [ :say |
				jobProcess := Processor activeProcess.
				say value: 'one of two'.
				go wait.
				42 ]
		then: [ :result | shown := result ].
	space waitUntilTrue: [ (self labelsIn: game) includes: 'one of two' ].
	self assert: game isRunningAJob.
	self assertCollection: (self labelsIn: game) includesAll: #( 'Counting' ).
	self deny: jobProcess equals: Processor activeProcess.
	go signal.
	space waitUntilTrue: [ shown = 42 ].
	self deny: game isRunningAJob
]

{ #category : 'tests - jobs' }
SkGameViewTest >> testInAWindowTheTournamentAndTheLadderRunAsJobs [

	| game |
	SkLadder reset.
	game := SkGameView new.
	space root addChild: game.
	#( 'Tournament' 'Ladder' ) with: #( 'Run' 'Rate the house teams' ) do: [ :section :button |
			self press: button in: (self section: section of: game).
			self assert: game isRunningAJob.
			self press: 'Menu' in: game.
			self deny: game isRunningAJob ].
	self deny: SkLadder default isRated
]

{ #category : 'tests - jobs' }
SkGameViewTest >> testMenuStopsAJob [

	| game jobProcess |
	game := SkGameView new.
	space root addChild: game.
	game
		runJob: 'Forever'
		doing: [ :say |
				jobProcess := Processor activeProcess.
				Semaphore new wait ]
		then: [ :result | self fail ].
	space waitUntilTrue: [ jobProcess isNotNil ].
	self press: 'Menu' in: game.
	self assert: jobProcess isTerminated.
	self deny: game isRunningAJob.
	self assert: (self labelsIn: game) first equals: 'Skirmish'
]

{ #category : 'tests - AIs' }
SkGameViewTest >> testNewAIMakesOneThatPlaysAndOpensIt [

	| game browsed |
	game := SkGameView new.
	game putNewAIsIn: 'Skirmish-Test-NewAIs'.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	[
		self press: 'New AI' in: game.
		self assert: (browsed inheritsFrom: SkAI).
		self assert: browsed package name equals: 'Skirmish-Test-NewAIs'.
		self assert: (SkAI all includes: browsed).
		self assert:
			((self labelsIn: game) anySatisfy: [ :each | (each beginsWith: 'In the image: ') and: [ each includesSubstring: browsed name ] ]) ]
		ensure: [ SkEngineTestCase removePackageNamed: 'Skirmish-Test-NewAIs' ]
]

{ #category : 'tests - menu' }
SkGameViewTest >> testNewTeamOpensTheBuilderAndTheMenuThenOffersToEditTheTeam [

	| game name |
	game := SkGameView new.
	game
		putNewAIsIn: self packageOfTeams;
		putNewTeamsIn: self classOfTeams.
	[
		self press: 'New team' in: game.
		name := (game allChildrenBreadthFirstSelect: [ :each | each isKindOf: SkTeamBuilder ]) first draft name.
		self press: 'Save' in: game.
		self press: 'Menu' in: game.
		self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: name)) equals: #( 'Edit' ).
		self press: 'Edit' in: (self menuRowOf: game named: name).
		self assert: (game allChildrenBreadthFirstSelect: [ :each | each isKindOf: SkTeamBuilder ]) first draft isSaved ] ensure: [
		self removeClassOfTeams ]
]

{ #category : 'tests' }
SkGameViewTest >> testOpeningABattleAlreadyOverOffersItsEndButtons [

	| finished view |
	finished := SkBattle exampleStart.
	finished play.
	view := SkBattleView on: finished.
	view whenOverOffer: 'Menu' do: [ ].
	view start.
	self assert: view panel buttonNames asArray equals: #( 'Menu' )
]

{ #category : 'tests - arena' }
SkGameViewTest >> testPlayBlueGivesTheBlueTeamToAPerson [

	| game view |
	game := SkGameView new.
	self press: 'Play blue' in: (self menuRowOf: game named: 'Red').
	view := game battleView.
	view battle fighters do: [ :each | self assert: (view battle controllerOf: each) isAutomatic equals: each team = #red ].
	self assert: view isWaitingForPerson.
	self assert: view battle currentFighter team equals: #blue
]

{ #category : 'tests - ladder' }
SkGameViewTest >> testRatingATeamShowsWhereItStandsAndEachMatch [
	"Rating a team rates the house teams first, if they are not rated yet."

	| game team labels |
	self timeLimit: 2 minutes.
	team := SkTeam named: 'Testers' characters: {
			        (SkCharacter named: 'Una' kit: SkKit ranger ai: SkTacticianAI).
			        (SkCharacter named: 'Vic' kit: SkKit warrior ai: SkBruteAI).
			        (SkCharacter named: 'Wyn' kit: SkKit cleric ai: SkHealerAI) }.
	game := SkGameView new.
	game rate: team.
	labels := self labelsIn: game.
	self assert: (labels anySatisfy: [ :each | each beginsWith: 'Testers: rated ' ]).
	self assertCollection: labels includesAll: #( 'Among the house teams' 'Matches' ).
	self
		assert: ((self labelsOfButtonsIn: game) count: [ :each | each = 'Watch' ])
		equals: SkLadder default houseTeams size * 2 * SkLadder default maps size.
	self press: 'Watch' in: game.
	self assert: game battleView battle isOver
]

{ #category : 'tests - menu' }
SkGameViewTest >> testTheGamesOwnTeamsCannotBeEditedInTheBuilder [

	| arcane |
	arcane := SkTeam all detect: [ :each | each name = 'Arcane' ].
	self assert: (SkTeamDraft canEdit: arcane).
	self deny: ((SkGameView new teamsToEdit collect: [ :each | each name ]) includes: 'Arcane')
]

{ #category : 'tests - ladder' }
SkGameViewTest >> testTheLadderRatesTheHouseTeamsThenListsThemByRating [
	"Rating the house teams plays every pair on every map, on both sides: some 700 matches."

	| game ladder rows |
	self timeLimit: 2 minutes.
	SkLadder reset.
	game := SkGameView new.
	self press: 'Rate the house teams' in: (self section: 'Ladder' of: game).
	ladder := SkLadder default.
	self assert: ladder isRated.
	rows := ladder houseTeamsByRating collect: [ :each | (ladder ratingOf: each) printString ].
	self assertCollection: (self labelsIn: (self section: 'Ladder' of: game)) includesAll: rows.
	self
		assert: ((self labelsOfButtonsIn: (self section: 'Ladder' of: game)) first: ladder houseTeams size)
		equals: (ladder houseTeamsByRating collect: [ :each | each name ] as: Array)
]

{ #category : 'tests - arena' }
SkGameViewTest >> testTheMenuIsOneClickAwayDuringAFight [

	| game |
	game := SkGameView new.
	self press: 'Play red' in: (self menuRowOf: game named: 'Red').
	self assert: game battleView isWaitingForPerson.
	self press: 'Menu' in: game.
	self assert: game battleView isNil.
	self assertCollection: (self labelsOfButtonsIn: game) includesAll: #( 'Play red' 'Play blue' 'Watch' )
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testTheMenuKeepsTheBestRun [
	"A solved challenge stays solved, whatever a later run does."

	| game challenge |
	game := SkGameView new.
	challenge := SkChallenge named: 'First orders'.
	(game aisOf: challenge) at: 'Ann' put: SkBruteAI.
	game run: challenge.
	self assert: game battleView panel statusLines asArray equals: #( 'Team red wins in round 2' 'Met: win' 'Met: win by round 2' ).
	(game aisOf: challenge) at: 'Ann' put: SkIdleAI.
	game run: challenge.
	self assert: game battleView panel statusLines first equals: 'Team blue wins in round 3'.
	self press: 'Menu' in: game.
	self assert: (self progressIn: game of: 'First orders') equals: 'Solved'
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testTheMenuListsTheChallengesNotTriedYet [

	| game |
	game := SkGameView new.
	SkChallenge all do: [ :each | self assert: (self progressIn: game of: each name) equals: 'Not tried' ]
]

{ #category : 'tests - menu' }
SkGameViewTest >> testTheMenuOffersTheArenaATournamentTheChallengesAndTheAIs [

	| game |
	game := SkGameView new.
	self assertCollection: (self labelsIn: game) includesAll: #( 'Arena' 'Teams' 'Tournament' 'Challenges' 'AIs' 'First orders' ).
	self
		assertCollection: (self labelsOfButtonsIn: game)
		includesAll: #( 'Watch' 'Play red' 'Play blue' 'New team' 'Run' 'Try' 'New AI' 'Browse the API' ).
	self
		assertCollection: (self labelsIn: game)
		includesAll: { ('In the image: ' , (', ' join: (SkAI all collect: [ :each | each name ]))) }
]

{ #category : 'tests - arena' }
SkGameViewTest >> testWatchPlaysTheChosenMatchAndOffersAgain [

	| game fighting first |
	game := SkGameView new.
	fighting := self fighting.
	self press: 'Watch' in: (self menuRowOf: game named: 'Red').
	first := game battleView battle.
	self assert: first isOver.
	self assertCollection: (self labelsIn: game) includesAll: { ('{1} vs {2} on {3}' format: {
				 fighting first name.
				 fighting second name.
				 SkArenaMap all first name }) }.
	self assert: game battleView panel buttonNames asArray equals: #( 'Again' ).
	self press: 'Again' in: game battleView.
	self deny: game battleView battle identicalTo: first.
	self assert: game battleView battle logString equals: first logString
]

{ #category : 'tests - windows' }
SkGameViewTest >> testWatchingAMatchOfARatingKeepsTheRatingInView [
	"The replay plays in a panel over the rating screen. Another Watch replaces the panel."

	| game team first |
	self timeLimit: 2 minutes.
	team := SkTeam named: 'Testers' characters: {
			        (SkCharacter named: 'Una' kit: SkKit ranger ai: SkTacticianAI).
			        (SkCharacter named: 'Vic' kit: SkKit warrior ai: SkBruteAI).
			        (SkCharacter named: 'Wyn' kit: SkKit cleric ai: SkHealerAI) }.
	game := SkGameView new.
	game rate: team.
	self press: 'Watch' in: game.
	first := game picture.
	self assert: first parent identicalTo: game.
	self assertCollection: (self labelsIn: game) includesAll: #( 'Among the house teams' 'Matches' ).
	self assert: game battleView battle isOver.
	self press: 'Watch' in: game.
	self assert: first parent isNil.
	self assert: game picture parent identicalTo: game
]
