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
SkGameViewTest >> testAChallengeDuringWhichAnAIChangedDoesNotCount [
	"The AI changes its own code while it plays, as a person could in a browser during a live fight."

	| game challenge ai |
	game := SkGameView new.
	challenge := SkChallenge named: 'First orders'.
	ai := (SkBruteAI << #SkTestChangingAI)
		      package: self packageOfTeams;
		      install.
	[
		ai compile: 'playTurn: aTurn
	self class compile: ''changed ^ '' , aTurn battle round printString.
	super playTurn: aTurn'.
		(game aisOf: challenge) at: 'Ann' put: ai.
		game run: challenge.
		self
			assert: game battleView panel statusLines asArray
			equals: #( 'Team red wins in round 2' 'Met: win' 'Met: win by round 2' 'Not counted: the AIs changed during the fight.' ).
		self assert: (game progressIn: challenge) equals: 'Not tried' ] ensure: [
			SkEngineTestCase
				removeClassNamed: #SkTestChangingAI;
				removePackageNamed: self packageOfTeams ]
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
	#( 'Ann (red)' 'Eve (red)' ) with: #( 'SkBruteAI' 'SkIdleAI' ) do: [ :fighter :ai |
			self assert: (self chosenIn: (self menuRowOf: game named: fighter)) equals: { ai }.
			self assert: (self labelsOfButtonsIn: (self menuRowOf: game named: fighter)) equals: #( 'Browse' ) ]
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

{ #category : 'tests - reports' }
SkGameViewTest >> testAFightWatchedOffersItsReport [
	"The report is that of the fight as it went. Its bar leads back to the fight."

	| game fight chart |
	game := SkGameView new.
	game watch: (SkMatch red: SkTeam trio blue: SkTeam phalanx on: SkArenaMap field).
	fight := game battleView.
	self assert: fight panel buttonNames asArray equals: #( 'Again' 'Report' ).
	self press: 'Report' in: fight.
	self assert: game battleView isNil.
	self assertCollection: (self labelsIn: game) includesAll: #( 'Trio vs Phalanx on Field' 'The turns that cost Trio the most' ).
	chart := (game allChildrenBreadthFirstSelect: [ :each | each isKindOf: SkBalanceChart ]) first.
	self assert: chart columns size equals: fight replay size.
	self press: 'Fight' in: game.
	self assert: game battleView battle logString equals: fight battle logString
]

{ #category : 'tests - jobs' }
SkGameViewTest >> testAJobThatEndsAsMenuIsPressedShowsTheMenu [
	"The job is over, but it was stopped before the window showed its result."

	| game jobProcess shown |
	game := SkGameView new.
	space root addChild: game.
	shown := false.
	game
		runJob: 'Forever'
		doing: [ :say |
				jobProcess := Processor activeProcess.
				Semaphore new wait ]
		then: [ :result | self fail ].
	space waitUntilTrue: [ jobProcess isNotNil ].
	self press: 'Menu' in: game.
	game endJob: jobProcess with: [ shown := true ].
	space settle.
	self deny: shown.
	self assert: (self labelsIn: game) first equals: 'Skirmish'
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
	self press: 'Start the fight' in: game.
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

{ #category : 'tests - ladder' }
SkGameViewTest >> testATeamWithACoachShowsIt [

	| game browsed row |
	game := SkGameView new.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	game showTeam: SkTeam guild.
	row := (game allChildrenBreadthFirstSelect: [ :each |
		        each children size = 2 and: [ (self labelsIn: each) includes: 'Coached by SkHeadhunterCoach' ] ]) last.
	self press: 'Browse' in: row.
	self assert: browsed equals: SkHeadhunterCoach.
	game showTeam: SkTeam trio.
	self assert: ((self labelsIn: game) noneSatisfy: [ :each | each beginsWith: 'Coached by' ])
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
SkGameViewTest >> testAnAIChosenForAFighterLastsUntilTheGameCloses [

	| game |
	game := SkGameView new.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self choose: 'SkBruteAI' at: 1 in: (self menuRowOf: game named: 'Ann (red)').
	self assert: (game aisOf: (SkChallenge named: 'First orders')) equals: { ('Ann' -> SkBruteAI) } asDictionary.
	self press: 'Menu' in: game.
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self assert: (self chosenIn: (self menuRowOf: game named: 'Ann (red)')) equals: #( 'SkBruteAI' )
]

{ #category : 'tests - challenges' }
SkGameViewTest >> testBrowseOpensTheCodeOfTheFightersAI [
	"That of the AI chosen now, and not when the screen was shown."

	| game browsed |
	game := SkGameView new.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	self press: 'Try' in: (self menuRowOf: game named: 'First orders').
	self press: 'Browse' in: game.
	self assert: browsed equals: SkIdleAI.
	self choose: 'SkMageAI' at: 1 in: game.
	self press: 'Browse' in: game.
	self assert: browsed equals: SkMageAI
]

{ #category : 'tests - arena' }
SkGameViewTest >> testFogIsOffUntilTheMenuTurnsItOn [

	| game checkbox |
	checkbox := [ ((self menuRowOf: game named: 'Red') allChildrenBreadthFirstSelect: [ :each | each isKindOf: TacCheckbox ]) first ].
	game := SkGameView new.
	self press: 'Watch' in: (self menuRowOf: game named: 'Red').
	self deny: game battleView battle terrain hasFog.
	game showMenu.
	self deny: checkbox value isOn.
	checkbox value dispatchEvent: BlClickEvent new.
	self press: 'Watch' in: (self menuRowOf: game named: 'Red').
	self assert: game battleView battle terrain hasFog.
	game showMenu.
	self assert: checkbox value isOn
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
	"The menu then has it chosen in its list of AIs."

	| game browsed |
	game := SkGameView new.
	game putNewAIsIn: 'Skirmish-Test-NewAIs'.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	[
		self press: 'New AI' in: game.
		self assert: (browsed inheritsFrom: SkAI).
		self assert: browsed package name equals: 'Skirmish-Test-NewAIs'.
		self assert: (SkAI all includes: browsed).
		self assert: (self chosenIn: (self section: 'AIs' of: game)) equals: { browsed name } ] ensure: [
		SkEngineTestCase removePackageNamed: 'Skirmish-Test-NewAIs' ]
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
	self press: 'Start the fight' in: game.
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

{ #category : 'tests - arena' }
SkGameViewTest >> testTheArenaFightsTheTeamsAndTheMapChosenInItsLists [

	| game fighting maps row |
	game := SkGameView new.
	fighting := self fighting.
	maps := SkArenaMap all select: [ :each | each canBeFoughtOn ].
	row := self menuRowOf: game named: 'Red'.
	self assert: (self chosenIn: row) equals: {
			fighting first name.
			fighting second name.
			maps first name }.
	self assert: (self labelsOfButtonsIn: row) equals: #( 'Watch' 'Play red' 'Play blue' ).
	self assert: (self dropdownsIn: row) first names equals: (fighting collect: [ :each | each name ]).
	self choose: 'Trio' at: 1 in: row.
	self choose: 'Brawlers' at: 2 in: row.
	self choose: 'Glade' at: 3 in: row.
	self assert: (self chosenIn: row) equals: #( 'Trio' 'Brawlers' 'Glade' ).
	self press: 'Watch' in: row.
	self assert: ((self labelsIn: game) includes: 'Trio vs Brawlers on Glade').
	self press: 'Menu' in: game.
	self assert: (self chosenIn: (self menuRowOf: game named: 'Red')) equals: #( 'Trio' 'Brawlers' 'Glade' )
]

{ #category : 'tests - menu' }
SkGameViewTest >> testTheGamesOwnTeamsCannotBeEditedInTheBuilder [

	| all arcane |
	all := SkTeam all.
	arcane := all detect: [ :each | each name = 'Arcane' ].
	self assert: (SkTeamDraft canEdit: arcane).
	self deny: ((SkGameView new teamsToEditAmong: all) includes: arcane)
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
SkGameViewTest >> testTheLogOfAWatchedMatchStartsWithItsDraft [
	"It still does after a jump, which shows the whole log again."

	| game view |
	game := SkGameView new.
	game watch: (SkMatch red: SkTeam guild blue: SkTeam trio on: SkArenaMap field).
	view := game battleView.
	self assert: view panel logLines first equals: 'Trio bans Rune'.
	self press: 'First' in: view bar.
	self assert: (view panel logLines first: 2) asArray equals: #( 'Trio bans Rune' 'Guild fields Isa, Olm, Birk' )
]

{ #category : 'tests - menu' }
SkGameViewTest >> testTheMenuComesBackWhereItWasLeft [

	| game pane offset |
	game := SkGameView new.
	space extent: 1000 @ 500.
	space root addChild: game.
	space settle.
	pane := [ (game allChildrenBreadthFirstSelect: [ :each | each isKindOf: TacScrollPane ]) first ].
	pane value scrollTo: 200.
	offset := pane value offset.
	self assert: offset equals: 200.
	self press: 'Story' in: game.
	space settle.
	self press: 'Menu' in: game.
	space settle.
	self assert: pane value offset equals: offset
]

{ #category : 'tests - arena' }
SkGameViewTest >> testTheMenuIsOneClickAwayDuringAFight [

	| game |
	game := SkGameView new.
	self press: 'Play red' in: (self menuRowOf: game named: 'Red').
	self press: 'Start the fight' in: game.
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
		includesAll: #( 'Watch' 'Play red' 'Play blue' 'New team' 'Run' 'Try' 'New AI' 'Browse the API' 'Browse' ).
	self assert: (self dropdownsIn: (self section: 'AIs' of: game)) first names equals: (SkAI all collect: [ :each | each name ])
]

{ #category : 'tests - AIs' }
SkGameViewTest >> testTheMenuOpensTheAPIAndAnyAI [

	| game browsed |
	game := SkGameView new.
	game whenBrowsingDo: [ :aClass | browsed := aClass ].
	self press: 'Browse the API' in: game.
	self assert: browsed equals: SkTurn.
	self choose: 'SkKiterAI' at: 1 in: (self section: 'AIs' of: game).
	self press: 'Browse' in: (self section: 'AIs' of: game).
	self assert: browsed equals: SkKiterAI
]

{ #category : 'tests - menu' }
SkGameViewTest >> testTheMenuReadsEachTeamOnce [
	"A team's method is a player's code: a slow one would hold the window as many times as it is read."

	| teams |
	[
		teams := SkTeamDraft newTeamsClassNamed: self classOfTeams in: self packageOfTeams.
		teams class addSlot: #readings.
		teams class
			compile: 'readings ^ readings ifNil: [ 0 ]';
			compile: 'counted
	<skirmishTeam>
	readings := self readings + 1.
	^ SkTeam named: ''Counted'' characters: SkTeam trio characters'.
		self assert: (self labelsOfButtonsIn: (self menuRowOf: SkGameView new named: 'Counted')) equals: #( 'Edit' ).
		self assert: teams readings equals: 1 ] ensure: [ self removeClassOfTeams ]
]

{ #category : 'tests - reports' }
SkGameViewTest >> testTheReportOfATournamentsMatchLeadsBackToTheStandings [

	| game |
	game := SkGameView new.
	game runTournamentOf: (SkTournament
			 teams: {
					 SkTeam recruits.
					 SkTeam brawlers }
			 maps: { SkArenaMap field }).
	self press: 'Report' in: game.
	self assert: ((self labelsIn: game) includes: 'The turns that decide it').
	self press: 'Tournament' in: game.
	self assert: ((self labelsIn: game) includes: 'Standings')
]

{ #category : 'tests - reports' }
SkGameViewTest >> testTheReportShowsAFightPausedInAPanelAndLooksForTheTurnsThatDecide [

	| game report |
	game := SkGameView new.
	report := SkMatchReport on: (SkMatch red: SkTeam trio blue: SkTeam phalanx on: SkArenaMap field) play.
	game showReport: report backTo: 'Fight' -> [ ].
	self press: 'See' in: game.
	self assert: game picture parent identicalTo: game.
	self assert: game battleView turn equals: report costliestTurns first number - 1.
	self deny: game battleView isRunning.
	self press: 'Close' in: game picture.
	self press: 'Look for them' in: game.
	self assert: report hasTriedOtherTurns.
	self press: 'See the other' in: game.
	self assert: game picture title equals: 'The tactician plays turn ' , report otherTurns first turn number printString.
	self press: 'Last' in: game battleView bar.
	self assert: game battleView battle logString equals: report otherTurns first result battle logString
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
	self assert: game battleView panel buttonNames asArray equals: #( 'Again' 'Report' ).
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
