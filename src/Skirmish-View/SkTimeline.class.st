"
I show who plays when: a SkTimelineCard for each living fighter, in turn order, the one who plays framed in white.

I read the map of the board, which follows what is played back, not the battle, which is ahead of it. A card stays while its fighter lives, so that the pointer over it does not lose it.

What a person points at or clicks in me goes to the blocks I am given, as the name of a fighter.
"
Class {
	#name : 'SkTimeline',
	#superclass : 'BlElement',
	#instVars : [
		'cards',
		'pointedAction',
		'clickedAction'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkTimeline >> cards [

	^ cards
]

{ #category : 'initialization' }
SkTimeline >> initialize [

	super initialize.
	cards := #(  ).
	pointedAction := [ :aNameOrNil |  ].
	clickedAction := [ :aName |  ].
	self
		layout: (BlLinearLayout horizontal
				 alignCenter;
				 yourself);
		padding: (BlInsets top: 4 bottom: 4);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ]
]

{ #category : 'private' }
SkTimeline >> newCardOf: anEntity [
	"Two quick clicks come as a double click only (see TacControl>>initialize). Margins set the cards apart: a layout that centres its children leaves its spacing out of the sum, and 12 cards would not fit."

	| card clicked |
	card := SkTimelineCard of: anEntity.
	clicked := [ :event | clickedAction value: anEntity name ].
	^ card
		  margin: (BlInsets left: 2 right: 2);
		  addEventHandlerOn: BlMouseEnterEvent do: [ :event | pointedAction value: anEntity name ];
		  addEventHandlerOn: BlMouseLeaveEvent do: [ :event | pointedAction value: nil ];
		  addEventHandlerOn: BlClickEvent do: clicked;
		  addEventHandlerOn: BlDoubleClickEvent do: clicked;
		  yourself
]

{ #category : 'private' }
SkTimeline >> putCardsOf: someEntities [

	cards := (someEntities collect: [ :each | self newCardOf: each ]) asArray.
	self
		removeChildren;
		addChildren: cards
]

{ #category : 'showing' }
SkTimeline >> show: aBoardMap playing: aNameOrNil [
	"Show the living fighters of aBoardMap, aNameOrNil playing now."

	| entities |
	entities := aBoardMap entitiesInTurnOrder.
	(entities collect: [ :each | each name ] as: Array) = (cards collect: [ :each | each name ] as: Array) ifFalse: [
		self putCardsOf: entities ].
	cards do: [ :each |
			each
				showPlaying: each name = aNameOrNil;
				showHp: (aBoardMap hpFractionOf: each name) ]
]

{ #category : 'event handling' }
SkTimeline >> whenClickedDo: aBlock [
	"Evaluate aBlock with the name of the fighter clicked in me."

	clickedAction := aBlock
]

{ #category : 'event handling' }
SkTimeline >> whenPointedDo: aBlock [
	"Evaluate aBlock with the name of the fighter the pointer comes over in me, and with nil when it leaves it."

	pointedAction := aBlock
]
