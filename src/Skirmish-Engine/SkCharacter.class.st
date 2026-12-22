"
I am a character of a team: a name, the name of a kit (its class), a build within that kit, and the class of the AI that plays me. I keep only my kit's name, so that the arena always uses the game's own kit.

	SkCharacter named: 'Kara' kit: SkKit warrior ai: SkBruteAI.
	SkCharacter
		named: 'Kara'
		kit: SkKit warrior
		build: (SkBuild spells: #( 'Strike' 'Crush' 'Charge' ) attributes: { #power -> 2. #agility -> 2 })
		ai: SkBruteAI
"
Class {
	#name : 'SkCharacter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'aiClass',
		'kitName',
		'build'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkCharacter class >> named: aName kit: aKit ai: anAIClass [
	"A character with its kit's standard build. Only the kit's name is kept."

	^ self new
		  setName: aName
		  kitName: aKit name
		  build: nil
		  aiClass: anAIClass
]

{ #category : 'instance creation' }
SkCharacter class >> named: aName kit: aKit build: aBuild ai: anAIClass [
	"Only the kit's name is kept, and a new build made from aBuild's choices, which follows SkBuild's own rules. Whether those choices follow the rules of builds, problems says."

	aBuild class == SkBuild ifFalse: [ ^ self error: 'A character''s build is an SkBuild' ].
	^ self new
		  setName: aName
		  kitName: aKit name
		  build: (SkBuild spells: aBuild spellNames attributes: aBuild attributes)
		  aiClass: anAIClass
]

{ #category : 'accessing' }
SkCharacter >> aiClass [

	^ aiClass
]

{ #category : 'accessing' }
SkCharacter >> build [
	"My build, or my kit's standard build when my player chose none."

	^ build ifNil: [ self kit standardBuild ]
]

{ #category : 'checking' }
SkCharacter >> buildProblemsFor: aKit into: problems [

	problems addAll: ((self build problemsFor: aKit) collect: [ :each |
				 '{1}''s build is wrong: {2}' format: {
						 name.
						 each } ])
]

{ #category : 'copying' }
SkCharacter >> copyPlayedBy: anAIClassOrNil [
	"A character like me played by anAIClassOrNil, that shares nothing that changes with me."

	^ self class new
		  setName: name copy
		  kitName: kitName copy
		  build: (build ifNotNil: [ SkBuild spells: build spellNames attributes: build attributes ])
		  aiClass: anAIClassOrNil
]

{ #category : 'printing' }
SkCharacter >> description [
	"My kit, my build and my AI, for a person to read."

	^ '{1}, {2} ({3}), played by {4}' format: {
			  name.
			  kitName.
			  self build printString.
			  aiClass printString }
]

{ #category : 'fighting' }
SkCharacter >> fighterNamed: aName team: aSide at: aCell [
	"A new fighter for me in a battle, as my kit and my build make it."

	^ self kit
		  fighterNamed: aName
		  team: aSide
		  at: aCell
		  build: self build
]

{ #category : 'checking' }
SkCharacter >> hasAI [
	"Whether the class of my AI can play: it is one of the AIs of the image, not removed since."

	^ SkAI all includes: aiClass
]

{ #category : 'accessing' }
SkCharacter >> kit [
	"The game's kit of my kit's name."

	^ SkKit named: kitName ifNone: [ self error: ('There is no kit named {1}' format: { kitName }) ]
]

{ #category : 'accessing' }
SkCharacter >> kitName [

	^ kitName
]

{ #category : 'accessing' }
SkCharacter >> name [

	^ name
]

{ #category : 'checking' }
SkCharacter >> noAIProblem [

	^ '{1} has no AI: {2} is no class of AI' format: {
			  name.
			  aiClass printString }
]

{ #category : 'printing' }
SkCharacter >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ', ';
		nextPutAll: kitName asString;
		nextPutAll: ', played by ';
		print: aiClass
]

{ #category : 'checking' }
SkCharacter >> problems [
	"What keeps me from fighting, for a person to read."

	| problems |
	problems := OrderedCollection new.
	(name isString and: [ name isNotEmpty ]) ifFalse: [ ^ { 'A character has no name' } ].
	SkKit named: kitName ifFound: [ :kit | self buildProblemsFor: kit into: problems ] ifNone: [
			problems add: ('{1} has no kit: there is no kit named {2}' format: {
						 name.
						 kitName }) ].
	self hasAI ifFalse: [ problems add: self noAIProblem ].
	^ problems asArray
]

{ #category : 'initialization' }
SkCharacter >> setName: aName kitName: aKitName build: aBuild aiClass: anAIClass [

	name := aName.
	kitName := aKitName.
	build := aBuild.
	aiClass := anAIClass
]

{ #category : 'copying' }
SkCharacter >> withoutAI [
	"What the other team may know of me: my name, my kit and my build."

	^ self copyPlayedBy: nil
]
