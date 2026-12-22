Class {
	#name : 'SkBattlePanelTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'tests' }
SkBattlePanelTest >> testAWordTooWideForALineGetsOneOfItsOwn [

	| word |
	word := String new: 80 withAll: $m.
	self assert: (SkBattlePanel wrap: 'a ' , word , ' b') equals: {
			'a'.
			word.
			'b' }.
	self assert: (SkBattlePanel wrap: '') equals: #( '' )
]

{ #category : 'tests' }
SkBattlePanelTest >> testButtonDoesItsActionWhenClicked [

	| panel clicked |
	clicked := OrderedCollection new.
	panel := SkBattlePanel new.
	panel
		addButton: 'One' selected: true do: [ clicked add: 1 ];
		addButton: 'Two' selected: false do: [ clicked add: 2 ].
	space root addChild: panel.
	space settle.
	panel buttons second eventSimulator click.
	self assert: clicked asArray equals: #( 2 ).
	self assert: panel buttonNames asArray equals: #( 'One' 'Two' )
]

{ #category : 'tests' }
SkBattlePanelTest >> testButtonsTooWideForALineWrap [
	"Every button stays within the panel, or a person could not end their turn."

	| panel |
	panel := SkBattlePanel new.
	#( 'Move' 'Shadowstep' 'Shadowstep' 'Shadowstep' 'End turn' ) do: [ :each | panel addButton: each selected: false do: [ ] ].
	space root addChild: panel.
	space settle.
	panel buttons do: [ :each | self assert: each bounds right <= SkBattlePanel textWidth ].
	self assert: panel buttons last position y > panel buttons first position y
]

{ #category : 'tests' }
SkBattlePanelTest >> testDimmedButtonsAreClearAgainWhenNewOnesCome [

	| panel bar |
	panel := SkBattlePanel new.
	panel addButton: 'One' selected: false do: [ ].
	bar := panel buttons first parent.
	panel dimButtons.
	self assert: bar opacity < 1.
	self assert: panel buttonNames asArray equals: #( 'One' ).
	panel removeButtons.
	self assert: bar opacity equals: 1
]

{ #category : 'tests' }
SkBattlePanelTest >> testEveryLineIsAsHighAsItsFont [
	"Lines are measured by their font, not their glyphs: a line of small letters is as high as any, and its text sits on the same baseline."

	#( 'enemy' 'Dee' 'Ann loses 5 HP, 9 left' ) do: [ :each |
			| label |
			label := SkBattlePanel newLabel: each.
			label constraintsDo: [ :c | c vertical fitContent ].
			label measure: BlExtentMeasurementSpec unspecified.
			self assert: label measuredHeight equals: SkBattlePanel lineHeight ]
]

{ #category : 'tests' }
SkBattlePanelTest >> testLogShowsTheNewestLinesThatFit [

	| panel lines visible |
	panel := SkBattlePanel new.
	lines := (1 to: 60) collect: [ :each | 'line ' , each printString ].
	lines do: [ :each | panel addLogLine: each ].
	space extent: 340 @ 400.
	space root addChild: panel.
	space settle.
	visible := panel visibleLogLines asArray.
	self assert: visible size < lines size.
	self assert: visible equals: (lines last: visible size) asArray.
	panel addLogLine: 'line 61'.
	space settle.
	self assert: panel visibleLogLines last equals: 'line 61'.
	space extent: 340 @ 250.
	space settle.
	self assert: panel visibleLogLines size < visible size.
	self assert: panel visibleLogLines last equals: 'line 61'.
	self assert: panel logLines size equals: 61
]

{ #category : 'tests' }
SkBattlePanelTest >> testLongLinesWrapBetweenWords [

	| line lines labels |
	line := 'Cid follows rule 1: an enemy is in range of Strike -> cast Strike on the weakest enemy in range of Strike'.
	lines := SkBattlePanel wrap: line.
	self assert: lines size equals: 2.
	self assert: lines first , ' ' , lines second equals: line.
	self assert: (SkBattlePanel widthOf: lines first , ' ' , (lines second substrings: ' ') first) > SkBattlePanel textWidth.
	labels := SkBattlePanel newLabelsFor: line color: Color white.
	self assert: (labels collect: [ :each | each margin left ] as: Array) equals: #( 0 16 ).
	labels do: [ :each | self assert: each margin left + (SkBattlePanel widthOf: each text asString) <= SkBattlePanel textWidth ]
]

{ #category : 'tests' }
SkBattlePanelTest >> testNotesAreDimmerThanTheLinesOfTheLog [

	| panel |
	panel := SkBattlePanel new.
	panel
		addLogLine: 'Ann ends the turn';
		addLogNote: 'Bob follows rule 3: always -> end the turn'.
	self assert: (panel logLabels collect: [ :each | self colorOf: each ] as: Array) equals: {
			Color white.
			SkBattlePanel noteColor }
]

{ #category : 'tests' }
SkBattlePanelTest >> testRemoveButtons [

	| panel |
	panel := SkBattlePanel new.
	panel addButton: 'One' selected: true do: [ ].
	panel removeButtons.
	self assertEmpty: panel buttons
]

{ #category : 'tests' }
SkBattlePanelTest >> testShowStatusReplacesTheLines [

	| panel |
	panel := SkBattlePanel new.
	panel showStatus: #( 'one' 'two' ).
	panel showStatus: #( 'three' ).
	self assert: panel statusLines asArray equals: #( 'three' )
]

{ #category : 'tests' }
SkBattlePanelTest >> testTheHintsAreUnderTheButtonsWhichKeepTheirPlaces [

	| panel place |
	panel := SkBattlePanel new.
	panel
		showStatus: #( 'one' );
		addButton: 'Two' selected: false do: [ ].
	space root addChild: panel.
	space settle.
	place := panel buttons first boundsInSpace.
	panel showHints: #( 'three' 'four' ).
	space settle.
	self assert: panel hintLines asArray equals: #( 'three' 'four' ).
	self assert: panel buttons first boundsInSpace equals: place
]

{ #category : 'tests' }
SkBattlePanelTest >> testTheLogAndTheStatusWrapLongLines [

	| panel line |
	panel := SkBattlePanel new.
	line := 'Cid follows rule 1: an enemy is in range of Strike -> cast Strike on the weakest enemy in range of Strike'.
	panel
		addLogLine: 'short';
		addLogLine: line;
		showStatus: { line }.
	self assert: panel logLines asArray equals: {
			'short'.
			line }.
	self assert: (panel logLabels collect: [ :each | each text asString ] as: Array) equals: { 'short' } , (SkBattlePanel wrap: line).
	self assert: panel statusLines asArray equals: (SkBattlePanel wrap: line)
]

{ #category : 'tests' }
SkBattlePanelTest >> testWrappedLinesCountAsLinesThatFit [

	| panel line |
	panel := SkBattlePanel new.
	line := 'Cid follows rule 1: an enemy is in range of Strike -> cast Strike on the weakest enemy in range of Strike'.
	30 timesRepeat: [ panel addLogNote: line ].
	space extent: 340 @ 400.
	space root addChild: panel.
	space settle.
	self assert: panel visibleLogLines size equals: panel logLinesThatFit.
	self assert: panel visibleLogLines last equals: (SkBattlePanel wrap: line) last
]

{ #category : 'tests' }
SkBattlePanelTest >> testWrappedLinesFitOnceIndented [
	"Short words fill each line to within a word of its limit, so an indent left out of the limit would show."

	| lines |
	lines := SkBattlePanel wrap:
		         (String new: 400 streamContents: [ :stream | 200 timesRepeat: [ stream nextPutAll: 'a ' ] ]) trimRight.
	self assert: lines size > 2.
	lines withIndexDo: [ :each :index |
		self assert: (SkBattlePanel indentOfLine: index) + (SkBattlePanel widthOf: each) <= SkBattlePanel textWidth ]
]
