"
I am a match of the arena: a red team, a blue team and a map, with fog or without. In the battle, fighters belong to #red or #blue; I know which team plays which side. When both teams use a name, the blue one gets ' (blue)' after it.

Before round 1, the coaches of the teams choose who fights and where they start: drafted answers me with that done, and my draft (see SkMatchDraft). Drafted, each newBattle is a fresh start of the same fight. Not drafted yet, I draft first each time I am played.

The coaches and the AIs run in this image, each in a process of its own. With onRed:blue:, those of each team run on a machine of theirs, such as a TacPlayerVM. The fight is the same.

	(SkMatch red: SkTeam ironWall blue: SkTeam arcane on: SkArenaMap field) play
	(SkMatch red: SkTeam trio blue: SkTeam shadows on: SkArenaMap fen withFog: true) play
	((SkMatch red: SkTeam trio blue: SkTeam guild on: SkArenaMap field) onRed: aMachine blue: anotherMachine) play
"
Class {
	#name : 'SkMatch',
	#superclass : 'Object',
	#instVars : [
		'red',
		'blue',
		'map',
		'hasFog',
		'draft',
		'machines'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkMatch class >> red: aTeam blue: anotherTeam on: aMap [
	"A match without fog."

	^ self
		  red: aTeam
		  blue: anotherTeam
		  on: aMap
		  withFog: false
]

{ #category : 'instance creation' }
SkMatch class >> red: aTeam blue: anotherTeam on: aMap withFog: aBoolean [

	^ self new
		  setRed: aTeam
		  blue: anotherTeam
		  map: aMap
		  fog: aBoolean
]

{ #category : 'accessing' }
SkMatch class >> sideAgainst: aSide [
	"The other side: #blue for #red, #red for #blue."

	aSide = #red ifTrue: [ ^ #blue ].
	aSide = #blue ifTrue: [ ^ #red ].
	^ self error: 'A side is #red or #blue'
]

{ #category : 'accessing' }
SkMatch >> blue [

	^ blue
]

{ #category : 'checking' }
SkMatch >> checkTeamsAndMap [

	(red canFight and: [ blue canFight ]) ifFalse: [ ^ self error: 'Both teams must be able to fight' ].
	map canBeFoughtOn ifFalse: [ ^ self error: 'Nobody can fight on ' , map name ]
]

{ #category : 'drafting' }
SkMatch >> draft [
	"My draft, done, or nil when I am not drafted yet."

	^ draft
]

{ #category : 'drafting' }
SkMatch >> drafted [
	"Me with my draft done by the coaches of my teams, or as I am when it is done already."

	draft ifNotNil: [ ^ self ].
	^ self draftedAs: ((SkMatchDraft of: self)
			   run;
			   yourself)
]

{ #category : 'drafting' }
SkMatch >> draftedAs: aDraft [
	"Me with aDraft, which is done: a new draft of mine that a person took part in, for instance."

	aDraft isDone ifFalse: [ ^ self error: 'The draft is not done' ].
	^ self copy setDraft: aDraft
]

{ #category : 'accessing' }
SkMatch >> fighterNameOf: aCharacter on: aSide [
	"Names in a battle are unique: a blue character who has the name of a red one gets ' (blue)' after it, once more for as long as another character of the match has that name."

	| redNames taken name |
	redNames := red characters collect: [ :each | each name ].
	(aSide = #blue and: [ redNames includes: aCharacter name ]) ifFalse: [ ^ aCharacter name ].
	taken := redNames asSet.
	blue characters do: [ :each | taken add: each name ].
	blue characters do: [ :each |
			(redNames includes: each name) ifTrue: [
					name := each name.
					[ taken includes: name ] whileTrue: [ name := name , ' (blue)' ].
					taken add: name.
					each name = aCharacter name ifTrue: [ ^ name ] ] ].
	^ self error: aCharacter name , ' is not in the blue team'
]

{ #category : 'accessing' }
SkMatch >> hasFog [
	"Whether a team sees only what its fighters see, as far as my map's sight."

	^ hasFog
]

{ #category : 'testing' }
SkMatch >> involves: aTeam [

	^ red == aTeam or: [ blue == aTeam ]
]

{ #category : 'machines' }
SkMatch >> machineOf: aSide ifPresent: aBlock ifAbsent: anotherBlock [
	"The value of aBlock, given the machine where the code of the team of aSide runs, or the value of anotherBlock when it runs in this image."

	^ machines at: aSide ifPresent: aBlock ifAbsent: anotherBlock
]

{ #category : 'accessing' }
SkMatch >> map [

	^ map
]

{ #category : 'playing' }
SkMatch >> newBattle [
	"A fresh start of the match, its AIs on both sides."

	^ self newBattleWithPeopleOn: #(  )
]

{ #category : 'playing' }
SkMatch >> newBattleWith: aBlock [
	"A fresh start of the match, drafted first when it is not. aBlock answers the controller of each character, given with its side."

	| lineups fighters battle |
	self checkTeamsAndMap.
	draft ifNil: [ ^ self drafted newBattleWith: aBlock ].
	lineups := #( #red #blue ) collect: [ :side | side -> (draft lineupOf: side) ].
	fighters := OrderedCollection new.
	lineups do: [ :lineup |
			lineup value do: [ :each |
				fighters add: (each key fighterNamed: (self fighterNameOf: each key on: lineup key) team: lineup key at: each value copy) ] ].
	battle := SkBattle terrain: (map terrainWithFog: hasFog) fighters: fighters.
	lineups do: [ :lineup |
			lineup value do: [ :each |
				battle control: (self fighterNameOf: each key on: lineup key) with: (aBlock value: each key value: lineup key) ] ].
	^ battle
]

{ #category : 'playing' }
SkMatch >> newBattleWithAPersonFor: aSide [
	"A fresh start of the match, where a person plays the team of aSide."

	^ self newBattleWithPeopleOn: { aSide }
]

{ #category : 'playing' }
SkMatch >> newBattleWithPeopleOn: someSides [
	"A fresh start of the match. People play the teams on someSides, their AIs the others."

	| battle |
	battle := self newBattleWith: [ :character :side |
			          (someSides includes: side)
				          ifTrue: [ TacHumanController new ]
				          ifFalse: [ self newControllerOf: character on: side ] ].
	self startOnMachines.
	^ battle
]

{ #category : 'playing' }
SkMatch >> newControllerOf: aCharacter on: aSide [
	"What lets the AI of aCharacter play it, in this image or on its team's machine."

	^ self
		  machineOf: aSide
		  ifPresent: [ :machine | TacRemoteController ai: aCharacter aiClass name on: machine ]
		  ifAbsent: [ TacAIController ai: aCharacter aiClass ]
]

{ #category : 'drafting' }
SkMatch >> newDraft [
	"A draft of mine that nobody has decided anything in yet."

	^ SkMatchDraft of: self
]

{ #category : 'machines' }
SkMatch >> onRed: aMachine blue: anotherMachine [
	"Me, with the coach and the AIs of the red team on aMachine and those of the blue team on anotherMachine (see TacPlayerMachine). Each plays one match at a time."

	^ self copy setMachines: {
			  (#red -> aMachine).
			  (#blue -> anotherMachine) } asDictionary
]

{ #category : 'accessing' }
SkMatch >> opponentOf: aTeam [
	"The other team of the match."

	red == aTeam ifTrue: [ ^ blue ].
	blue == aTeam ifTrue: [ ^ red ].
	^ self error: ('{1} does not play in {2}' format: {
				   aTeam.
				   self })
]

{ #category : 'playing' }
SkMatch >> play [
	"Play a fresh start of the match to its end, without a view, drafted first when it is not. The result keeps the drafted match, and a record of the turns, to replay them."

	| record battle |
	draft ifNil: [ ^ self drafted play ].
	record := OrderedCollection new.
	battle := self newBattleWith: [ :character :side |
			          (self newControllerOf: character on: side)
				          recordingIn: record;
				          yourself ].
	self startOnMachines.
	battle play.
	^ SkMatchResult match: self battle: battle record: record asArray
]

{ #category : 'printing' }
SkMatch >> printOn: aStream [

	aStream
		print: red;
		nextPutAll: ' vs ';
		print: blue;
		nextPutAll: ' on ';
		print: map.
	hasFog ifTrue: [ aStream nextPutAll: ', in fog' ]
]

{ #category : 'accessing' }
SkMatch >> red [

	^ red
]

{ #category : 'playing' }
SkMatch >> replayOf: aRecord [
	"The fight that aRecord holds, to play it again, from any turn, and to branch off it. Each character's AI is the one its team gives it now, in this image, where it can be debugged. An empty record gives the match live from its start: (aMatch replayOf: #()) branchAt: 0. The match is drafted once, first, when it is not."

	draft ifNil: [ ^ self drafted replayOf: aRecord ].
	^ TacReplay
		  record: aRecord
		  starting: [ :controlling |
		  self newBattleWith: [ :character :side | controlling value: (TacAIController ai: character aiClass) ] ]
]

{ #category : 'initialization' }
SkMatch >> setDraft: aDraft [

	draft := aDraft
]

{ #category : 'initialization' }
SkMatch >> setMachines: aDictionary [

	machines := aDictionary
]

{ #category : 'initialization' }
SkMatch >> setRed: aTeam blue: anotherTeam map: aMap fog: aBoolean [

	red := aTeam.
	blue := anotherTeam.
	map := aMap.
	hasFog := aBoolean.
	machines := Dictionary new
]

{ #category : 'machines' }
SkMatch >> startOnMachines [
	"The code of the teams starts afresh there: a draft or a battle begins."

	machines do: [ :each | each startBattle ]
]

{ #category : 'accessing' }
SkMatch >> teamOn: aSide [
	"The team that plays #red or #blue."

	aSide = #red ifTrue: [ ^ red ].
	aSide = #blue ifTrue: [ ^ blue ].
	^ self error: 'A side is #red or #blue'
]
