"
I am the draft of a match as one side's coach may see it (see SkCoach). I am data, a copy: changing me changes nothing in the match.

- The match: side, #red or #blue; mapName, terrain and hasFog.
- The teams: allies and enemies, every character of each team, with its kit and its build. Only the allies have their AI. banned, those of both teams who were banned.
- The picks: picks and enemyPicks so far, in their order; choices and enemyChoices, the characters each side can still pick.
- The places: startCells, the cells my fighters may start on; mapStarts, the three of them the map gives; enemyStartCells and enemyMapStarts, the same for the enemies.
- A trial: battleOf:against:playedBy: answers a battle between some of my allies and some enemies, for a coach to play and to judge (see SkTrialCoach).
"
Class {
	#name : 'SkDraftSheet',
	#superclass : 'Object',
	#instVars : [
		'side',
		'mapName',
		'terrain',
		'hasFog',
		'allies',
		'enemies',
		'banned',
		'picks',
		'enemyPicks',
		'mapStarts',
		'startCells',
		'enemyStartCells',
		'enemyMapStarts'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'reading' }
SkDraftSheet >> allies [
	"Every character of my team, in its order."

	^ allies
]

{ #category : 'reading' }
SkDraftSheet >> banned [
	"The characters banned so far, of both teams. No side sees the other's ban before it has made its own."

	^ banned
]

{ #category : 'trying' }
SkDraftSheet >> battleOf: someAllies against: someEnemies playedBy: anAIClass [
	"A battle on my map between some of my allies, played by their own AIs, and some enemies, whose AIs I do not know: anAIClass plays them. Each side stands on the start cells the map gives, in order. Send it play, then ask it who won."

	| fighters controllers battle |
	fighters := OrderedCollection new.
	controllers := OrderedCollection new.
	(side = #red
		 ifTrue: [ #( #allies #enemies ) ]
		 ifFalse: [ #( #enemies #allies ) ]) do: [ :each |
			| isAllied team starts |
			isAllied := each = #allies.
			team := isAllied
				        ifTrue: [ side ]
				        ifFalse: [ SkMatch sideAgainst: side ].
			starts := isAllied
				          ifTrue: [ mapStarts ]
				          ifFalse: [ enemyMapStarts ].
			(isAllied
				 ifTrue: [ someAllies ]
				 ifFalse: [ someEnemies ]) withIndexDo: [ :character :index |
					| name |
					name := '{1}, {2}' format: {
							        character name.
							        team }.
					fighters add: (character fighterNamed: name team: team at: (starts at: index)).
					controllers add: name -> (isAllied
							 ifTrue: [ character aiClass ]
							 ifFalse: [ anAIClass ]) ] ].
	battle := SkBattle terrain: terrain fighters: fighters.
	controllers do: [ :each | battle control: each key with: (TacAIController ai: each value) ].
	^ battle
]

{ #category : 'reading' }
SkDraftSheet >> choices [
	"The characters of my team I can still pick, in its order."

	^ allies reject: [ :each | (picks includes: each) or: [ banned includes: each ] ]
]

{ #category : 'reading' }
SkDraftSheet >> enemies [
	"Every character of the other team, in its order."

	^ enemies
]

{ #category : 'reading' }
SkDraftSheet >> enemyChoices [
	"The characters the other team can still pick, in its order."

	^ enemies reject: [ :each | (enemyPicks includes: each) or: [ banned includes: each ] ]
]

{ #category : 'reading' }
SkDraftSheet >> enemyMapStarts [
	"The three start cells the map gives the enemies."

	^ enemyMapStarts
]

{ #category : 'reading' }
SkDraftSheet >> enemyPicks [
	"The characters the other team picked so far, in their order."

	^ enemyPicks
]

{ #category : 'reading' }
SkDraftSheet >> enemyStartCells [
	"The cells the enemies may start on."

	^ enemyStartCells
]

{ #category : 'reading' }
SkDraftSheet >> hasFog [

	^ hasFog
]

{ #category : 'reading' }
SkDraftSheet >> mapName [

	^ mapName
]

{ #category : 'reading' }
SkDraftSheet >> mapStarts [
	"The three start cells the map gives my side."

	^ mapStarts
]

{ #category : 'reading' }
SkDraftSheet >> picks [
	"The characters I picked so far, in their order."

	^ picks
]

{ #category : 'printing' }
SkDraftSheet >> printOn: aStream [

	aStream
		nextPutAll: 'Draft of ';
		nextPutAll: side;
		nextPutAll: ' on ';
		nextPutAll: mapName
]

{ #category : 'initialization' }
SkDraftSheet >> setAllies: someCharacters enemies: otherCharacters banned: bannedCharacters [

	allies := someCharacters.
	enemies := otherCharacters.
	banned := bannedCharacters
]

{ #category : 'initialization' }
SkDraftSheet >> setPicks: someCharacters enemyPicks: otherCharacters [

	picks := someCharacters.
	enemyPicks := otherCharacters
]

{ #category : 'initialization' }
SkDraftSheet >> setSide: aSide map: aMap fog: aBoolean [
	"The terrain is a new one, and the cells are copies: a coach that changes them changes only mine."

	| other |
	other := SkMatch sideAgainst: aSide.
	side := aSide.
	mapName := aMap name copy.
	hasFog := aBoolean.
	terrain := aMap terrainWithFog: aBoolean.
	mapStarts := (aMap startsOf: aSide) collect: [ :each | each copy ].
	enemyMapStarts := (aMap startsOf: other) collect: [ :each | each copy ].
	startCells := aMap zoneOf: aSide.
	enemyStartCells := aMap zoneOf: other
]

{ #category : 'reading' }
SkDraftSheet >> side [
	"#red or #blue. Red picks first, blue last."

	^ side
]

{ #category : 'reading' }
SkDraftSheet >> startCells [
	"The cells my fighters may start on: those the map gives, and the cells next to them where one can stand unharmed, in reading order."

	^ startCells
]

{ #category : 'reading' }
SkDraftSheet >> terrain [
	"The map's terrain: its heights, its water, its grounds, its beacons."

	^ terrain
]
