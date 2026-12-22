"
I am the game: a window that shows the menu, a challenge, a tournament's results, or a battle under a bar with a Menu button.

	SkGameView open

The menu offers the arena (two teams, a map, and fog or not, to watch or play), a tournament of every team, the challenges, and the AIs: New AI makes one from a template and opens it in the system browser. I keep, while I am open, the choices made in the arena, the AI chosen for each fighter of each challenge, and the best verdict of each challenge.
"
Class {
	#name : 'SkGameView',
	#superclass : 'BlElement',
	#instVars : [
		'battleView',
		'bestVerdicts',
		'aiChoices',
		'arenaChoices',
		'browseAction',
		'newAIsPackage',
		'picture',
		'opening',
		'newTeamsClass',
		'job'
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
SkGameView >> aisOf: aChallenge [
	"The AI class of each fighter of the player in aChallenge, by fighter name, as chosen so far. They start as the challenge's own."

	^ aiChoices at: aChallenge name ifAbsentPut: [ aChallenge startingAIs ]
]

{ #category : 'accessing' }
SkGameView >> battleView [
	"The battle view I show, or nil while I show the menu."

	^ battleView
]

{ #category : 'actions' }
SkGameView >> chooseNextAIOf: aName in: aChallenge [
	"Give the fighter named aName the AI that comes after its own among every AI of the image."

	| ais all |
	ais := self aisOf: aChallenge.
	all := SkAI all.
	ais at: aName put: (all at: (all indexOf: (ais at: aName)) \\ all size + 1)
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

{ #category : 'building' }
SkGameView >> goalsLineOf: aChallenge [

	^ String streamContents: [ :stream |
			  stream nextPutAll: 'Goals: '.
			  aChallenge goals do: [ :each | stream print: each ] separatedBy: [ stream nextPutAll: ', ' ].
			  stream
				  nextPutAll: '. ';
				  nextPutAll: (self progressIn: aChallenge);
				  nextPut: $. ]
]

{ #category : 'jobs' }
SkGameView >> inUI: aBlock [
	"Run aBlock in the window's process, at its next frame."

	self enqueueTask: (BlTaskAction new action: aBlock)
]

{ #category : 'initialization' }
SkGameView >> initialize [

	super initialize.
	bestVerdicts := Dictionary new.
	aiChoices := Dictionary new.
	arenaChoices := Dictionary new.
	browseAction := [ :aClass | aClass browse ].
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
SkGameView >> judge: aBattle of: aChallenge [
	"The verdict of aBattle, as lines for the panel. I keep it when it meets as many goals as the best so far, or more."

	| verdict |
	verdict := aChallenge verdictOf: aBattle.
	(bestVerdicts at: aChallenge name ifAbsent: [ verdict ]) metCount <= verdict metCount ifTrue: [
		bestVerdicts at: aChallenge name put: verdict ].
	^ verdict lines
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

{ #category : 'actions' }
SkGameView >> newAI [
	"Make an AI from the template, open its code, and show the menu, which lists it."

	browseAction value: (SkAI newAIIn: newAIsPackage).
	self showMenu
]

{ #category : 'building' }
SkGameView >> newAIsSection [
	"New AI, which makes one and opens it; Browse, which opens the API; and the AIs in the image."

	^ self newSection: 'AIs' with: {
			  (self newRow: {
					   (TacButton label: 'New AI' do: [ self newAI ]).
					   (TacButton label: 'Browse the API' do: [ browseAction value: SkTurn ]) }).
			  (self newNote: 'In the image: ' , (', ' join: (SkAI all collect: [ :each | each name ]))) }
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
		  layout: (BlLinearLayout horizontal cellSpacing: 8);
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
SkGameView >> newChoiceOf: aKey as: aChoice among: someChoices [
	"A button showing aChoice; a click chooses the next of someChoices for aKey."

	^ TacButton label: aChoice name do: [
			  arenaChoices at: aKey put: (someChoices at: (someChoices indexOf: aChoice) \\ someChoices size + 1) name.
			  self showMenu ]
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
	"Buttons to choose the red team, the blue team and the map, each click showing the next choice, and to turn fog on or off; then Watch, Play red and Play blue."

	| hasFog match |
	hasFog := arenaChoices at: #fog ifAbsent: [ false ].
	match := SkMatch
		         red: (self chosen: #red among: someTeams else: 1)
		         blue: (self chosen: #blue among: someTeams else: (2 min: someTeams size))
		         on: (self chosen: #map among: someMaps else: 1)
		         withFog: hasFog.
	^ self newRow: {
			  (SkBattlePanel newLabel: 'Red').
			  (self newChoiceOf: #red as: match red among: someTeams).
			  (SkBattlePanel newLabel: 'Blue').
			  (self newChoiceOf: #blue as: match blue among: someTeams).
			  (SkBattlePanel newLabel: 'Map').
			  (self newChoiceOf: #map as: match map among: someMaps).
			  (TacButton
				   label: (hasFog
						    ifTrue: [ 'Fog: on' ]
						    ifFalse: [ 'Fog: off' ])
				   do: [
						   arenaChoices at: #fog put: hasFog not.
						   self showMenu ]).
			  (TacButton label: 'Watch' do: [ self watch: match ]).
			  (TacButton label: 'Play red' do: [ self play: #red in: match ]).
			  (TacButton label: 'Play blue' do: [ self play: #blue in: match ]) }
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
			  (self newTeamsSectionOf: teams).
			  (self newLadderSectionOf: teams maps: maps).
			  (self newTournamentSectionOf: teams maps: maps).
			  self newChallengesSection.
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

{ #category : 'building' }
SkGameView >> newScreen: someElements [
	"A screen of someElements, one under the other. It scrolls, as it may grow longer than the window."

	^ (BlElement new
		   layout: (BlLinearLayout vertical cellSpacing: 16);
		   padding: (BlInsets all: 40);
		   constraintsDo: [ :c |
				   c horizontal matchParent.
				   c vertical fitContent ];
		   addChildren: someElements;
		   yourself) asScrollableElement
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
SkGameView >> progressIn: aChallenge [
	"How far the player got in aChallenge, in one run: 'Not tried', 'Best: 1 of 2 goals', or 'Solved'."

	^ bestVerdicts
		  at: aChallenge name
		  ifPresent: [ :verdict |
				  verdict isComplete
					  ifTrue: [ 'Solved' ]
					  ifFalse: [ 'Best: ' , verdict printString ] ]
		  ifAbsent: [ 'Not tried' ]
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
	"Run aChallenge with the AIs as chosen, as Watch does. Once it ends, the panel shows its verdict, which I keep if it is the best so far and the fight is one run of the AIs' code: a fight during which their code changed, or that played on after it did, or whose turn was debugged, mixes two versions of it."

	| view ais code |
	ais := (self aisOf: aChallenge) copy.
	code := ais collect: [ :each | each playingMethods ].
	view := SkReplayView live: ((aChallenge replayWithAIs: ais of: #(  )) branchAt: 0).
	view whenOverShow: [ :battle |
			(view isOneRun and: [ code = (ais collect: [ :each | each playingMethods ]) ])
				ifTrue: [ self judge: battle of: aChallenge ]
				ifFalse: [ (aChallenge verdictOf: battle) lines , #( 'Not counted: the AIs changed during the fight.' ) ] ].
	self show: view titled: aChallenge name offering: {
			('Again' -> [ self run: aChallenge ]).
			('AIs' -> [ self tryChallenge: aChallenge ]) }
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
SkGameView >> show: aBattleView titled: aString offering: someOffers [
	"Show aBattleView under a bar with a Menu button, aString and a Pop out button, instead of what I show, and start it. Once its fight is over, it offers each of someOffers, as name -> block."

	battleView := aBattleView.
	someOffers do: [ :each | aBattleView whenOverOffer: each key do: each value ].
	aBattleView constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	self
		removeChildren;
		addChild: (self newBarWith: {
						 (SkBattlePanel newLabel: aString).
						 (TacButton quietLabel: 'Pop out' do: [ self popOut: aBattleView titled: aString ]) });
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
		addChild: ((SkTeamBuilder on: aDraft) asScrollableElement constraintsDo: [ :c |
						 c horizontal matchParent.
						 c vertical matchParent ])
]

{ #category : 'showing' }
SkGameView >> showMenu [
	"Show the menu. A job running stops."

	self stopJob.
	battleView := nil.
	self
		removeChildren;
		addChild: self newMenu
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

{ #category : 'actions' }
SkGameView >> tryChallenge: aChallenge [
	"Show aChallenge: its briefing, its goals, how far the player got, and for each fighter of the player's team a button showing its AI, which a click changes to the next AI, and Browse. The bar offers to run the challenge with these AIs."

	| ais |
	ais := self aisOf: aChallenge.
	battleView := nil.
	self
		removeChildren;
		addChild: (self newBarWith: { (TacButton label: 'Run' do: [ self run: aChallenge ]) });
		addChild: (self newScreen: {
						 (self newTitle: aChallenge name).
						 (SkBattlePanel newLabel: aChallenge briefing).
						 (self newNote: (self goalsLineOf: aChallenge)) } , (aChallenge fighters collect: [ :each |
									  self newRow: {
												  ((SkBattlePanel newLabel: ('{1} ({2})' format: {
																	     each name.
																	     each team })) constraintsDo: [ :c | c horizontal exact: 120 ]).
												  (TacButton label: (ais at: each name) name do: [
															   self chooseNextAIOf: each name in: aChallenge.
															   self tryChallenge: aChallenge ]).
												  (TacButton label: 'Browse' do: [ browseAction value: (ais at: each name) ]) } ]))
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
