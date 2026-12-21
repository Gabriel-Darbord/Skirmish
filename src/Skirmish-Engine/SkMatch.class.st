"
I am a match of the arena: a red team, a blue team and a map, with fog or without. Each newBattle is a fresh start, and the same match always gives the same fight. In the battle, fighters belong to #red or #blue; I know which team plays which side. When both teams use a name, the blue one gets ' (blue)' after it.

	(SkMatch red: SkTeam ironWall blue: SkTeam arcane on: SkArenaMap field) play
	(SkMatch red: SkTeam trio blue: SkTeam shadows on: SkArenaMap fen withFog: true) play
"
Class {
	#name : 'SkMatch',
	#superclass : 'Object',
	#instVars : [
		'red',
		'blue',
		'map',
		'hasFog'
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
SkMatch >> blue [

	^ blue
]

{ #category : 'accessing' }
SkMatch >> fighterNameOf: aCharacter on: aSide [
	"Names in a battle are unique: a blue character who has the name of a red one gets ' (blue)' after it."

	(aSide = #blue and: [ red characters anySatisfy: [ :each | each name = aCharacter name ] ]) ifTrue: [
		^ aCharacter name , ' (blue)' ].
	^ aCharacter name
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
	"A fresh start of the match. aBlock answers the controller of each character, given with its side."

	| fighters battle |
	(red canFight and: [ blue canFight ]) ifFalse: [ ^ self error: 'Both teams must be able to fight' ].
	map canBeFoughtOn ifFalse: [ ^ self error: 'Nobody can fight on ' , map name ].
	fighters := OrderedCollection new.
	#( #red #blue ) do: [ :side |
			(self teamOn: side) characters withIndexDo: [ :each :index |
				fighters add: (each fighterNamed: (self fighterNameOf: each on: side) team: side at: ((map startsOf: side) at: index)) ] ].
	battle := SkBattle terrain: (map terrainWithFog: hasFog) fighters: fighters.
	#( #red #blue ) do: [ :side |
			(self teamOn: side) characters do: [ :each |
				battle control: (self fighterNameOf: each on: side) with: (aBlock value: each value: side) ] ].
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

	^ self newBattleWith: [ :character :side |
			  (someSides includes: side)
				  ifTrue: [ TacHumanController new ]
				  ifFalse: [ TacAIController ai: character aiClass ] ]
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
	"Play a fresh start of the match to its end, without a view. The result keeps a record of the turns, to replay them."

	| record battle |
	record := OrderedCollection new.
	battle := self newBattleWith: [ :character :side |
			          (TacAIController ai: character aiClass)
				          recordingIn: record;
				          yourself ].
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
	"The fight that aRecord holds, to play it again, from any turn, and to branch off it. Each character's AI is the one its team gives it now. An empty record gives the match live from its start: (aMatch replayOf: #()) branchAt: 0."

	^ TacReplay
		  record: aRecord
		  starting: [ :controlling |
		  self newBattleWith: [ :character :side | controlling value: (TacAIController ai: character aiClass) ] ]
]

{ #category : 'initialization' }
SkMatch >> setRed: aTeam blue: anotherTeam map: aMap fog: aBoolean [

	red := aTeam.
	blue := anotherTeam.
	map := aMap.
	hasFog := aBoolean
]

{ #category : 'accessing' }
SkMatch >> teamOn: aSide [
	"The team that plays #red or #blue."

	aSide = #red ifTrue: [ ^ red ].
	aSide = #blue ifTrue: [ ^ blue ].
	^ self error: 'A side is #red or #blue'
]
