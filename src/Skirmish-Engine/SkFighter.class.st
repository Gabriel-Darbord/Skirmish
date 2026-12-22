"
I am a fighter: my stats, my current HP, AP and MP, my cell and my facing, and my spells.

Set me up before the battle starts. Once a battle holds me, I am read-only: only the battle changes me, through the messages of my battle protocol, while it performs an action. A fighter can be in one battle only.

	(SkFighter named: 'Ann' team: #red)
		maxHp: 12; maxAp: 6; maxMp: 3;
		initiative: 10;
		position: 1@1;
		addSpell: (SkSpell named: 'Strike' cost: 3 range: 1 to: 1 damage: 4);
		yourself

My facing is #north, #east, #south or #west. A spell with a backstab hurts me more from behind. Without one before the battle, I start it looking toward the nearest enemy. The battle, not I, knows who controls me.
"
Class {
	#name : 'SkFighter',
	#superclass : 'Object',
	#instVars : [
		'name',
		'team',
		'maxHp',
		'hp',
		'maxAp',
		'ap',
		'maxMp',
		'mp',
		'position',
		'facing',
		'initiative',
		'spells',
		'kind',
		'statuses'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkFighter class >> named: aString team: aTeam [

	^ self new setName: aString team: aTeam
]

{ #category : 'setting up' }
SkFighter >> addSpell: aSpell [

	spells add: aSpell
]

{ #category : 'accessing' }
SkFighter >> amountOf: aKind [
	"The amount of my status of aKind, 0 when I have none."

	^ (self statusOf: aKind ifNone: [ ^ 0 ]) amount
]

{ #category : 'accessing' }
SkFighter >> ap [

	^ ap
]

{ #category : 'battle' }
SkFighter >> drop: aKind [

	statuses := statuses reject: [ :each | each kind = aKind ].
	statuses beReadOnlyObject
]

{ #category : 'accessing' }
SkFighter >> facing [

	^ facing
]

{ #category : 'setting up' }
SkFighter >> facing: aDirection [

	facing := aDirection
]

{ #category : 'battle' }
SkFighter >> gainHp: aNumber [
	"Answer the HP actually gained: never more than I lack."

	| gained |
	gained := aNumber min: maxHp - hp.
	hp := hp + gained.
	^ gained
]

{ #category : 'battle' }
SkFighter >> gainMp: aNumber [
	"Gain aNumber MP, or lose them when it is below 0, down to 0."

	mp := mp + aNumber max: 0
]

{ #category : 'battle' }
SkFighter >> give: aStatus [
	"Take aStatus, in place of my status of its kind if I have one."

	statuses := ((statuses reject: [ :each | each kind = aStatus kind ]) copyWith: aStatus) sorted: [ :a :b |
		            (SkStatus kinds indexOf: a kind) < (SkStatus kinds indexOf: b kind) ].
	statuses beReadOnlyObject
]

{ #category : 'testing' }
SkFighter >> has: aKind [

	^ statuses anySatisfy: [ :each | each kind = aKind ]
]

{ #category : 'comparing' }
SkFighter >> hasTheStateOf: aFighter [
	"Whether aFighter is the same fighter as I am, at the same point of a battle."

	^ name = aFighter name and: [
			  team = aFighter team and: [
					  hp = aFighter hp and: [
							  ap = aFighter ap and: [
								  mp = aFighter mp and: [
									  position = aFighter position and: [ facing = aFighter facing and: [ statuses = aFighter statuses ] ] ] ] ] ] ]
]

{ #category : 'accessing' }
SkFighter >> hp [

	^ hp
]

{ #category : 'initialization' }
SkFighter >> initialize [

	super initialize.
	self
		maxHp: 10;
		maxAp: 6;
		maxMp: 3.
	initiative := 0.
	position := 1 @ 1.
	kind := 'Fighter'.
	spells := OrderedCollection new.
	statuses := #(  )
]

{ #category : 'accessing' }
SkFighter >> initiative [

	^ initiative
]

{ #category : 'setting up' }
SkFighter >> initiative: aNumber [

	initiative := aNumber
]

{ #category : 'testing' }
SkFighter >> isAlive [

	^ hp > 0
]

{ #category : 'testing' }
SkFighter >> isEnemyOf: aFighter [

	^ team ~= aFighter team
]

{ #category : 'testing' }
SkFighter >> isHurt [
	"I lack some HP."

	^ hp < maxHp
]

{ #category : 'accessing' }
SkFighter >> kind [
	"The name of my class, for a view to draw me: 'Fighter' when I was made by hand, not from a kit."

	^ kind
]

{ #category : 'initialization' }
SkFighter >> kind: aString [

	kind := aString
]

{ #category : 'battle' }
SkFighter >> leapTo: aCell facing: aDirection [
	"I jumped: no MP spent."

	position := aCell.
	facing := aDirection
]

{ #category : 'battle' }
SkFighter >> loseHp: aNumber [
	"Answer the HP actually lost."

	| lost |
	lost := aNumber min: hp.
	hp := hp - lost.
	^ lost
]

{ #category : 'accessing' }
SkFighter >> maxAp [

	^ maxAp
]

{ #category : 'setting up' }
SkFighter >> maxAp: aNumber [

	maxAp := aNumber.
	ap := aNumber
]

{ #category : 'accessing' }
SkFighter >> maxHp [

	^ maxHp
]

{ #category : 'setting up' }
SkFighter >> maxHp: aNumber [

	maxHp := aNumber.
	hp := aNumber
]

{ #category : 'accessing' }
SkFighter >> maxMp [

	^ maxMp
]

{ #category : 'setting up' }
SkFighter >> maxMp: aNumber [

	maxMp := aNumber.
	mp := aNumber
]

{ #category : 'accessing' }
SkFighter >> mp [

	^ mp
]

{ #category : 'accessing' }
SkFighter >> name [

	^ name
]

{ #category : 'accessing' }
SkFighter >> nextMp [
	"The MP I get as my next turn starts: as many as haste, slow and rooted allow."

	(self has: #rooted) ifTrue: [ ^ 0 ].
	^ maxMp + (self amountOf: #haste) - (self amountOf: #slow) max: 0
]

{ #category : 'battle' }
SkFighter >> placeAt: aCell [
	"A spell moved me: no MP spent, and I still face the same way."

	position := aCell
]

{ #category : 'accessing' }
SkFighter >> position [

	^ position
]

{ #category : 'setting up' }
SkFighter >> position: aCell [

	position := aCell
]

{ #category : 'copying' }
SkFighter >> postCopy [
	"A copy is outside any battle: it can go into one, and changing it changes nothing in mine."

	super postCopy.
	position := position copy.
	spells := spells copy
]

{ #category : 'printing' }
SkFighter >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		nextPutAll: team;
		nextPutAll: ', ';
		print: hp;
		nextPutAll: ' HP at ';
		print: position;
		nextPut: $)
]

{ #category : 'battle' }
SkFighter >> refill [
	"Get all my AP back, and my MP as my statuses allow."

	ap := maxAp.
	mp := self nextMp
]

{ #category : 'initialization' }
SkFighter >> setName: aString team: aTeam [

	name := aString.
	team := aTeam
]

{ #category : 'accessing' }
SkFighter >> spellNamed: aString ifNone: aBlock [

	^ spells detect: [ :each | each name = aString ] ifNone: aBlock
]

{ #category : 'accessing' }
SkFighter >> spells [

	^ spells
]

{ #category : 'battle' }
SkFighter >> spend: aSpell facing: aDirection [

	ap := ap - aSpell cost.
	facing := aDirection
]

{ #category : 'accessing' }
SkFighter >> statusOf: aKind ifNone: aBlock [

	^ statuses detect: [ :each | each kind = aKind ] ifNone: aBlock
]

{ #category : 'accessing' }
SkFighter >> statuses [
	"My statuses, one of each kind at most, in the order SkStatus class>>kinds gives."

	^ statuses
]

{ #category : 'battle' }
SkFighter >> stepTo: aCell facing: aDirection [

	mp := mp - 1.
	position := aCell.
	facing := aDirection
]

{ #category : 'accessing' }
SkFighter >> team [

	^ team
]
