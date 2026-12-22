"
I show a challenge or a mission before it starts: its briefing, what to do, its goals, how far the player got, and a row for each fighter of the player's team, with the list of AIs, the one that would play it chosen, and Browse, which opens its code.

The AIs are in the dictionary I am given, by fighter name: I change it in place.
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
		addChild: (self column: (scenario fighters collect: [ :each | self newRowOf: each ]))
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
SkScenarioView >> newRowOf: aFighter [
	"Its name and team, the list of AIs, Browse, which opens the code of the one chosen, and its kit and spells."

	| name |
	name := aFighter name.
	^ self row: {
			  ((self label: ('{1} ({2})' format: {
						     name.
						     aFighter team })) constraintsDo: [ :c | c horizontal exact: 120 ]).
			  (SkChoices ai: (ais at: name) whenChosenDo: [ :aClass | ais at: name put: aClass ]).
			  (TacButton label: 'Browse' do: [ browseAction value: (ais at: name) ]).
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

{ #category : 'actions' }
SkScenarioView >> whenBrowsingDo: aBlock [
	"Run aBlock with a class to show its code."

	browseAction := aBlock
]
