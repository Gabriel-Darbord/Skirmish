"
I test the screen of a match's report, and its chart, on Trio's loss to Phalanx on Field, which one turn of the tactician's would have changed (see SkMatchReportTest).
"
Class {
	#name : 'SkReportViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkReportViewTest >> chartOn: aReport [

	^ SkBalanceChart on: aReport
]

{ #category : 'helpers' }
SkReportViewTest >> report [

	^ SkMatchReport on: (SkMatch red: SkTeam trio blue: SkTeam phalanx on: SkArenaMap field) play
]

{ #category : 'tests' }
SkReportViewTest >> testAClickOnATurnOfTheChartShowsTheFightFromThere [

	| report view watched |
	report := self report.
	view := (SkReportView on: report) whenWatchingDo: [ :result :skipped :title |
			        watched := {
				                   result.
				                   skipped.
				                   title } ].
	(view chart columns at: 5) dispatchEvent: BlClickEvent new.
	self assert: watched equals: {
			report result.
			4.
			(report turns at: 5) printString }
]

{ #category : 'tests' }
SkReportViewTest >> testADrawShowsOnlyItsChart [

	| drawn view |
	drawn := SkBattle terrain: (SkTerrain rows: #( '00000' )) fighters: {
			         ((SkFighter named: 'Ann' team: #red)
				          maxHp: 3;
				          initiative: 5;
				          position: 1 @ 1;
				          addSpell: self fireball;
				          yourself).
			         ((SkFighter named: 'Bob' team: #blue)
				          maxHp: 3;
				          position: 2 @ 1;
				          yourself) }.
	drawn apply: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1).
	view := SkReportView on: (SkMatchReport on: (SkMatchResult match: self report result match battle: drawn record: #(  ))).
	self assertCollection: (self labelsIn: view) includesAll: #( 'Draw in round 1' ).
	self assertEmpty: (self buttonsIn: view)
]

{ #category : 'tests' }
SkReportViewTest >> testTheChartHasABarForEachTurnOnTheSideOfTheTeamAhead [

	| report chart middle |
	report := self report.
	chart := self chartOn: report.
	middle := SkBalanceChart plotHeight // 2.
	self assert: chart columns size equals: report turns size.
	chart columns with: report turns do: [ :column :turn |
			| bar isRed |
			bar := column children first.
			isRed := turn after > 0.
			self assert: bar background paint color equals: (SkBoardMap namedTeamColors at: (isRed
						  ifTrue: [ #red ]
						  ifFalse: [ #blue ])).
			self assert: column children size equals: ((report costliestTurns includes: turn)
					 ifTrue: [ 2 ]
					 ifFalse: [ 1 ]) ]
]

{ #category : 'tests' }
SkReportViewTest >> testTheChartTellsTheTurnPointedAt [

	| report chart turn |
	report := self report.
	chart := self chartOn: report.
	turn := report turns at: 8.
	(chart columns at: 8) dispatchEvent: BlMouseEnterEvent new.
	self assert: chart lineText equals: (chart textOf: turn).
	self assert: (chart lineText beginsWith: turn printString).
	self assert: (chart leadOf: 12.4) equals: 'red ahead by 12'.
	self assert: (chart leadOf: -3) equals: 'blue ahead by 3'.
	self assert: (chart leadOf: 0.2) equals: 'even'
]

{ #category : 'tests' }
SkReportViewTest >> testTheCostliestTurnsShowTheMatchFromJustBefore [

	| report view watched |
	report := self report.
	view := (SkReportView on: report) whenWatchingDo: [ :result :skipped :title | watched := result -> skipped ].
	self
		assertCollection: (self labelsIn: view)
		includesAll: { 'Costliest turns for Trio' } , (report costliestTurns collect: [ :each | each printString ]).
	self press: 'See' in: view.
	self assert: watched equals: report result -> (report costliestTurns first number - 1)
]

{ #category : 'tests' }
SkReportViewTest >> testTheTurnsThatDecideShowOnceLookedFor [
	"Asking runs the block. Then each has the fight as it was, and the other one."

	| report view asked watched best |
	report := self report.
	asked := false.
	view := (SkReportView on: report) whenLookingDo: [ asked := true ].
	self deny: ((self labelsOfButtonsIn: view) includes: 'See with the tactician').
	self press: 'Find them' in: view.
	self assert: asked.
	report tryOtherTurnsDo: [ :try :total |  ].
	view := (SkReportView on: report) whenWatchingDo: [ :result :skipped :title | watched := result -> skipped ].
	best := report otherTurns first.
	self deny: ((self labelsOfButtonsIn: view) includes: 'Find them').
	self assertCollection: (self labelsIn: view) includesAll: {
			view otherTurnsSummary.
			best turn printString.
			(view endOf: best) }.
	self press: 'See with the tactician' in: view.
	self assert: watched equals: best result -> (best turn number - 1)
]
