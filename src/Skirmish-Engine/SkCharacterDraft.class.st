"
I am a character as the team builder edits it: a name, a kit, the spells picked, the points of each attribute and an AI. Unlike an SkCharacter, I change: each choice of the builder changes me, within the rules of builds. character answers the SkCharacter I make now.

A new kit comes with its standard build. I pick at most the spells a build has, and spend at most the points a build has, as many in each attribute as a build allows. A build that broke these rules before I was made from it stays broken until it is mended: problems, from SkCharacter, says how.
"
Class {
	#name : 'SkCharacterDraft',
	#superclass : 'Object',
	#instVars : [
		'name',
		'kitName',
		'spellNames',
		'points',
		'aiClass'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'accessing' }
SkCharacterDraft class >> defaultAI [
	"The AI of a new character."

	^ SkTacticianAI
]

{ #category : 'instance creation' }
SkCharacterDraft class >> named: aName kit: aKit ai: anAIClass [
	"A character of aKit, with its standard build."

	^ self new setName: aName kit: aKit ai: anAIClass
]

{ #category : 'instance creation' }
SkCharacterDraft class >> of: aCharacter [
	"A draft of aCharacter. A name that is no string gives an empty one. A kit unknown to the game gives the first kit, with its standard build; a spell the kit lacks is left out. An AI that cannot play gives the default AI."

	| characterName ai |
	characterName := aCharacter name isString
		                 ifTrue: [ aCharacter name ]
		                 ifFalse: [ '' ].
	ai := (SkAI all includes: aCharacter aiClass)
		      ifTrue: [ aCharacter aiClass ]
		      ifFalse: [ self defaultAI ].
	^ SkKit
		  named: aCharacter kitName
		  ifFound: [ :kit | (self named: characterName kit: kit ai: ai) takeBuild: aCharacter build ]
		  ifNone: [ self named: characterName kit: SkKit all first ai: ai ]
]

{ #category : 'accessing' }
SkCharacterDraft >> aiClass [

	^ aiClass
]

{ #category : 'accessing' }
SkCharacterDraft >> build [

	^ SkBuild
		  spells: self spellNames
		  attributes:
		  (SkBuild attributeNames select: [ :each | (self pointsIn: each) ~= 0 ] thenCollect: [ :each | each -> (self pointsIn: each) ])
]

{ #category : 'testing' }
SkCharacterDraft >> canLower: anAttribute [

	^ (self pointsIn: anAttribute) > 0
]

{ #category : 'testing' }
SkCharacterDraft >> canPick: aSpellName [
	"Whether I could pick the spell named aSpellName now: my kit has it, and I picked it or have room for one more."

	^ (self kit spells anySatisfy: [ :each | each name = aSpellName ]) and: [
		  (self picks: aSpellName) or: [ spellNames size < SkBuild spellsPerCharacter ] ]
]

{ #category : 'testing' }
SkCharacterDraft >> canRaise: anAttribute [

	^ self pointsLeft > 0 and: [ (self pointsIn: anAttribute) < SkBuild maxPointsPerAttribute ]
]

{ #category : 'accessing' }
SkCharacterDraft >> character [
	"The character I make now."

	^ SkCharacter
		  named: name
		  kit: self kit
		  build: self build
		  ai: aiClass
]

{ #category : 'accessing' }
SkCharacterDraft >> fighter [
	"A fighter as my kit and my build make it, to see its hit points, its initiative and its spells. It is in no battle."

	^ self kit
		  fighterNamed: name
		  team: nil
		  at: 0 @ 0
		  build: self build
]

{ #category : 'accessing' }
SkCharacterDraft >> kit [
	"My kit. If the game lost it since I took it, its first kit."

	^ SkKit named: kitName ifFound: [ :each | each ] ifNone: [ SkKit all first ]
]

{ #category : 'accessing' }
SkCharacterDraft >> kitName [

	^ kitName
]

{ #category : 'editing' }
SkCharacterDraft >> lower: anAttribute [
	"Take back a point from anAttribute, if it has one."

	(self canLower: anAttribute) ifTrue: [ points at: anAttribute put: (self pointsIn: anAttribute) - 1 ]
]

{ #category : 'accessing' }
SkCharacterDraft >> name [

	^ name
]

{ #category : 'editing' }
SkCharacterDraft >> name: aString [

	name := aString
]

{ #category : 'editing' }
SkCharacterDraft >> nextAI [
	"Take the AI after mine among every AI of the image."

	| all |
	all := SkAI all.
	aiClass := all at: (all indexOf: aiClass) \\ all size + 1
]

{ #category : 'editing' }
SkCharacterDraft >> nextKit [
	"Become a character of the kit after mine, with its standard build."

	| kits |
	kits := SkKit all.
	self takeKit: (kits at: (kits findFirst: [ :each | each name = kitName ]) \\ kits size + 1)
]

{ #category : 'testing' }
SkCharacterDraft >> picks: aSpellName [

	^ spellNames includes: aSpellName
]

{ #category : 'accessing' }
SkCharacterDraft >> pointsIn: anAttribute [

	^ points at: anAttribute ifAbsent: [ 0 ]
]

{ #category : 'accessing' }
SkCharacterDraft >> pointsLeft [

	^ SkBuild points - (points inject: 0 into: [ :sum :each | sum + each ])
]

{ #category : 'printing' }
SkCharacterDraft >> printOn: aStream [

	super printOn: aStream.
	aStream nextPutAll: ' of '.
	self character printOn: aStream
]

{ #category : 'editing' }
SkCharacterDraft >> raise: anAttribute [
	"Spend a point in anAttribute, if I can."

	(self canRaise: anAttribute) ifTrue: [ points at: anAttribute put: (self pointsIn: anAttribute) + 1 ]
]

{ #category : 'initialization' }
SkCharacterDraft >> setName: aName kit: aKit ai: anAIClass [

	name := aName.
	aiClass := anAIClass.
	self takeKit: aKit
]

{ #category : 'accessing' }
SkCharacterDraft >> source [
	"The code that makes the character I make now, as a player would write it."

	^ '(SkCharacter named: {1} kit: SkKit {2} build: (SkBuild spells: {3} attributes: \{ {4} \}) ai: {5})' format: {
			  name printString.
			  self kit name asLowercase.
			  self spellNames printString.
			  ('. ' join: (self build attributes collect: [ :each | each key printString , ' -> ' , each value printString ])).
			  aiClass name }
]

{ #category : 'accessing' }
SkCharacterDraft >> spellNames [
	"The names of the spells I picked, in the order I picked them."

	^ spellNames asArray
]

{ #category : 'editing' }
SkCharacterDraft >> takeBuild: aBuild [
	"Take the choices of aBuild, but for the spells my kit lacks and those named twice."

	| kit |
	kit := self kit.
	spellNames := OrderedCollection new.
	aBuild spellNames do: [ :each |
		((kit spells anySatisfy: [ :spell | spell name = each ]) and: [ (spellNames includes: each) not ]) ifTrue: [
			spellNames add: each ] ].
	points := Dictionary new.
	SkBuild attributeNames do: [ :each | points at: each put: (aBuild pointsIn: each) ]
]

{ #category : 'editing' }
SkCharacterDraft >> takeKit: aKit [
	"Become a character of aKit, with its standard build."

	kitName := aKit name.
	self takeBuild: aKit standardBuild
]

{ #category : 'editing' }
SkCharacterDraft >> toggle: aSpellName [
	"Drop the spell named aSpellName if I picked it, else pick it if I can."

	(self picks: aSpellName) ifTrue: [
			spellNames remove: aSpellName.
			^ self ].
	(self canPick: aSpellName) ifTrue: [ spellNames add: aSpellName ]
]
