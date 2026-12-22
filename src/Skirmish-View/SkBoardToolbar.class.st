"
I am the buttons over a corner of a SkBoardElement: turn it left or right, see it from above, show the names or not. The keys of SkBattleView send me the same messages.

I hand each change to my change action, as a block: a view where fighters slide waits for the end of the slide to evaluate it.
"
Class {
	#name : 'SkBoardToolbar',
	#superclass : 'BlElement',
	#instVars : [
		'board',
		'viewport',
		'changeAction'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkBoardToolbar class >> board: aBoard in: aViewport changingBy: aBlock [
	"aBlock takes each change, a block, and evaluates it once nothing slides on aBoard."

	^ self new setBoard: aBoard viewport: aViewport changingBy: aBlock
]

{ #category : 'private' }
SkBoardToolbar >> changeShape: aBlock [
	"aBlock gives the board another shape: it fills the viewport again."

	changeAction value: [
			aBlock value.
			board fitIn: viewport.
			self refresh ]
]

{ #category : 'building' }
SkBoardToolbar >> refresh [
	"The names and the view from above are lit when they are on."

	self
		removeChildren;
		addChildren: {
				(TacButton label: '< Rotate' do: [ self turnLeft ]).
				(TacButton label: 'Rotate >' do: [ self turnRight ]).
				(TacButton label: 'Top view (T)' selected: board isFromAbove do: [ self toggleViewFromAbove ]).
				(TacButton label: 'Names (N)' selected: board showsNames do: [ self toggleNames ]) }
]

{ #category : 'initialization' }
SkBoardToolbar >> setBoard: aBoard viewport: aViewport changingBy: aBlock [

	board := aBoard.
	viewport := aViewport.
	changeAction := aBlock.
	self
		layout: (BlLinearLayout horizontal cellSpacing: 6);
		position: 12 @ 12;
		constraintsDo: [ :c |
				c horizontal fitContent.
				c vertical fitContent ].
	self refresh
]

{ #category : 'actions' }
SkBoardToolbar >> toggleNames [
	"The zoom stays: the board keeps its shape."

	changeAction value: [
			board toggleNames.
			self refresh ]
]

{ #category : 'actions' }
SkBoardToolbar >> toggleViewFromAbove [

	self changeShape: [ board toggleViewFromAbove ]
]

{ #category : 'actions' }
SkBoardToolbar >> turnLeft [

	self changeShape: [ board rotateBy: 3 ]
]

{ #category : 'actions' }
SkBoardToolbar >> turnRight [

	self changeShape: [ board rotateBy: 1 ]
]
