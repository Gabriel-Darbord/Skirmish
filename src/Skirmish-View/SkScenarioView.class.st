"
I show a challenge or a mission before it starts: its briefing, what to do, its goals, how far the player got, and who fights, the player's side and the other, each in its colour.

Under them come the ways to start it, which SkGameView offers: to play it by hand (offerPlay:), or to have AIs play the player's side (offerAIs:named:do:). The second has a row for each fighter of the player, with the list of AIs, the one that would play it chosen, and Browse, which opens its code. The AIs of the other side are the scenario's own: nobody chooses them, and I say so.

The player's AIs are in the dictionary I am given, by fighter name: I change it in place.
"
Class {
	#name : 'SkScenarioView',
	#superclass : 'SkPartView',
	#instVars : [
		'scenario',
		'ais',
		'browseAction',
		'summary'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkScenarioView class >> on: aScenario ais: aDictionary summary: aString [
	"aDictionary gives the AI class of each fighter of the player, by name. aString says how far the player got."

	^ self new setScenario: aScenario ais: aDictionary summary: aString
]

{ #category : 'accessing' }
SkScenarioView class >> textWidth [
	"How wide a line of the briefing may be."

	^ 800
]

{ #category : 'building' }
SkScenarioView >> briefingLines [

	^ (TacText wrap: scenario briefing within: self class textWidth indent: 0) collect: [ :each | self label: each ]
]

{ #category : 'building' }
SkScenarioView >> build [

	self addChild: (self column: self briefingLines).
	scenario orders ifNotEmpty: [ :orders | self addChild: (self label: 'Orders: ' , (', ' join: orders) , '.') ].
	self
		addChild: (self note: self goalsLine);
		addChild: self newSides
]

{ #category : 'building' }
SkScenarioView >> goalsLine [

	^ 'Goals: {1}. {2}.' format: {
			  (', ' join: (scenario goals collect: [ :each | each printString ])).
			  summary }
]

{ #category : 'initialization' }
SkScenarioView >> initialize [

	super initialize.
	browseAction := [ :aClass |  ].
	self
		layout: (BlLinearLayout vertical cellSpacing: 16);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ]
]

{ #category : 'building' }
SkScenarioView >> newCardOf: aFighter color: aColor [
	"The figure of aFighter on its team's colour, its name and its class."

	^ BlElement new
		  layout: (BlLinearLayout vertical
				   cellSpacing: 2;
				   alignTopCenter;
				   yourself);
		  padding: (BlInsets all: 6);
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		  background: (aColor alpha: 0.3);
		  constraintsDo: [ :c |
				  c horizontal exact: ((TacText widthOf: aFighter name) + 16 max: 76).
				  c vertical fitContent ];
		  addChildren: {
				  ((SkArt figureOf: aFighter kind team: aColor) asElementOfHeight: 52).
				  (self label: aFighter name).
				  (self note: aFighter kind) };
		  yourself
]

{ #category : 'building' }
SkScenarioView >> newRowOf: aFighter [
	"Its name, the list of AIs, Browse, which opens the code of the one chosen, and its class and spells."

	| name |
	name := aFighter name.
	^ self row: {
			  ((self label: name) constraintsDo: [ :c | c horizontal exact: 80 ]).
			  (SkChoices ai: (ais at: name) whenChosenDo: [ :aClass | ais at: name put: aClass ]).
			  (TacButton label: 'Browse' do: [ browseAction value: (ais at: name) ]).
			  (self note: ('{1}: {2}' format: {
						    aFighter kind.
						    (', ' join: (aFighter spells collect: [ :spell | spell name ])) })) }
]

{ #category : 'building' }
SkScenarioView >> newSide: aTitle of: someFighters color: aColor [

	^ self column: {
			  (self label: aTitle).
			  (self row: (someFighters collect: [ :each | self newCardOf: each color: aColor ])) }
]

{ #category : 'building' }
SkScenarioView >> newSides [
	"Who fights: the player's side, then the other. A layout's spacing comes before its first child too: a margin sets the two apart without shifting the first."

	| fighters colors ours theirs |
	fighters := scenario newBattle fighters.
	colors := SkBoardMap colorsOfTeams: (fighters collect: [ :each | each team ] as: Set).
	ours := fighters select: [ :each | each team = scenario team ].
	theirs := fighters reject: [ :each | each team = scenario team ].
	^ (self row: {
				   (self newSide: 'Your side' of: ours color: (colors at: scenario team)).
				   ((self newSide: 'Against you' of: theirs color: (colors at: theirs first team))
					    margin: (BlInsets left: 24);
					    yourself) })
		  layout: BlLinearLayout horizontal;
		  yourself
]

{ #category : 'offering' }
SkScenarioView >> offerAIs: aString named: aName do: aBlock [
	"Offer to have AIs play the player's side: aString says so, over the list for each fighter, and the button aName runs aBlock."

	self addChild: (self column:
			 { (self label: aString) } , (scenario fighters collect: [ :each | self newRowOf: each ])
			 , { (TacButton label: aName do: aBlock) })
]

{ #category : 'offering' }
SkScenarioView >> offerPlay: aBlock [
	"Offer to play the scenario by hand: aBlock starts it."

	self addChild: (self row: {
				 (TacButton label: 'Play' do: aBlock).
				 (self label: 'You move your side yourself. Those against you have their own AIs.') })
]

{ #category : 'initialization' }
SkScenarioView >> setScenario: aScenario ais: aDictionary summary: aString [

	scenario := aScenario.
	ais := aDictionary.
	summary := aString.
	self build
]

{ #category : 'actions' }
SkScenarioView >> whenBrowsingDo: aBlock [
	"Run aBlock with a class to show its code."

	browseAction := aBlock
]
