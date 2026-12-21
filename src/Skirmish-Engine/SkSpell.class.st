"
I am a spell: my name, my cost in AP, my range, my area, and what I do: damage or heal the fighters I hit, by a number of HP, push or pull the fighter I hit, or make my caster leap.

My range is a minimum and a maximum number of cells counted along the grid. A range from 0 lets a fighter target its own cell. The battle also asks for a clear line of sight to the target cell.

My area is 0 when I hit the target cell alone. With an area of 1, I also hit every cell 1 step from it, and so on, whoever stands there, allies and caster included. A spell with an area neither pushes nor pulls. I have no randomness yet.

I never change: withArea:, withPush: and the like answer a new spell.

	SkSpell named: 'Strike' cost: 3 range: 1 to: 1 damage: 4.
	SkSpell named: 'Mend' cost: 3 range: 0 to: 3 heal: 4.
	(SkSpell named: 'Fireball' cost: 4 range: 2 to: 4 damage: 3) withArea: 1.
	(SkSpell named: 'Shove' cost: 2 range: 1 to: 1 damage: 2) withPush: 2.
	(SkSpell named: 'Rescue' cost: 3 range: 2 to: 4 damage: 0) withPull: 2.
	SkSpell leapNamed: 'Charge' cost: 3 range: 2 to: 3
"
Class {
	#name : 'SkSpell',
	#superclass : 'Object',
	#instVars : [
		'name',
		'cost',
		'minRange',
		'maxRange',
		'damage',
		'heal',
		'area',
		'push',
		'leaps',
		'status',
		'ground',
		'backstab'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkSpell class >> leapNamed: aString cost: anAp range: aMin to: aMax [
	"A spell that makes its caster jump to the target cell, which must be free and where one can stand. A leap goes 1 cell or more."

	aMin >= 1 ifFalse: [ self error: 'A leap goes 1 cell or more' ].
	^ (self
		   named: aString
		   cost: anAp
		   range: aMin
		   to: aMax
		   damage: 0
		   heal: 0) copy
		  setLeaps;
		  beReadOnlyObject;
		  yourself
]

{ #category : 'instance creation' }
SkSpell class >> named: aString cost: anAp range: aMin to: aMax damage: aNumber [
	"A spell that takes aNumber HP from the fighter on the target cell."

	^ self
		  named: aString
		  cost: anAp
		  range: aMin
		  to: aMax
		  damage: aNumber
		  heal: 0
]

{ #category : 'private' }
SkSpell class >> named: aString cost: anAp range: aMin to: aMax damage: aDamage heal: aHeal [
	"A spell never changes once made, so fighters and battles can share it."

	({
		 anAp.
		 aMin.
		 aMax.
		 aDamage.
		 aHeal } allSatisfy: [ :each | each isInteger and: [ each >= 0 ] ]) ifFalse: [
		self error: 'A spell''s cost, range, damage and healing are whole numbers, 0 or more' ].
	aMin <= aMax ifFalse: [ self error: 'A spell''s minimum range is above its maximum' ].
	^ (self new
		   setName: aString
		   cost: anAp
		   range: aMin
		   to: aMax
		   damage: aDamage
		   heal: aHeal)
		  beReadOnlyObject;
		  yourself
]

{ #category : 'instance creation' }
SkSpell class >> named: aString cost: anAp range: aMin to: aMax heal: aNumber [
	"A spell that gives aNumber HP back to the fighter on the target cell, never above its maximum. It heals 1 HP or more: healing nothing, it would be a spell of 0 damage."

	aNumber = 0 ifTrue: [ self error: 'A healing spell heals 1 HP or more' ].
	^ self
		  named: aString
		  cost: anAp
		  range: aMin
		  to: aMax
		  damage: 0
		  heal: aNumber
]

{ #category : 'accessing' }
SkSpell >> area [
	"How many steps from the target cell I hit: 0 for the target cell alone."

	^ area
]

{ #category : 'accessing' }
SkSpell >> backstab [
	"The damage I add when my caster stands behind my target."

	^ backstab
]

{ #category : 'accessing' }
SkSpell >> cost [

	^ cost
]

{ #category : 'accessing' }
SkSpell >> damage [

	^ damage
]

{ #category : 'testing' }
SkSpell >> givesStatus [

	^ status isNotNil
]

{ #category : 'accessing' }
SkSpell >> ground [
	"The ground I lay, or nil."

	^ ground
]

{ #category : 'accessing' }
SkSpell >> heal [
	"The HP I give back to the fighter on the target cell."

	^ heal
]

{ #category : 'testing' }
SkSpell >> hits: aCell around: aTarget in: aTerrain [
	"Whether a cast at aTarget hits aCell."

	^ (aTerrain distanceFrom: aTarget to: aCell) <= area
]

{ #category : 'testing' }
SkSpell >> isDamaging [

	^ damage > 0
]

{ #category : 'testing' }
SkSpell >> isHealing [

	^ heal > 0
]

{ #category : 'testing' }
SkSpell >> isLeap [
	"Whether my caster jumps to the target cell."

	^ leaps
]

{ #category : 'testing' }
SkSpell >> isPulling [

	^ push < 0
]

{ #category : 'testing' }
SkSpell >> isPushing [

	^ push > 0
]

{ #category : 'copying' }
SkSpell >> laying: aGround [
	"A spell like me that also lays aGround: on its target cell, or on every cell of its area."

	(leaps or: [ push ~= 0 ]) ifTrue: [ self error: 'A spell that lays a ground neither leaps, pushes nor pulls' ].
	^ self copy
		  setGround: aGround;
		  beReadOnlyObject;
		  yourself
]

{ #category : 'testing' }
SkSpell >> laysGround [

	^ ground isNotNil
]

{ #category : 'accessing' }
SkSpell >> maxRange [

	^ maxRange
]

{ #category : 'accessing' }
SkSpell >> minRange [

	^ minRange
]

{ #category : 'accessing' }
SkSpell >> name [

	^ name
]

{ #category : 'printing' }
SkSpell >> printOn: aStream [

	aStream
		nextPutAll: name;
		nextPutAll: ' (';
		nextPutAll: self summary;
		nextPut: $)
]

{ #category : 'accessing' }
SkSpell >> push [
	"The cells I push the fighter I hit away from the caster; a negative number pulls it."

	^ push
]

{ #category : 'testing' }
SkSpell >> reachesDistance: aNumber [

	^ aNumber between: minRange and: maxRange
]

{ #category : 'initialization' }
SkSpell >> setArea: aNumber [

	area := aNumber
]

{ #category : 'initialization' }
SkSpell >> setBackstab: aNumber [

	backstab := aNumber
]

{ #category : 'initialization' }
SkSpell >> setDamage: aDamage heal: aHeal maxRange: aMax [

	damage := aDamage.
	heal := aHeal.
	maxRange := aMax
]

{ #category : 'initialization' }
SkSpell >> setGround: aGround [

	ground := aGround
]

{ #category : 'initialization' }
SkSpell >> setLeaps [

	leaps := true
]

{ #category : 'initialization' }
SkSpell >> setName: aString cost: anAp range: aMin to: aMax damage: aDamage heal: aHeal [

	name := aString.
	cost := anAp.
	minRange := aMin.
	maxRange := aMax.
	damage := aDamage.
	heal := aHeal.
	area := 0.
	push := 0.
	leaps := false.
	backstab := 0
]

{ #category : 'initialization' }
SkSpell >> setPush: anInteger [

	push := anInteger
]

{ #category : 'initialization' }
SkSpell >> setStatus: aStatus [

	status := aStatus
]

{ #category : 'accessing' }
SkSpell >> status [
	"The status I give each fighter I hit, or nil."

	^ status
]

{ #category : 'printing' }
SkSpell >> summary [
	"My cost, my range and my effects, for a person to read: '3 AP, range 1-1, 6 damage'."

	| effects |
	effects := OrderedCollection new.
	self isHealing ifTrue: [ effects add: 'heals ' , heal printString ].
	self isDamaging ifTrue: [ effects add: damage printString , ' damage' ].
	backstab > 0 ifTrue: [ effects add: 'backstab ' , backstab printString ].
	leaps ifTrue: [ effects add: 'leap' ].
	area > 0 ifTrue: [ effects add: 'area ' , area printString ].
	self isPushing ifTrue: [ effects add: 'push ' , push printString ].
	self isPulling ifTrue: [ effects add: 'pull ' , push abs printString ].
	self givesStatus ifTrue: [ effects add: status printString ].
	self laysGround ifTrue: [ effects add: 'lays ' , ground name ].
	effects ifEmpty: [ effects add: '0 damage' ].
	^ String streamContents: [ :stream |
			  stream
				  print: cost;
				  nextPutAll: ' AP, range ';
				  print: minRange;
				  nextPut: $-;
				  print: maxRange;
				  nextPutAll: ', ';
				  nextPutAll: (', ' join: effects) ]
]

{ #category : 'copying' }
SkSpell >> withArea: aNumber [
	"A spell like me that hits every cell within aNumber steps of its target."

	(aNumber isInteger and: [ aNumber >= 0 ]) ifFalse: [ self error: 'A spell''s area is a whole number, 0 or more' ].
	(aNumber > 0 and: [ push ~= 0 ]) ifTrue: [ self error: 'A spell with an area neither pushes nor pulls' ].
	^ self copy
		  setArea: aNumber;
		  beReadOnlyObject;
		  yourself
]

{ #category : 'copying' }
SkSpell >> withBackstab: aNumber [
	"A spell like me that deals aNumber more damage from behind its target."

	(aNumber isInteger and: [ aNumber > 0 ]) ifFalse: [ self error: 'A backstab is a whole number, 1 or more' ].
	^ self copy
		  setBackstab: aNumber;
		  beReadOnlyObject;
		  yourself
]

{ #category : 'copying' }
SkSpell >> withBonusDamage: aDamage heal: aHeal range: aRange [
	"A spell like me, stronger: aDamage more if I deal damage, aHeal more if I heal or give a shield or regen, and aRange more maximum range if I reach 2 cells or more (see SkBuild)."

	^ self copy
		  setDamage: (self isDamaging
				   ifTrue: [ damage + aDamage ]
				   ifFalse: [ damage ])
		  heal: (self isHealing
				   ifTrue: [ heal + aHeal ]
				   ifFalse: [ heal ])
		  maxRange: (maxRange >= 2
				   ifTrue: [ maxRange + aRange ]
				   ifFalse: [ maxRange ]);
		  setStatus: ((status isNotNil and: [ #( #shield #regen ) includes: status kind ])
				   ifTrue: [ status withAmount: status amount + aHeal ]
				   ifFalse: [ status ]);
		  beReadOnlyObject;
		  yourself
]

{ #category : 'private' }
SkSpell >> withMove: anInteger [

	(anInteger isInteger and: [ anInteger ~= 0 ]) ifFalse: [
		self error: 'A spell pushes or pulls by a whole number of cells, 1 or more' ].
	area > 0 ifTrue: [ self error: 'A spell with an area neither pushes nor pulls' ].
	leaps ifTrue: [ self error: 'A leap neither pushes nor pulls' ].
	self laysGround ifTrue: [ self error: 'A spell that lays a ground neither leaps, pushes nor pulls' ].
	^ self copy
		  setPush: anInteger;
		  beReadOnlyObject;
		  yourself
]

{ #category : 'copying' }
SkSpell >> withPull: aNumber [
	"A spell like me that then pulls the fighter it hits aNumber cells toward the caster."

	^ self withMove: aNumber negated
]

{ #category : 'copying' }
SkSpell >> withPush: aNumber [
	"A spell like me that then pushes the fighter it hits aNumber cells away from the caster."

	^ self withMove: aNumber
]

{ #category : 'copying' }
SkSpell >> withStatus: aStatus [
	"A spell like me that also gives aStatus to each living fighter it hits."

	^ self copy
		  setStatus: aStatus;
		  beReadOnlyObject;
		  yourself
]
