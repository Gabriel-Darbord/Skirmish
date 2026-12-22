"
I show a challenge or a mission before it starts: its briefing, what to do, its goals, how far the player got, and a row for each fighter of the player's team, with the AI that would play it. A click on the AI changes it to the next AI of the image; Browse opens its code.

The AIs are in the dictionary I am given, by fighter name: I change it in place.
"
Class {
	#name : 'SkScenarioView',
	#superclass : 'SkPartView',
	#instVars : [
		'scenario',
		'ais',
		'browseAction',
		'summary',
		'rows'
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
		addChild: rows.
	self showRows
]

{ #category : 'actions' }
SkScenarioView >> giveNextAITo: aName [
	"Give the fighter named aName the AI that comes after its own among every AI of the image."

	| all |
	all := SkAI all.
	ais at: aName put: (all at: (all indexOf: (ais at: aName)) \\ all size + 1).
	self showRows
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
	rows := self column: #(  ).
	self
		layout: (BlLinearLayout vertical cellSpacing: 16);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ]
]

{ #category : 'building' }
SkScenarioView >> newRowOf: aFighter [
	"Its name and team, its kit if it has one, its AI, and Browse."

	| aiClass |
	aiClass := ais at: aFighter name.
	^ self row: {
			  ((self label: ('{1} ({2})' format: {
						     aFighter name.
						     aFighter team })) constraintsDo: [ :c | c horizontal exact: 120 ]).
			  (TacButton label: aiClass name do: [ self giveNextAITo: aFighter name ]).
			  (TacButton label: 'Browse' do: [ browseAction value: aiClass ]).
			  (self note: ('{1}: {2}' format: {
						    aFighter kind.
						    (', ' join: (aFighter spells collect: [ :spell | spell name ])) })) }
]

{ #category : 'initialization' }
SkScenarioView >> setScenario: aScenario ais: aDictionary summary: aString [

	scenario := aScenario.
	ais := aDictionary.
	summary := aString.
	self build
]

{ #category : 'building' }
SkScenarioView >> showRows [

	rows
		removeChildren;
		addChildren: (scenario fighters collect: [ :each | self newRowOf: each ])
]

{ #category : 'actions' }
SkScenarioView >> whenBrowsingDo: aBlock [
	"Run aBlock with a class to show its code."

	browseAction := aBlock
]
