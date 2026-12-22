"
I am the game: a window that shows the menu, the story, the puzzles, a challenge, a tournament's results, or a battle under a bar with a Menu button.

	SkGameView open

The menu offers the arena (two teams and a map, each chosen from a list, and fog or not, to watch or play), the story and the puzzles, the challenges, a tournament of every team, and the AIs: New AI makes one from a template, and Browse opens the code of any. Code opens in Pharo's window, which comes before mine (see TacPharoWindow).

I keep, while I am open, the choices made in the arena, the AI chosen for each fighter of each challenge and mission, what the last AI tried on the puzzles solves, and how far the menu was scrolled. How far the player got is in SkProgress default, which outlives me.
"
Class {
	#name : 'SkGameView',
	#superclass : 'BlElement',
	#instVars : [
		'battleView',
		'aiChoices',
		'arenaChoices',
		'browseAction',
		'newAIsPackage',
		'picture',
		'opening',
		'newTeamsClass',
		'job',
		'puzzleAI',
		'solvedByAI',
		'menu',
		'shownAI'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkGameView class >> classOfNewTeams [
	"The class in whose class side the team builder writes new teams, made in the package of new AIs when needed."

	^ #MyTeams
]

{ #category : 'opening' }
SkGameView class >> open [
	"Open the game in a window, on its menu."

	<example>
	| space |
	space := BlSpace new.
	space
		title: 'Skirmish';
		extent: 1200 @ 650.
	space root addChild: self new.
	space show.
	^ space
]

{ #category : 'accessing' }
SkGameView class >> packageOfNewAIs [
	"Where New AI puts the AIs it makes: a package of the player's, which the game does not save."

	^ 'MyAIs'
]

{ #category : 'accessing' }
SkGameView >> aisOf: aScenario [
	"The AI class of each fighter of the player in aScenario, a challenge or a mission, by fighter name, as chosen so far. They start as the scenario's own."

	^ aiChoices at: aScenario name ifAbsentPut: [ aScenario startingAIs ]
]

{ #category : 'accessing' }
SkGameView >> battleView [
	"The battle view I show, or nil while I show the menu."

	^ battleView
]

{ #category : 'private' }
SkGameView >> chosen: aKey among: someChoices else: anIndex [
	"The one of someChoices chosen for aKey, by name, or the one at anIndex if none is."

	arenaChoices
		at: aKey
		ifPresent: [ :aName | someChoices detect: [ :each | each name = aName ] ifFound: [ :choice | ^ choice ] ifNone: [ ] ].
	^ someChoices at: anIndex
]

{ #category : 'drafting' }
SkGameView >> coachesOf: someSides decide: aDraft then: aBlock [
	"Have the coaches of someSides decide in aDraft while one of them must, then run aBlock. The coach of a player may think for seconds: meanwhile the window says so, and Menu stops it."

	(someSides allSatisfy: [ :each | (aDraft teamOf: each) coach == SkCoach ]) ifTrue: [
			aDraft askCoachesOf: someSides.
			^ aBlock value ].
	self
		runJob: ('The coaches think: {1}' format: { aDraft match })
		doing: [ :say | aDraft askCoachesOf: someSides ]
		then: [ :result | aBlock value ]
]

{ #category : 'drafting' }
SkGameView >> draft: aDraft for: aSide [
	"Go on with aDraft, where a person decides for aSide: the coach of the other side decides what it must, then the person what they must, until all is decided and the fight starts."

	| view |
	self coachesOf: { (SkMatch sideAgainst: aSide) } decide: aDraft then: [
			aDraft isDone
				ifTrue: [ self fight: (aDraft match draftedAs: aDraft) for: aSide ]
				ifFalse: [
						view := (SkDraftView on: aDraft for: aSide)
							        whenDecidedDo: [ self draft: aDraft for: aSide ];
							        whenLeftDo: [ self leave: aDraft of: aSide ];
							        yourself.
						battleView := nil.
						self
							removeChildren;
							addChild: (self newBarWith: { (SkBattlePanel newLabel: 'Draft: ' , aDraft match printString) });
							addChild: view ] ]
]

{ #category : 'jobs' }
SkGameView >> endJob: aProcess with: aBlock [
	"aProcess, a job, is over: run aBlock in the window's process, unless the job was stopped since."

	self inUI: [
			job == aProcess ifTrue: [
					job := nil.
					aBlock value ] ]
]

{ #category : 'actions' }
SkGameView >> fight: aMatch for: aSide [
	"Start the fight of aMatch, which is drafted, a person playing the team of aSide, AIs the other. In fog, the person sees what their team sees. Again starts it from the same draft."

	self
		show: ((SkBattleView on: (aMatch newBattleWithAPersonFor: aSide))
				 viewer: aSide;
				 prologue: aMatch draft lines;
				 yourself)
		titled: aMatch printString
		offering: {
				('Again' -> [ self fight: aMatch for: aSide ]).
				('New draft' -> [ self play: aSide in: aMatch ]) }
]

{ #category : 'jobs' }
SkGameView >> inUI: aBlock [
	"Run aBlock in the window's process, at its next frame."

	self enqueueTask: (BlTaskAction new action: aBlock)
]

{ #category : 'initialization' }
SkGameView >> initialize [

	super initialize.
	aiChoices := Dictionary new.
	arenaChoices := Dictionary new.
	puzzleAI := SkTacticianAI.
	shownAI := SkTacticianAI.
	browseAction := [ :aClass | TacPharoWindow open: [ aClass browse ] ].
	opening := [ :window | window open ].
	newAIsPackage := self class packageOfNewAIs.
	newTeamsClass := self class classOfNewTeams.
	self
		layout: BlLinearLayout vertical;
		background: (Color r: 0.1 g: 0.1 b: 0.13);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical matchParent ].
	self addEventHandlerOn: BlElementRemovedFromSceneGraphEvent do: [ :event | self stopJob ].
	self showMenu
]

{ #category : 'jobs' }
SkGameView >> isRunningAJob [

	^ job isNotNil
]

{ #category : 'private' }
SkGameView >> judge: aBattle of: aScenario by: aWay [
	"The verdict of aBattle, which a person played (#hand) or AIs did (#ais), as lines for the panel, and the text that closes aScenario once won. The player's progress keeps the best."

	| verdict |
	verdict := aScenario verdictOf: aBattle.
	SkProgress default note: verdict of: aScenario by: aWay.
	(aScenario closing isEmpty or: [ verdict metCount = 0 ]) ifTrue: [ ^ verdict lines ].
	^ verdict lines , { aScenario closing }
]

{ #category : 'drafting' }
SkGameView >> leave: aDraft of: aSide [
	"The person leaves the rest of aDraft to the coach of their team, aSide's."

	self coachesOf: #( #red #blue ) decide: aDraft then: [ self fight: (aDraft match draftedAs: aDraft) for: aSide ]
]

{ #category : 'reports' }
SkGameView >> lookForDecidingTurnsOf: aReport backTo: aLink [
	"Look for the turns that decide the match of aReport, saying how it goes, then show the report again with them."

	self
		runJob: 'Looking for the turns that decide the match'
		doing: [ :say |
				aReport tryOtherTurnsDo: [ :try :total |
						say value: ('Turn {1} of the {2} that {3} played' format: {
									 try.
									 total.
									 aReport losingTeam name }) ] ]
		then: [ :result | self showReport: aReport backTo: aLink ]
]

{ #category : 'private' }
SkGameView >> matchChosenAmong: someTeams on: someMaps [
	"The match the arena's choices make now. The first two teams, on the first map, without fog, until others are chosen."

	^ SkMatch
		  red: (self chosen: #red among: someTeams else: 1)
		  blue: (self chosen: #blue among: someTeams else: (2 min: someTeams size))
		  on: (self chosen: #map among: someMaps else: 1)
		  withFog: (arenaChoices at: #fog ifAbsent: [ false ])
]

{ #category : 'actions' }
SkGameView >> newAI [
	"Make an AI from the template, open its code, and show the menu, which now has it chosen in its list of AIs."

	shownAI := SkAI newAIIn: newAIsPackage.
	browseAction value: shownAI.
	self showMenu
]

{ #category : 'building' }
SkGameView >> newAIsSection [
	"New AI, which makes one and opens it, and Browse the API, which opens what an AI plays through; then the AIs in the image, and Browse, which opens the one chosen."

	^ self newSection: 'AIs' with: {
			  (self newRow: {
					   (TacButton label: 'New AI' do: [ self newAI ]).
					   (TacButton label: 'Browse the API' do: [ browseAction value: SkTurn ]).
					   (self newNote: 'Code opens in Pharo''s window.') }).
			  (self newRow: {
					   (SkChoices ai: shownAI whenChosenDo: [ :aClass | shownAI := aClass ]).
					   (TacButton label: 'Browse' do: [ browseAction value: shownAI ]) }) }
]

{ #category : 'building' }
SkGameView >> newArenaSectionOf: teams maps: maps [
	"The match to choose and play, or why there is none; then the teams that cannot fight and the maps nobody can fight on, and why."

	| fighting open |
	fighting := teams select: [ :each | each canFight ].
	open := maps select: [ :each | each canBeFoughtOn ].
	^ self newSection: 'Arena' with: { (fighting isEmpty
			   ifTrue: [ self newNote: 'No team can fight.' ]
			   ifFalse: [
					   open isEmpty
						   ifTrue: [ self newNote: 'Nobody can fight on any map.' ]
						   ifFalse: [ self newMatchRowAmong: fighting on: open ] ]) } , (self newNotesOnTeams: teams maps: maps)
]

{ #category : 'building' }
SkGameView >> newBarWith: aCollectionOfButtons [
	"The bar above a fight or a screen: a button back to the menu, then aCollectionOfButtons."

	^ BlElement new
		  layout: (BlLinearLayout horizontal
				   cellSpacing: 8;
				   alignCenterLeft;
				   yourself);
		  padding: (BlInsets all: 6);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  addChild: (TacButton label: 'Menu' do: [ self showMenu ]);
		  addChildren: aCollectionOfButtons;
		  yourself
]

{ #category : 'building' }
SkGameView >> newChallengesSection [
	"The challenges, easiest first."

	^ self newSection: 'Challenges' with: (SkChallenge all collect: [ :each |
				   self newRow: {
						   ((SkBattlePanel newLabel: each name) constraintsDo: [ :c | c horizontal exact: 200 ]).
						   (TacButton label: 'Try' do: [ self tryChallenge: each ]).
						   (self newNote: (self progressIn: each)) } ])
]

{ #category : 'building' }
SkGameView >> newLadderSectionOf: teams maps: maps [
	"The house teams by rating once they are rated, else a button to rate them; then a Rate button for each other of teams that can fight. Without a map to fight on, there is no ladder."

	| ladder rows |
	(maps anySatisfy: [ :each | each canBeFoughtOn ]) ifFalse: [
		^ self newSection: 'Ladder' with: { (self newNote: 'The ladder needs a map to fight on.') } ].
	ladder := SkLadder default.
	rows := ladder isRated
		        ifTrue: [ ladder houseTeamsByRating collect: [ :each | self newRowOfHouseTeam: each rated: (ladder ratingOf: each) ] ]
		        ifFalse: [
				        { (self newRow: {
						         (TacButton label: 'Rate the house teams' do: [ self rateHouseTeams ]).
						         (self newNote:
							          ('{1} teams of the game, every one against every other on each map, on both sides: {2} matches' format: {
									           ladder houseTeams size.
									           ladder houseMatchCount })) }) } ].
	^ self newSection: 'Ladder' with: rows , ((self playersTeamsAmong: teams) collect: [ :each |
				   self newRow: {
						   (TacButton label: 'Rate' do: [ self rate: each ]).
						   (TacButton label: each name do: [ self showTeam: each ]).
						   (self newNote: each summary) } ])
]

{ #category : 'building' }
SkGameView >> newMatchRowAmong: someTeams on: someMaps [
	"The lists of teams for each side and of maps, and fog or not; then Watch, Play red and Play blue, with what is chosen by then."

	| choice match |
	choice := self matchChosenAmong: someTeams on: someMaps.
	match := [ self matchChosenAmong: someTeams on: someMaps ].
	^ self newRow: {
			  (SkBattlePanel newLabel: 'Red').
			  (SkChoices team: choice red among: someTeams whenChosenDo: [ :aTeam | arenaChoices at: #red put: aTeam name ]).
			  (SkBattlePanel newLabel: 'Blue').
			  (SkChoices team: choice blue among: someTeams whenChosenDo: [ :aTeam | arenaChoices at: #blue put: aTeam name ]).
			  (SkBattlePanel newLabel: 'Map').
			  (SkChoices map: choice map among: someMaps whenChosenDo: [ :aMap | arenaChoices at: #map put: aMap name ]).
			  (TacCheckbox label: 'Fog' isOn: choice hasFog whenChangedDo: [ :isOn | arenaChoices at: #fog put: isOn ]).
			  (TacButton label: 'Watch' do: [ self watch: match value ]).
			  (TacButton label: 'Play red' do: [ self play: #red in: match value ]).
			  (TacButton label: 'Play blue' do: [ self play: #blue in: match value ]) }
]

{ #category : 'building' }
SkGameView >> newMenu [
	"Each team and each map is read once: their methods are the players' code, and a slow one takes its time at each reading."

	| teams maps |
	teams := SkTeam all.
	maps := SkArenaMap all.
	^ self newScreen: {
			  (self newTitle: 'Skirmish').
			  (self newArenaSectionOf: teams maps: maps).
			  self newStorySection.
			  self newChallengesSection.
			  (self newTeamsSectionOf: teams).
			  (self newLadderSectionOf: teams maps: maps).
			  (self newTournamentSectionOf: teams maps: maps).
			  self newAIsSection }
]

{ #category : 'building' }
SkGameView >> newNote: aString [

	^ SkBattlePanel newLabel: aString color: SkBattlePanel noteColor
]

{ #category : 'building' }
SkGameView >> newNotesOnTeams: someTeams maps: someMaps [
	"A note for each team that cannot fight and each map nobody can fight on, saying why."

	^ (someTeams reject: [ :each | each canFight ] thenCollect: [ :each |
			   self newNote: ('{1} cannot fight: {2}' format: {
						    each name.
						    (', ' join: each problems) }) ]) , (someMaps reject: [ :each | each canBeFoughtOn ] thenCollect: [ :each |
			   self newNote: ('Nobody can fight on {1}: {2}' format: {
						    each name.
						    (', ' join: each problems) }) ])
]

{ #category : 'actions' }
SkGameView >> newReplayViewOf: aResult [
	"A view of the fight of aResult, as it was."

	^ (SkReplayView replaying: aResult replay)
		  prologue: aResult match draft lines;
		  yourself
]

{ #category : 'reports' }
SkGameView >> newReportButtonOf: aResult backTo: aLink [

	^ TacButton label: 'Report' do: [ self showReport: (SkMatchReport on: aResult) backTo: aLink ]
]

{ #category : 'building' }
SkGameView >> newRow: someElements [
	"Elements side by side, centred on their line."

	^ BlElement new
		  layout: (BlLinearLayout horizontal
				   cellSpacing: 8;
				   alignCenterLeft;
				   yourself);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]

{ #category : 'building' }
SkGameView >> newRowOfHouseTeam: aTeam rated: aRating [
	"Its rating, its name, which shows the team, and its kits and AIs."

	^ self newRow: {
			  ((SkBattlePanel newLabel: aRating printString) constraintsDo: [ :c | c horizontal exact: 50 ]).
			  (TacButton label: aTeam name do: [ self showTeam: aTeam ]).
			  (self newNote: aTeam summary) }
]

{ #category : 'puzzles' }
SkGameView >> newRowOfPuzzle: aPuzzle [

	| lines |
	lines := { ((SkProgress default isWon: aPuzzle by: #hand)
		          ifTrue: [ 'Solved' ]
		          ifFalse: [ 'Not solved yet' ]) }.
	(solvedByAI isNotNil and: [ solvedByAI includes: aPuzzle name ]) ifTrue: [ lines := lines , { (puzzleAI name , ' solves it') } ].
	^ self newRow: {
			  ((SkBattlePanel newLabel: aPuzzle name) constraintsDo: [ :c | c horizontal exact: 200 ]).
			  (TacButton label: 'Play' do: [ self playPuzzle: aPuzzle ]).
			  (self newNote: ('. ' join: lines)) }
]

{ #category : 'building' }
SkGameView >> newScreen: someElements [
	"A screen of someElements, one under the other. It scrolls, as it may grow longer than the window."

	^ TacScrollPane on: (BlElement new
			   layout: (BlLinearLayout vertical cellSpacing: 16);
			   padding: (BlInsets all: 40);
			   constraintsDo: [ :c |
					   c horizontal matchParent.
					   c vertical fitContent ];
			   addChildren: someElements;
			   yourself)
]

{ #category : 'building' }
SkGameView >> newSection: aTitle with: someElements [
	"someElements under a heading."

	^ BlElement new
		  layout: (BlLinearLayout vertical cellSpacing: 12);
		  padding: (BlInsets top: 16);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  addChild: (SkBattlePanel newHeading: aTitle);
		  addChildren: someElements;
		  yourself
]

{ #category : 'building' }
SkGameView >> newStorySection [
	"The story and the puzzles, each with a screen of its own."

	| progress missions puzzles |
	progress := SkProgress default.
	missions := SkMission all.
	puzzles := SkPuzzle all.
	^ self newSection: 'Story and puzzles' with: {
			  (self newRow: {
					   ((SkBattlePanel newLabel: 'The Lamp Company') constraintsDo: [ :c | c horizontal exact: 200 ]).
					   (TacButton label: 'Story' do: [ self showStory ]).
					   (self newNote: ('{1} of {2} missions won' format: {
								     (missions count: [ :each | (progress isWon: each by: #hand) or: [ progress isWon: each by: #ais ] ]).
								     missions size })) }).
			  (self newRow: {
					   ((SkBattlePanel newLabel: 'Win in one round') constraintsDo: [ :c | c horizontal exact: 200 ]).
					   (TacButton label: 'Puzzles' do: [ self showPuzzles ]).
					   (self newNote: ('{1} of {2} puzzles solved' format: {
								     (puzzles count: [ :each | progress isWon: each by: #hand ]).
								     puzzles size })) }) }
]

{ #category : 'building' }
SkGameView >> newTeamsSectionOf: teams [
	"New team, which opens the team builder on a new team; then each of teams that the players can edit, with Edit, which opens it in the builder."

	^ self newSection: 'Teams' with: { (self newRow:
			   { (TacButton label: 'New team' do: [ self showBuilderOf: (SkTeamDraft newIn: newTeamsClass package: newAIsPackage) ]) }) }
		  , ((self teamsToEditAmong: teams) collect: [ :each |
					   self newRow: {
							   (SkBattlePanel newLabel: each name).
							   (TacButton label: 'Edit' do: [ self showBuilderOf: (SkTeamDraft editing: each) ]).
							   (self newNote: (each canFight
									     ifTrue: [ each summary ]
									     ifFalse: [ each problems first ])) } ])
]

{ #category : 'building' }
SkGameView >> newTitle: aString [

	^ BlTextElement new text: (aString asRopedText
			   foreground: Color white;
			   fontSize: 32;
			   yourself)
]

{ #category : 'building' }
SkGameView >> newTournamentSectionOf: teams maps: maps [

	| fighting |
	fighting := teams select: [ :each | each canFight ].
	fighting size < 2 ifTrue: [
		^ self newSection: 'Tournament' with: { (self newNote: 'A tournament needs two teams that can fight.') } ].
	(maps anySatisfy: [ :each | each canBeFoughtOn ]) ifFalse: [
		^ self newSection: 'Tournament' with: { (self newNote: 'A tournament needs a map to fight on.') } ].
	^ self newSection: 'Tournament' with: { (self newRow: {
				   (TacButton label: 'Run' do: [ self runTournament ]).
				   (self newNote: ('{1} teams, every one against every other on each map, on both sides' format: { fighting size })) }) }
]

{ #category : 'building' }
SkGameView >> newViewOf: aScenario summary: aString [
	"What aScenario, a challenge or a mission, asks for, and who fights. aString says how far the player got."

	^ (SkScenarioView on: aScenario ais: (self aisOf: aScenario) summary: aString)
		  whenBrowsingDo: [ :aClass | browseAction value: aClass ];
		  yourself
]

{ #category : 'story' }
SkGameView >> offersAfter: aMission [
	"What the end of aMission offers, besides playing it again: its own screen, and the next one, if any."

	| missions index |
	missions := SkMission all.
	index := missions findFirst: [ :each | each name = aMission name ].
	^ { ('Mission' -> [ self showMission: aMission ]) } , (index = missions size
		   ifTrue: [ { ('Story' -> [ self showStory ]) } ]
		   ifFalse: [ { ('Next' -> [ self showMission: (missions at: index + 1) ]) } ])
]

{ #category : 'puzzles' }
SkGameView >> offersAfterPuzzle: aPuzzle [
	"The next puzzle, if any, and the list of them."

	| puzzles index |
	puzzles := SkPuzzle all.
	index := puzzles findFirst: [ :each | each name = aPuzzle name ].
	^ (index < puzzles size
		   ifTrue: [ { ('Next' -> [ self playPuzzle: (puzzles at: index + 1) ]) } ]
		   ifFalse: [ #(  ) ]) , { ('Puzzles' -> [ self showPuzzles ]) }
]

{ #category : 'accessing' }
SkGameView >> picture [
	"The panel of the replay watched over the rating screen, if any."

	^ picture
]

{ #category : 'actions' }
SkGameView >> play: aSide in: aMatch [
	"A person plays the team of aSide in aMatch, AIs the other: first its draft, then the fight."

	self draft: aMatch newDraft for: aSide
]

{ #category : 'story' }
SkGameView >> playMission: aMission [
	"A person plays the company by hand, AIs the others."

	| view |
	view := SkBattleView on: aMission newBattleForAPerson.
	view whenOverShow: [ :battle | self judge: battle of: aMission by: #hand ].
	self
		show: view
		titled: aMission name
		with: { (TacButton quietLabel: 'Start over' do: [ self playMission: aMission ]) }
		offering: { ('Again' -> [ self playMission: aMission ]) } , (self offersAfter: aMission)
]

{ #category : 'puzzles' }
SkGameView >> playPuzzle: aPuzzle [
	"A person plays aPuzzle. The bar offers to start over at any time, and to see a solution."

	| view |
	view := SkBattleView on: aPuzzle newBattleForAPerson.
	view prologue: { aPuzzle briefing }.
	view whenOverShow: [ :battle |
			self judge: battle of: aPuzzle by: #hand.
			{ (battle winner = aPuzzle team
				 ifTrue: [ 'Solved!' ]
				 ifFalse: [ 'Not solved: the enemies are still there.' ]) } ].
	self
		show: view
		titled: aPuzzle name
		with: {
				(TacButton label: 'Start over' do: [ self playPuzzle: aPuzzle ]).
				(TacButton quietLabel: 'Solution' do: [ self showSolutionOf: aPuzzle ]).
				(TacButton quietLabel: 'Puzzles' do: [ self showPuzzles ]) }
		offering: { ('Again' -> [ self playPuzzle: aPuzzle ]) } , (self offersAfterPuzzle: aPuzzle)
]

{ #category : 'accessing' }
SkGameView >> playersTeamsAmong: teams [
	"Those of teams that can fight, but for the house teams."

	| houseNames |
	houseNames := SkTeam houseTeams collect: [ :each | each name ].
	^ teams select: [ :each | each canFight and: [ (houseNames includes: each name) not ] ]
]

{ #category : 'actions' }
SkGameView >> popOut: aBattleView titled: aString [
	"Move the fight of aBattleView into a window of its own, as large as I am, and show the menu. The fight there offers nothing once over: its offers would act on my screen. Answer the window."

	| window |
	self removeChildren.
	aBattleView forgetEndOffers.
	window := TacWindow on: aBattleView titled: aString extent: self extent.
	opening value: window.
	self showMenu.
	^ window
]

{ #category : 'accessing' }
SkGameView >> progressIn: aScenario [
	"How far the player's AIs got in aScenario, in one run: 'Not tried', 'Best: 1 of 2 goals', or 'Solved'."

	^ SkProgress default summaryOf: aScenario by: #ais
]

{ #category : 'story' }
SkGameView >> progressInMission: aMission [

	^ 'By hand: {1}. By AIs: {2}' format: {
			  (SkProgress default summaryOf: aMission by: #hand).
			  (SkProgress default summaryOf: aMission by: #ais) }
]

{ #category : 'jobs' }
SkGameView >> progressOf: aNumber in: aTotal last: aResult [

	^ '{1} of {2} matches. Last: {3}' format: {
			  aNumber.
			  aTotal.
			  aResult printString }
]

{ #category : 'actions' }
SkGameView >> putInPicture: aReplayView titled: aString [
	"Show aReplayView in a panel over what I show, instead of the one there. Popped out, its fight offers nothing once over."

	picture ifNotNil: [ :old | old close ].
	battleView := aReplayView.
	picture := (TacPictureInPicture titled: aString showing: aReplayView)
		           extent: 760 @ 480;
		           whenPoppingOutDo: [ :window |
				           aReplayView forgetEndOffers.
				           opening value: window ];
		           yourself.
	picture showOver: self
]

{ #category : 'initialization' }
SkGameView >> putNewAIsIn: aPackageName [
	"Have New AI make its AIs in the package named aPackageName."

	newAIsPackage := aPackageName
]

{ #category : 'initialization' }
SkGameView >> putNewTeamsIn: aClassName [
	"Have the team builder write new teams in the class named aClassName, made in the package of new AIs when needed."

	newTeamsClass := aClassName
]

{ #category : 'actions' }
SkGameView >> rate: aTeam [
	"Rate aTeam against the house teams, rating them first if need be, saying how it goes, then show its rating."

	| ladder |
	ladder := SkLadder default.
	self
		runJob: ('Rating {1}' format: { aTeam name })
		doing: [ :say |
				| played |
				played := 0.
				ladder isRated ifFalse: [
						ladder rateHouseTeamsDo: [ :result |
								played := played + 1.
								say value: 'The house teams first: ' , (self progressOf: played in: ladder houseMatchCount last: result) ] ].
				played := 0.
				ladder rate: aTeam do: [ :result |
						played := played + 1.
						say value: (self progressOf: played in: (ladder matchCountOf: aTeam) last: result) ] ]
		then: [ :rated | self showRating: rated ]
]

{ #category : 'actions' }
SkGameView >> rateHouseTeams [
	"Rate the house teams, saying how it goes, then show the menu, which lists them by rating."

	| ladder played |
	ladder := SkLadder default.
	played := 0.
	self
		runJob: 'Rating the house teams'
		doing: [ :say |
				ladder rateHouseTeamsDo: [ :result |
						played := played + 1.
						say value: (self progressOf: played in: ladder houseMatchCount last: result) ] ]
		then: [ :ratings | self showMenu ]
]

{ #category : 'actions' }
SkGameView >> run: aChallenge [

	self run: aChallenge offering: { ('AIs' -> [ self tryChallenge: aChallenge ]) }
]

{ #category : 'actions' }
SkGameView >> run: aScenario offering: someOffers [
	"Run aScenario with the AIs as chosen, as Watch does. Once it ends, the panel shows its verdict, which the player's progress keeps if it is the best so far and the fight is one run of the AIs' code: a fight during which their code changed, or that played on after it did, or whose turn was debugged, mixes two versions of it."

	| view ais code |
	ais := (self aisOf: aScenario) copy.
	code := ais collect: [ :each | each playingMethods ].
	view := SkReplayView live: ((aScenario replayWithAIs: ais of: #(  )) branchAt: 0).
	view whenOverShow: [ :battle |
			(view isOneRun and: [ code = (ais collect: [ :each | each playingMethods ]) ])
				ifTrue: [ self judge: battle of: aScenario by: #ais ]
				ifFalse: [ (aScenario verdictOf: battle) lines , #( 'Not counted: the AIs changed during the fight.' ) ] ].
	self show: view titled: aScenario name offering: { ('Again' -> [ self run: aScenario offering: someOffers ]) } , someOffers
]

{ #category : 'jobs' }
SkGameView >> runJob: aString doing: aBlock then: aDoneBlock [
	"Run aBlock, which takes a block to say how it goes, then aDoneBlock with what aBlock answers. In a space, aBlock runs in a process of its own, below the window's, so that the window is drawn meanwhile: the screen says aString and how it goes, and its Menu button stops the job: aDoneBlock does not run then, even if aBlock just ended. Out of a space, as in tests, it runs at once."

	| progress say |
	self isAttachedToSceneGraph ifFalse: [ ^ aDoneBlock value: (aBlock value: [ :text |  ]) ].
	self stopJob.
	progress := BlElement new
		            layout: BlLinearLayout vertical;
		            constraintsDo: [ :c |
				            c horizontal matchParent.
				            c vertical fitContent ];
		            yourself.
	say := [ :text |
		       self inUI: [
				       progress
					       removeChildren;
					       addChild: (self newNote: text) ] ].
	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: #(  ));
		addChild: (self newScreen: {
						 (self newTitle: aString).
						 progress }).
	job := [
		       [
			       | result |
			       result := aBlock value: say.
			       self endJob: Processor activeProcess with: [ aDoneBlock value: result ] ]
			       on: Error
			       do: [ :error |
					       say value: 'Stopped: ' , error description.
					       self endJob: Processor activeProcess with: [ ] ] ]
		       forkAt: Processor userBackgroundPriority
		       named: 'Skirmish: ' , aString
]

{ #category : 'actions' }
SkGameView >> runTournament [
	"Play every team that can fight against every other on every map anyone can fight on, then show the standings."

	self runTournamentOf:
		(SkTournament
			 teams: (SkTeam all select: [ :each | each canFight ])
			 maps: (SkArenaMap all select: [ :each | each canBeFoughtOn ]))
]

{ #category : 'actions' }
SkGameView >> runTournamentOf: aTournament [
	"Play every match of aTournament, saying how it goes, then show the standings."

	| played |
	played := 0.
	self
		runJob: 'Tournament'
		doing: [ :say |
				aTournament runDo: [ :result |
						played := played + 1.
						say value: (self progressOf: played in: aTournament matches size last: result) ].
				aTournament ]
		then: [ :finished | self showTournament: finished ]
]

{ #category : 'showing' }
SkGameView >> show: aScenarioView of: aScenario bar: someButtons [

	self
		showScreen: {
				(self newTitle: aScenario name).
				aScenarioView }
		bar: someButtons
]

{ #category : 'showing' }
SkGameView >> show: aBattleView titled: aString offering: someOffers [
	"Show aBattleView under a bar with a Menu button, aString and a Pop out button, instead of what I show, and start it. Once its fight is over, it offers each of someOffers, as name -> block."

	self
		show: aBattleView
		titled: aString
		with: #(  )
		offering: someOffers
]

{ #category : 'showing' }
SkGameView >> show: aBattleView titled: aString with: someButtons offering: someOffers [
	"As show:titled:offering:, with someButtons in the bar."

	battleView := aBattleView.
	someOffers do: [ :each | aBattleView whenOverOffer: each key do: each value ].
	aBattleView constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	self
		removeChildren;
		addChild: (self newBarWith: {
						 ((SkBattlePanel newLabel: aString) constraintsDo: [ :c | c linear vertical alignCenter ]).
						 (TacButton quietLabel: 'Pop out' do: [ self popOut: aBattleView titled: aString ]) } , someButtons);
		addChild: aBattleView.
	aBattleView start
]

{ #category : 'showing' }
SkGameView >> showBuilderOf: aDraft [
	"The team builder on aDraft, under a bar with a Menu button."

	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: #(  ));
		addChild: (TacScrollPane on: (SkTeamBuilder on: aDraft))
]

{ #category : 'showing' }
SkGameView >> showMenu [
	"Show the menu, scrolled as it was when the person left it. A job running stops."

	| offset |
	offset := menu ifNil: [ 0 ] ifNotNil: [ :old | old offset ].
	self stopJob.
	battleView := nil.
	menu := self newMenu.
	menu startAt: offset.
	self
		removeChildren;
		addChild: menu
]

{ #category : 'story' }
SkGameView >> showMission: aMission [
	"Show aMission before it starts, to play by hand, or to give to the AIs chosen."

	self
		show: ((self newViewOf: aMission summary: (self progressInMission: aMission))
				 offerPlay: [ self playMission: aMission ];
				 offerAIs: 'Or have AIs play your side in your place:'
				 named: 'Send the AIs'
				 do: [ self run: aMission offering: (self offersAfter: aMission) ];
				 yourself)
		of: aMission
		bar: { (TacButton label: 'Story' do: [ self showStory ]) }
]

{ #category : 'puzzles' }
SkGameView >> showPuzzles [
	"An AI to try on every puzzle; then the puzzles, easiest first, and which are solved, by hand or by the AI last tried."

	| puzzles |
	puzzles := SkPuzzle all.
	self
		showScreen: {
				(self newTitle: 'Puzzles').
				(self newNote: 'Win before the round ends. Your fighters all play first, and you can start over as often as you like.').
				(self newRow: {
						 (SkBattlePanel newLabel: 'Or have an AI play them all').
						 (SkChoices ai: puzzleAI whenChosenDo: [ :aClass |
								  puzzleAI := aClass.
								  solvedByAI := nil.
								  self showPuzzles ]).
						 (TacButton label: 'Try it on all' do: [ self tryAIOnPuzzles ]).
						 (self newNote: (solvedByAI ifNil: [ '' ] ifNotNil: [ :solved |
									   '{1} solves {2} of {3}' format: {
											   puzzleAI name.
											   solved size.
											   puzzles size } ])) }).
				(self newSection: 'By hand' with: (puzzles collect: [ :each | self newRowOfPuzzle: each ])) }
		bar: #(  )
]

{ #category : 'showing' }
SkGameView >> showRating: aRatedTeam [
	"Its rating, where it stands among the house teams, then each match with a button to watch its replay in a panel over the screen and one to read its report."

	| ladder standing ranked |
	ladder := SkLadder default.
	standing := aRatedTeam standing.
	ranked := ladder houseTeams collect: [ :each | each -> (ladder ratingOf: each) ] as: OrderedCollection.
	ranked add: aRatedTeam team -> aRatedTeam rating.
	ranked sort: [ :a :b | a value >= b value ].
	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: { (TacButton label: 'Rate again' do: [ self rate: aRatedTeam team ]) });
		addChild: (self newScreen: {
						 (self newTitle: ('{1}: rated {2}' format: {
											   aRatedTeam team name.
											   aRatedTeam rating })).
						 (self newNote: ('{1} won, {2} drawn, {3} lost against the house teams' format: {
											   standing won.
											   standing drawn.
											   standing lost })).
						 (self newSection: 'Among the house teams' with: (ranked collect: [ :each |
											   SkBattlePanel
												   newLabel: ('{1}  {2}' format: {
																    each value.
																    each key name })
												   color: (each key == aRatedTeam team
														    ifTrue: [ Color white ]
														    ifFalse: [ SkBattlePanel noteColor ]) ])).
						 (self newSection: 'Matches' with: (aRatedTeam results collect: [ :each |
											   self newRow: {
														   (TacButton label: 'Watch' do: [ self watchInPicture: each ]).
														   (self newReportButtonOf: each backTo: 'Rating' -> [ self showRating: aRatedTeam ]).
														   (SkBattlePanel newLabel: each printString) } ])) })
]

{ #category : 'reports' }
SkGameView >> showReport: aReport backTo: aLink [
	"The report of a match (see SkReportView). aLink, as name -> block, shows again the screen that the person came from. The fights they ask to see show in a panel over the report."

	| view |
	view := (SkReportView on: aReport)
		        whenWatchingDo: [ :result :skipped :title | self watchInPicture: result titled: title from: skipped ];
		        whenLookingDo: [ self lookForDecidingTurnsOf: aReport backTo: aLink ];
		        yourself.
	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: { (TacButton label: aLink key do: aLink value) });
		addChild: (self newScreen: {
						 (self newTitle: aReport result match printString).
						 view })
]

{ #category : 'reports' }
SkGameView >> showReportOfFight: aResult [
	"The report of a fight watched, whose bar leads back to the fight."

	self showReport: (SkMatchReport on: aResult) backTo: 'Fight' -> [ self watchReplayOf: aResult ]
]

{ #category : 'showing' }
SkGameView >> showScreen: someElements bar: someButtons [
	"Show a screen of someElements under a bar of someButtons, instead of what I show."

	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: someButtons);
		addChild: (self newScreen: someElements)
]

{ #category : 'puzzles' }
SkGameView >> showSolutionOf: aPuzzle [
	"Play the solution of aPuzzle. A person can pause it, step it and go back, as any replay."

	self
		show: (SkReplayView replaying: aPuzzle solutionReplay)
		titled: aPuzzle name , ', solved'
		with: {
				(TacButton label: 'Play it' do: [ self playPuzzle: aPuzzle ]).
				(TacButton quietLabel: 'Puzzles' do: [ self showPuzzles ]) }
		offering: { ('Again' -> [ self showSolutionOf: aPuzzle ]) } , (self offersAfterPuzzle: aPuzzle)
]

{ #category : 'story' }
SkGameView >> showStory [
	"The missions, in the order of the story, and how far the player got in each, by hand and with AIs."

	self
		showScreen: {
				(self newTitle: 'The Lamp Company').
				(self newNote: 'Play each mission by hand, or have your AIs play it.') } , (SkMission all withIndexCollect: [ :each :index |
					 self newRow: {
							 ((SkBattlePanel newLabel: ('{1}. {2}' format: {
										    index.
										    each name })) constraintsDo: [ :c | c horizontal exact: 200 ]).
							 (TacButton label: 'Open' do: [ self showMission: each ]).
							 (self newNote: (self progressInMission: each)) } ])
		bar: #(  )
]

{ #category : 'showing' }
SkGameView >> showTeam: aTeam [
	"Each character of aTeam: its figure, its kit, its build and its AI, with a button to open the AI's code. Then its coach, if it is not the plain one."

	| color coach |
	color := SkBoardMap namedTeamColors at: #red.
	coach := aTeam coach == SkCoach
		         ifTrue: [ #(  ) ]
		         ifFalse: [
				         { (self newRow: {
						          (TacButton label: 'Browse' do: [ browseAction value: aTeam coach ]).
						          (SkBattlePanel newLabel: 'Coached by ' , aTeam coach name) }) } ].
	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: #(  ));
		addChild: (self newScreen: { (self newTitle: aTeam name) } , (aTeam characters collect: [ :each |
									  self newRow: {
												  ((SkArt figureOf: each kitName team: color) asElementOfHeight: 64).
												  (TacButton label: 'Browse' do: [ browseAction value: each aiClass ]).
												  (SkBattlePanel newLabel: each description) } ]) , coach)
]

{ #category : 'showing' }
SkGameView >> showTournament: aTournament [
	"The standings of aTournament, which has run, then each result with a button to watch its replay and one to read its report."

	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: { (TacButton label: 'Run again' do: [ self runTournament ]) });
		addChild: (self newScreen: {
						 (self newTitle: 'Tournament').
						 (self newSection: 'Standings' with: (aTournament standings withIndexCollect: [ :each :index |
											   SkBattlePanel newLabel: ('{1}. {2}' format: {
																    index.
																    each }) ])).
						 (self newSection: 'Matches' with: (aTournament results collect: [ :each |
											   self newRow: {
														   (TacButton label: 'Watch' do: [ self watchReplayOf: each ]).
														   (self newReportButtonOf: each backTo: 'Tournament' -> [ self showTournament: aTournament ]).
														   (SkBattlePanel newLabel: each printString) } ])) })
]

{ #category : 'jobs' }
SkGameView >> stopJob [
	"Stop the job running, if any. A match it was playing stops with it, AIs included."

	job ifNotNil: [ :process |
			job := nil.
			process terminate ]
]

{ #category : 'accessing' }
SkGameView >> teamsToEditAmong: teams [
	"Those of teams the builder can edit, but for those of the game itself: the players'."

	^ teams select: [ :each | (SkTeamDraft canEdit: each) and: [ each method package ~= SkTeam package ] ]
]

{ #category : 'puzzles' }
SkGameView >> tryAIOnPuzzles [
	"Have the AI chosen play every puzzle, saying how it goes, then show which it solves."

	self
		runJob: ('{1} plays the puzzles' format: { puzzleAI name })
		doing: [ :say |
				SkPuzzle all
					select: [ :each |
							say value: each name.
							each isSolvedBy: puzzleAI ]
					thenCollect: [ :each | each name ] ]
		then: [ :names |
				solvedByAI := names.
				self showPuzzles ]
]

{ #category : 'actions' }
SkGameView >> tryChallenge: aChallenge [
	"Show aChallenge before it starts, to run with the AIs chosen."

	self
		show: ((self newViewOf: aChallenge summary: (self progressIn: aChallenge))
				 offerAIs: 'Choose the AI of each fighter of your side. Those against you have their own.'
				 named: 'Run'
				 do: [ self run: aChallenge ];
				 yourself)
		of: aChallenge
		bar: #(  )
]

{ #category : 'actions' }
SkGameView >> watch: aMatch [
	"Draft aMatch, then start it, its AIs playing both teams. The person can pause it, step it, go back, play on from any turn and debug a turn (see SkReplayView)."

	| draft |
	draft := aMatch newDraft.
	self coachesOf: #( #red #blue ) decide: draft then: [ self watchDrafted: (aMatch draftedAs: draft) ]
]

{ #category : 'actions' }
SkGameView >> watchDrafted: aMatch [
	"Start aMatch, which is drafted, its AIs playing both teams. The report offered at its end is that of the fight as it then went: the person may have gone back and played on."

	| view |
	view := (SkReplayView live: ((aMatch replayOf: #(  )) branchAt: 0))
		        prologue: aMatch draft lines;
		        yourself.
	self show: view titled: aMatch printString offering: {
			('Again' -> [ self watchDrafted: aMatch ]).
			('Report' -> [ self showReportOfFight: (SkMatchResult match: aMatch battle: view battle record: view replay record asArray) ]) }
]

{ #category : 'actions' }
SkGameView >> watchInPicture: aResult [
	"Watch the fight of aResult again, as it was, in a panel over what I show."

	| view |
	view := self newReplayViewOf: aResult.
	view whenOverOffer: 'Again' do: [ self watchInPicture: aResult ].
	self putInPicture: view titled: aResult match printString.
	view start
]

{ #category : 'actions' }
SkGameView >> watchInPicture: aResult titled: aString from: aNumber [
	"Show the fight of aResult, as it was after aNumber turns, in a panel over what I show. It waits there: a person steps it, runs it, or debugs the next turn."

	| view |
	view := self newReplayViewOf: aResult.
	view whenOverOffer: 'Again' do: [ self watchInPicture: aResult titled: aString from: aNumber ].
	self putInPicture: view titled: aString.
	view showTurn: aNumber
]

{ #category : 'actions' }
SkGameView >> watchReplayOf: aResult [
	"Watch the fight of aResult again as it was: its AIs do not run again, unless the person plays on from a turn."

	self show: (self newReplayViewOf: aResult) titled: aResult match printString offering: {
			('Again' -> [ self watchReplayOf: aResult ]).
			('Report' -> [ self showReportOfFight: aResult ]) }
]

{ #category : 'initialization' }
SkGameView >> whenBrowsingDo: aBlock [
	"Run aBlock with a class to show its code, instead of opening the system browser on it."

	browseAction := aBlock
]

{ #category : 'initialization' }
SkGameView >> whenOpeningWindowDo: aBlock [
	"Open each window I make with aBlock, which takes a TacWindow: by default it opens it. Tests give it a headless host first."

	opening := aBlock
]
