"
I am a status that sits on a fighter for a number of its turns: poison, regen, shield, might, weak, haste, slow or rooted, with an amount.

I never change: the battle replaces me with a new status when my turns or my shield go down. A fighter has one status of each kind.

	SkStatus poison: 3 turns: 3.
	SkStatus rootedFor: 1.
"
Class {
	#name : 'SkStatus',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'amount',
		'turns'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'accessing' }
SkStatus class >> harmfulKinds [

	^ #( #poison #weak #slow #rooted )
]

{ #category : 'instance creation' }
SkStatus class >> haste: anAmount turns: aNumber [

	^ self kind: #haste amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> kind: aKind amount: anAmount turns: aNumber [
	"A status never changes once made, so fighters and spells can share it."

	(self kinds includes: aKind) ifFalse: [ self error: 'No status is named ' , aKind printString ].
	({
		 anAmount.
		 aNumber } allSatisfy: [ :each | each isInteger and: [ each >= 0 ] ]) ifFalse: [
		self error: 'A status''s amount and turns are whole numbers, 0 or more' ].
	^ (self new setKind: aKind amount: anAmount turns: aNumber)
		  beReadOnlyObject;
		  yourself
]

{ #category : 'accessing' }
SkStatus class >> kinds [
	"Every kind of status, in the order a fighter's statuses are shown."

	^ #( #shield #regen #might #haste #poison #weak #slow #rooted )
]

{ #category : 'instance creation' }
SkStatus class >> might: anAmount turns: aNumber [

	^ self kind: #might amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> poison: anAmount turns: aNumber [

	^ self kind: #poison amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> regen: anAmount turns: aNumber [

	^ self kind: #regen amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> rootedFor: aNumber [

	^ self kind: #rooted amount: 0 turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> shield: anAmount turns: aNumber [

	^ self kind: #shield amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> slow: anAmount turns: aNumber [

	^ self kind: #slow amount: anAmount turns: aNumber
]

{ #category : 'instance creation' }
SkStatus class >> weak: anAmount turns: aNumber [

	^ self kind: #weak amount: anAmount turns: aNumber
]

{ #category : 'comparing' }
SkStatus >> = anObject [

	^ self class = anObject class and: [ kind = anObject kind and: [ amount = anObject amount and: [ turns = anObject turns ] ] ]
]

{ #category : 'accessing' }
SkStatus >> amount [

	^ amount
]

{ #category : 'comparing' }
SkStatus >> hash [

	^ (kind hash bitXor: amount hash) bitXor: turns hash
]

{ #category : 'testing' }
SkStatus >> isHarmful [

	^ self class harmfulKinds includes: kind
]

{ #category : 'testing' }
SkStatus >> isSpent [
	"Whether I have nothing left to do: no turn, or a shield with nothing left to absorb."

	^ turns = 0 or: [ kind = #shield and: [ amount = 0 ] ]
]

{ #category : 'accessing' }
SkStatus >> kind [

	^ kind
]

{ #category : 'printing' }
SkStatus >> printOn: aStream [
	"As the notes write me: poison 3 for 2 turns, rooted for 1 turn."

	aStream nextPutAll: kind.
	kind = #rooted ifFalse: [
			aStream
				space;
				print: amount ].
	aStream
		nextPutAll: ' for ';
		print: turns;
		nextPutAll: (turns = 1
				 ifTrue: [ ' turn' ]
				 ifFalse: [ ' turns' ])
]

{ #category : 'initialization' }
SkStatus >> setKind: aKind amount: anAmount turns: aNumber [

	kind := aKind.
	amount := anAmount.
	turns := aNumber
]

{ #category : 'accessing' }
SkStatus >> turns [
	"How many more of its fighter's turns I last."

	^ turns
]

{ #category : 'copying' }
SkStatus >> withAmount: anAmount [

	^ self class kind: kind amount: anAmount turns: turns
]

{ #category : 'copying' }
SkStatus >> withTurns: aNumber [

	^ self class kind: kind amount: amount turns: aNumber
]
