"
I show the report of a match (see SkMatchReport): how it went, turn by turn (SkBalanceChart), the turns that cost the team that lost the most, and the turns that decide it, once the person has asked to look for them.

The block of whenWatchingDo: takes a match result, the number of turns to skip and a title: the person wants to see that fight from there. It is the match, or a fight where the tactician played one turn. The block of whenLookingDo: runs when the person asks for the turns that decide the match; SkGameView then looks for them and shows a new view of the report.

	(SkReportView on: aReport) whenWatchingDo: [ :result :skipped :title | ... ]; whenLookingDo: [ ... ]
"
Class {
	#name : 'SkReportView',
	#superclass : 'SkPartView',
	#instVars : [
		'report',
		'watchAction',
		'lookAction',
		'chart'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkReportView class >> on: aMatchReport [

	^ self new setReport: aMatchReport
]

{ #category : 'accessing' }
SkReportView class >> shownOtherTurns [
	"How many of the turns that decide the match I show, the best first."

	^ 5
]

{ #category : 'accessing' }
SkReportView >> chart [

	^ chart
]

{ #category : 'accessing' }
SkReportView >> endOf: anOtherTurn [
	"How the fight ends once the tactician has played that turn."

	anOtherTurn changesTheOutcome ifTrue: [ ^ anOtherTurn result battle log last printString ].
	^ 'Still lost, {1} less behind' format: { (report gainOf: anOtherTurn) rounded }
]

{ #category : 'building' }
SkReportView >> newCostliestTurns [
	"Each with a button to see the fight from there."

	report costliestTurns ifEmpty: [ ^ { (self note: 'None: no turn made it worse.') } ].
	^ report costliestTurns collect: [ :each |
			  self row: {
					  (self newSeeButtonOf: each).
					  (self label: each printString).
					  (self note: 'cost ' , (each costFor: report losingSide) rounded printString) } ]
]

{ #category : 'building' }
SkReportView >> newLookRow [

	^ self row: {
			  (TacButton label: 'Look for them' do: [ lookAction value ]).
			  (self note:
				   ('The tactician plays one turn of {1} at a time, and the AIs play on. It takes seconds, more after a long fight.' format:
					    { report losingTeam name })) }
]

{ #category : 'building' }
SkReportView >> newOtherTurns [
	"What the look for the turns that decide the match found: the best of them, each with a button to see the fight as it was and one to see the other fight."

	| others shown |
	others := report otherTurns.
	shown := others first: (self class shownOtherTurns min: others size).
	^ { (self label: self otherTurnsSummary) } , (shown collect: [ :each |
			   self row: {
					   (self newSeeButtonOf: each turn).
					   (TacButton
						    label: 'See the other'
						    do: [ self watch: each result from: each turn titled: 'The tactician plays turn ' , each turn number printString ]).
					   (self label: each turn printString).
					   (self note: (self endOf: each)) } ]) , self newWarnings
]

{ #category : 'building' }
SkReportView >> newSeeButtonOf: aReportedTurn [

	^ TacButton label: 'See' do: [ self seeTurn: aReportedTurn ]
]

{ #category : 'building' }
SkReportView >> newWarnings [
	"What to keep in mind when reading the other turns."

	| limits |
	limits := self note: 'The tactician looks one plan ahead: its turn is another one, not the best one.'.
	report changedFighters ifEmpty: [ ^ { limits } ].
	^ {
		  limits.
		  (self note: ('The code of some AIs changed since the match: {1}. The other fights are played by the new code.' format:
				    { (', ' join: report changedFighters) })) }
]

{ #category : 'accessing' }
SkReportView >> otherTurnsSummary [
	"How many turns would have changed the end of the match, and what I list."

	| name count own |
	name := report losingTeam name.
	count := report otherTurns count: [ :each | each changesTheOutcome ].
	report otherTurns ifEmpty: [ ^ 'None: whichever turn the tactician plays, {1} loses, and by no less.' format: { name } ].
	count = 0 ifTrue: [
		^ 'No single turn changes the end. After these, had the tactician played one, {1} loses by less.' format: { name } ].
	own := report turns count: [ :each | each side = report losingSide ].
	^ '{1} of the {2} turns of {3} would have saved it, had the tactician played that one.' format: {
			  count.
			  own.
			  name }
]

{ #category : 'building' }
SkReportView >> section: aTitle with: someElements [

	^ (self column: { (SkBattlePanel newHeading: aTitle) } , someElements)
		  padding: (BlInsets top: 12);
		  yourself
]

{ #category : 'actions' }
SkReportView >> seeTurn: aReportedTurn [
	"Show the match as it was, from just before aReportedTurn."

	self watch: report result from: aReportedTurn titled: aReportedTurn printString
]

{ #category : 'initialization' }
SkReportView >> setReport: aMatchReport [

	report := aMatchReport.
	watchAction := [ :result :skipped :title |  ].
	lookAction := [ ].
	chart := (SkBalanceChart on: report)
		         whenTurnClickedDo: [ :turn | self seeTurn: turn ];
		         yourself.
	self
		layout: (BlLinearLayout vertical cellSpacing: 12);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ];
		addChild: (self label: report result battle log last printString);
		addChild: chart.
	report hasLoser ifFalse: [ ^ self ].
	self
		addChild: (self section: ('The turns that cost {1} the most' format: { report losingTeam name }) with: self newCostliestTurns);
		addChild: (self section: 'The turns that decide it' with: (report hasTriedOtherTurns
						  ifTrue: [ self newOtherTurns ]
						  ifFalse: [ { self newLookRow } ]))
]

{ #category : 'actions' }
SkReportView >> watch: aMatchResult from: aReportedTurn titled: aString [

	watchAction value: aMatchResult value: aReportedTurn number - 1 value: aString
]

{ #category : 'initialization' }
SkReportView >> whenLookingDo: aBlock [
	"Run aBlock when the person asks for the turns that decide the match."

	lookAction := aBlock
]

{ #category : 'initialization' }
SkReportView >> whenWatchingDo: aBlock [
	"Run aBlock when the person asks to see a fight. It takes a match result, how many turns to skip, and a title."

	watchAction := aBlock
]
