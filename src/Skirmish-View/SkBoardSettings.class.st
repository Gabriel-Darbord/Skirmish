"
I am how a person likes to see the board: with the names of the fighters or not, and from above or not.

SkBoardSettings default is the player's. It lasts from one fight to the next, and as long as the image, when it is saved. A test puts its own in its place (default:), then puts the player's back.
"
Class {
	#name : 'SkBoardSettings',
	#superclass : 'Object',
	#instVars : [
		'showsNames',
		'isFromAbove'
	],
	#classInstVars : [
		'default'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkBoardSettings class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
SkBoardSettings class >> default: aSettings [
	"Put aSettings in the place of the player's, or start afresh with nil."

	default := aSettings
]

{ #category : 'initialization' }
SkBoardSettings >> initialize [

	super initialize.
	showsNames := true.
	isFromAbove := false
]

{ #category : 'testing' }
SkBoardSettings >> isFromAbove [

	^ isFromAbove
]

{ #category : 'testing' }
SkBoardSettings >> showsNames [

	^ showsNames
]

{ #category : 'actions' }
SkBoardSettings >> toggleNames [

	showsNames := showsNames not
]

{ #category : 'actions' }
SkBoardSettings >> toggleViewFromAbove [

	isFromAbove := isFromAbove not
]
