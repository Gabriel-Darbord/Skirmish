"
I draw how a match went, in its report (see SkMatchReport): a bar for each turn, red and up when red was ahead after it, blue and down when blue was. A dot marks the turns that cost the team that lost the most. Under the bars stand the rounds, each where it starts, when there is room for its number.

The line under them tells the turn under the mouse. A click on its column, bar or not, runs the block of whenTurnClickedDo: with the SkReportedTurn.
"
Class {
	#name : 'SkBalanceChart',
	#superclass : 'SkPartView',
	#instVars : [
		'report',
		'clickAction',
		'line',
		'columns'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkBalanceChart class >> on: aMatchReport [

	^ self new setReport: aMatchReport
]

{ #category : 'accessing' }
SkBalanceChart class >> plotHeight [

	^ 180
]

{ #category : 'accessing' }
SkBalanceChart class >> plotWidth [
	"The most the bars of a long match take together."

	^ 1080
]

{ #category : 'accessing' }
SkBalanceChart >> columnWidth [
	"The width of a turn's column, its bar and the gap after it: narrower in a long match."

	^ self class plotWidth // (report turns size max: 1) min: 14 max: 4
]

{ #category : 'accessing' }
SkBalanceChart >> columns [
	"The column of each turn, in order: what the mouse points at."

	^ columns
]

{ #category : 'accessing' }
SkBalanceChart >> leadOf: aBalance [
	"Who is ahead, and by how much."

	| lead |
	lead := aBalance rounded.
	lead = 0 ifTrue: [ ^ 'even' ].
	^ '{1} ahead by {2}' format: {
			  (lead > 0
				   ifTrue: [ 'red' ]
				   ifFalse: [ 'blue' ]).
			  lead abs }
]

{ #category : 'accessing' }
SkBalanceChart >> lineText [
	"The line under the bars, as shown."

	^ line text asString
]

{ #category : 'building' }
SkBalanceChart >> newBarOf: aReportedTurn height: aNumber [
	"The bar of a turn: from the middle line up for red, down for blue, round at its far end."

	| isRed width middle radius radii |
	isRed := aReportedTurn after > 0.
	width := self columnWidth - 2.
	middle := self class plotHeight // 2.
	radius := (4 min: width // 2) min: aNumber.
	radii := isRed
		         ifTrue: [
				         BlCornerRadii new
					         topLeft: radius;
					         topRight: radius;
					         bottomLeft: 0;
					         bottomRight: 0;
					         yourself ]
		         ifFalse: [
				         BlCornerRadii new
					         topLeft: 0;
					         topRight: 0;
					         bottomLeft: radius;
					         bottomRight: radius;
					         yourself ].
	^ BlElement new
		  extent: width @ aNumber;
		  position: 1 @ (isRed
					   ifTrue: [ middle - aNumber ]
					   ifFalse: [ middle ]);
		  geometry: (BlRoundedRectangleGeometry cornerRadii: radii);
		  background: (SkBoardMap namedTeamColors at: (isRed
						    ifTrue: [ #red ]
						    ifFalse: [ #blue ]));
		  yourself
]

{ #category : 'building' }
SkBalanceChart >> newColumnOf: aReportedTurn scale: aNumber [
	"The column of a turn, as high as the chart so that a short bar is as easy to point at as a long one."

	| column height |
	height := (aReportedTurn after abs * aNumber) rounded max: 1.
	column := BlElement new
		          extent: self columnWidth @ self class plotHeight;
		          position: aReportedTurn number - 1 * self columnWidth @ 0;
		          addChild: (self newBarOf: aReportedTurn height: height);
		          yourself.
	(report costliestTurns includes: aReportedTurn) ifTrue: [ column addChild: (self newDotOf: aReportedTurn height: height) ].
	^ column
		  addEventHandlerOn: BlMouseEnterEvent do: [ :event |
				  column background: (Color white alpha: 0.12).
				  self show: (self textOf: aReportedTurn) ];
		  addEventHandlerOn: BlMouseLeaveEvent do: [ :event | column background: Color transparent ];
		  addEventHandlerOn: BlClickEvent do: [ :event | clickAction value: aReportedTurn ];
		  yourself
]

{ #category : 'building' }
SkBalanceChart >> newDotOf: aReportedTurn height: aNumber [
	"The dot past the end of the bar of a turn that cost the most."

	| middle |
	middle := self class plotHeight // 2.
	^ BlElement new
		  extent: 8 @ 8;
		  position: self columnWidth - 8 / 2 @ (aReportedTurn after > 0
					   ifTrue: [ middle - aNumber - 11 ]
					   ifFalse: [ middle + aNumber + 3 ]);
		  geometry: BlEllipseGeometry new;
		  background: Color white;
		  yourself
]

{ #category : 'building' }
SkBalanceChart >> newKey [
	"What the bars, the numbers and the dots mean."

	| key |
	key := 'Above the line red is ahead, below it blue is: in HP, danger, statuses and beacons held. Under the bars, the rounds.'.
	report hasLoser ifFalse: [ ^ self note: key ].
	^ self note: ('{1} A dot: a turn that cost {2} the most.' format: {
				   key.
				   report losingTeam name })
]

{ #category : 'building' }
SkBalanceChart >> newPlot [
	"The bars, on each side of the line where the teams are even."

	| most scale width |
	most := report turns inject: 1 into: [ :max :each | max max: each after abs ].
	scale := self class plotHeight // 2 - 12 / most.
	width := self columnWidth * report turns size.
	columns := report turns collect: [ :each | self newColumnOf: each scale: scale ] as: Array.
	^ BlElement new
		  extent: width @ self class plotHeight;
		  addChildren: columns;
		  addChild: (BlElement new
				   extent: width @ 1;
				   position: 0 @ (self class plotHeight // 2);
				   background: SkBattlePanel noteColor;
				   preventMeAndChildrenMouseEvents;
				   yourself);
		  yourself
]

{ #category : 'building' }
SkBalanceChart >> newRounds [
	"The number of each round, under its first turn. One too near the number before it stays out."

	| labels round free |
	labels := OrderedCollection new.
	round := 0.
	free := 0.
	report turns do: [ :each |
			| x |
			x := each number - 1 * self columnWidth.
			(each round > round and: [ x >= free ]) ifTrue: [
					labels add: ((self note: each round printString)
							 position: x @ 0;
							 yourself).
					free := x + 26 ].
			round := each round ].
	^ BlElement new
		  extent: self columnWidth * report turns size + 26 @ TacText lineHeight;
		  addChildren: labels;
		  yourself
]

{ #category : 'initialization' }
SkBalanceChart >> setReport: aMatchReport [

	report := aMatchReport.
	clickAction := [ :turn |  ].
	line := self label: 'Point at a turn to read it. Click it to see the fight from there.'.
	self
		layout: (BlLinearLayout vertical cellSpacing: 6);
		constraintsDo: [ :c |
				c horizontal fitContent.
				c vertical fitContent ];
		addChild: self newKey;
		addChild: self newPlot;
		addChild: self newRounds;
		addChild: line
]

{ #category : 'pointing' }
SkBalanceChart >> show: aString [

	line text: (self label: aString) text
]

{ #category : 'accessing' }
SkBalanceChart >> textOf: aReportedTurn [

	^ '{1}. Before: {2}. After: {3}.' format: {
			  aReportedTurn.
			  (self leadOf: aReportedTurn before).
			  (self leadOf: aReportedTurn after) }
]

{ #category : 'initialization' }
SkBalanceChart >> whenTurnClickedDo: aBlock [
	"aBlock takes the SkReportedTurn of the column clicked."

	clickAction := aBlock
]
