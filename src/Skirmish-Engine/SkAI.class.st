"
I am the AI of a fighter: a player subclasses me and implements playTurn:.

	SkAI << #MyBrute
		package: 'MyTeam'

	MyBrute >> playTurn: aTurn
		| foe |
		foe := aTurn nearest: aTurn enemies.
		(aTurn canCast: 'Strike' on: foe) ifFalse: [ aTurn moveToward: foe ].
		[ aTurn canCast: 'Strike' on: foe ] whileTrue: [ aTurn cast: 'Strike' on: foe ]

Each fighter gets a new instance of its AI class when its battle starts. My instance variables are my memory from one turn to the next; keep names of fighters there, not fighters, since each turn brings a new copy of the battle.

I play in a process of my own, and the turn ends when I return, send endTurn, make an illegal action, signal an error, or think longer than the time a turn allows. Do not use Random, the clock or class variables: the same battle must give the same fight.
"
Class {
	#name : 'SkAI',
	#superclass : 'Object',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'accessing' }
SkAI class >> all [
	"Every AI class in the image that can play, sorted by name."

	^ (self allSubclasses reject: [ :each | each isAbstract ]) asArray sort: [ :a :b | a name <= b name ]
]

{ #category : 'testing' }
SkAI class >> isAbstract [

	^ self == SkAI
]

{ #category : 'writing AIs' }
SkAI class >> newAIIn: aPackageName [
	"Make a new AI class in the package named aPackageName, named MyAI1, MyAI2 and so on, whose playTurn: plays from a template for the player to change. Answer it."

	| index className aiClass |
	index := 1.
	[ self environment includesKey: (className := ('MyAI' , index printString) asSymbol) ] whileTrue: [ index := index + 1 ].
	aiClass := (self << className)
		           package: aPackageName;
		           install.
	aiClass comment:
		'My AI. playTurn: plays a turn through an SkTurn: see SkTurn for what it answers, and SkBruteAI, SkMageAI and SkHealerAI for examples.'.
	aiClass compile: self templateSource classified: 'playing'.
	^ aiClass
]

{ #category : 'accessing' }
SkAI class >> playingMethods [
	"The methods I play with: mine and those of my superclasses below SkAI, on both sides. Two answers are equal while none of them changed."

	^ (self withAllSuperclasses copyUpTo: SkAI) flatCollect: [ :each | each methods , each class methods ] as: Set
]

{ #category : 'writing AIs' }
SkAI class >> templateSource [
	"The playTurn: of a new AI: walk to the nearest enemy and hit it with every damaging spell, as often as the AP allow. In fog, with no enemy in sight, scout."

	^ String cr join:
		  #( 'playTurn: aTurn' '	"Walk to the nearest enemy, then hit it with each damaging spell while I can. Change me!"'
		     '' '	| foe |' '	aTurn enemies ifEmpty: [ ^ self scoutIn: aTurn ].' '	foe := aTurn nearest: aTurn enemies.'
		     '	aTurn moveToward: foe.' '	(aTurn spells select: [ :each | each isDamaging ]) do: [ :spell |'
		     '		[ aTurn canCast: spell name on: foe ] whileTrue: [ aTurn cast: spell name on: foe ] ]' )
]

{ #category : 'playing' }
SkAI >> playTurn: aTurn [
	"Play my fighter's turn through aTurn, an SkTurn. The turn ends when I return."

	self subclassResponsibility
]

{ #category : 'helping' }
SkAI >> scoutIn: aTurn [
	"Walk toward the nearest beacon my team does not hold, else toward the middle of the map: where to go when I see no enemy, as in fog."

	| goals terrain |
	goals := aTurn beaconsToTake.
	goals ifEmpty: [
			terrain := aTurn battle terrain.
			goals := { (terrain width + 1 // 2 @ (terrain height + 1 // 2)) } ].
	aTurn moveTowardCell: (goals detectMin: [ :each | aTurn distanceToCell: each ])
]
