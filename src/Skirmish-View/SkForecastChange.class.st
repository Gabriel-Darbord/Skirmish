"
I am what an action would do to one fighter (see SkForecast): the cells it goes through, whether it walks there or is pushed, pulled or leaps, the HP it loses and gains, what its shield absorbs, the statuses it gets, whether a push makes it crash or fall, and whether it dies.

My cells are those of the battle. My trail starts with the cell the fighter leaves, and is empty when it stays.
"
Class {
	#name : 'SkForecastChange',
	#superclass : 'Object',
	#instVars : [
		'name',
		'trail',
		'isWalk',
		'lost',
		'gained',
		'absorbed',
		'statuses',
		'isDying',
		'mishaps'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkForecastChange class >> of: aName [

	^ self new setName: aName
]

{ #category : 'reading' }
SkForecastChange >> absorb: aNumber [

	absorbed := absorbed + aNumber
]

{ #category : 'printing' }
SkForecastChange >> color [
	"The colour of my text, as that of the numbers that float when it happens: damage first, then healing, then the rest. A plain walk is white."

	(lost > 0 or: [ isDying ]) ifTrue: [ ^ SkBoardElement damageColor ].
	gained > 0 ifTrue: [ ^ SkBoardElement healColor ].
	(isWalk and: [ statuses isEmpty ]) ifTrue: [ ^ Color white ].
	^ SkBoardElement effectColor
]

{ #category : 'reading' }
SkForecastChange >> die [

	isDying := true
]

{ #category : 'reading' }
SkForecastChange >> gain: aNumber [

	gained := gained + aNumber
]

{ #category : 'accessing' }
SkForecastChange >> gained [

	^ gained
]

{ #category : 'reading' }
SkForecastChange >> getStatus: aKind [

	statuses add: aKind
]

{ #category : 'initialization' }
SkForecastChange >> initialize [

	super initialize.
	trail := OrderedCollection new.
	statuses := OrderedCollection new.
	mishaps := OrderedCollection new.
	isWalk := false.
	isDying := false.
	lost := 0.
	gained := 0.
	absorbed := 0
]

{ #category : 'testing' }
SkForecastChange >> isDying [

	^ isDying
]

{ #category : 'testing' }
SkForecastChange >> isShift [
	"Whether the fighter is pushed, pulled, or leaps."

	^ trail isNotEmpty and: [ isWalk not ]
]

{ #category : 'testing' }
SkForecastChange >> isWalk [

	^ isWalk
]

{ #category : 'reading' }
SkForecastChange >> lose: aNumber [

	lost := lost + aNumber
]

{ #category : 'accessing' }
SkForecastChange >> lost [

	^ lost
]

{ #category : 'reading' }
SkForecastChange >> move: aMoved isWalk: aBoolean [

	isWalk := aBoolean.
	trail ifEmpty: [ trail add: aMoved from ].
	trail add: aMoved to
]

{ #category : 'accessing' }
SkForecastChange >> name [

	^ name
]

{ #category : 'initialization' }
SkForecastChange >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
SkForecastChange >> statuses [
	"The kinds of the statuses the fighter gets."

	^ statuses
]

{ #category : 'reading' }
SkForecastChange >> suffer: aString [
	"A push ends badly: aString says how, such as 'falls'. The HP it costs come apart."

	mishaps add: aString
]

{ #category : 'printing' }
SkForecastChange >> text [
	"What happens to the fighter, short enough to lie over it: '-5, dies', '2 MP', '-6, falls', '-1, poison'. Empty when nothing shows but a move."

	| parts |
	parts := OrderedCollection new.
	isWalk ifTrue: [ parts add: (trail size - 1) printString , ' MP' ].
	lost > 0 ifTrue: [ parts add: '-' , lost printString ].
	absorbed > 0 ifTrue: [ parts add: ('shield takes {1}' format: { absorbed }) ].
	gained > 0 ifTrue: [ parts add: '+' , gained printString ].
	parts addAll: mishaps.
	parts addAll: (statuses collect: [ :each | each asString ]).
	isDying ifTrue: [ parts add: 'dies' ].
	^ ', ' join: parts
]

{ #category : 'accessing' }
SkForecastChange >> trail [

	^ trail
]
