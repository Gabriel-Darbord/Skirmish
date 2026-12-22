"
I am the side panel of a SkBattleView: a few lines of status, a bar of buttons, a few lines of hints on what the buttons and the clicks do now, and the log, of which I show the last lines that fit. The hints come and go with what the person chooses: they are under the buttons, which stay where they are.

I only show what I am told. SkBattleView decides what the lines and buttons say and what the buttons do.

A line wider than me goes on, indented, on the lines below; I cut it between words. A note of the log, such as what an AI said with SkTurn>>say:, is dimmer than the lines around it.
"
Class {
	#name : 'SkBattlePanel',
	#superclass : 'BlElement',
	#instVars : [
		'statusColumn',
		'buttonBar',
		'logColumn',
		'logLines',
		'logLabels',
		'hintColumn'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkBattlePanel class >> indentOfLine: anIndex [
	"How far a line of a wrapped one is indented: every line but the first. Bloc draws no leading spaces, so the indent is a margin."

	^ anIndex = 1
		  ifTrue: [ 0 ]
		  ifFalse: [ 16 ]
]

{ #category : 'accessing' }
SkBattlePanel class >> lineHeight [

	^ TacText lineHeight
]

{ #category : 'accessing' }
SkBattlePanel class >> lineSpacing [

	^ 3
]

{ #category : 'accessing' }
SkBattlePanel class >> maxLogLines [
	"How many lines of the log I show before I have been laid out."

	^ 100
]

{ #category : 'building' }
SkBattlePanel class >> newHeading: aString [
	"Answer the heading of a section of a screen."

	^ BlTextElement new text: (aString asRopedText
			   foreground: Color white;
			   fontSize: 22;
			   yourself)
]

{ #category : 'building' }
SkBattlePanel class >> newLabel: aString [
	"Answer a line of white text."

	^ self newLabel: aString color: Color white
]

{ #category : 'building' }
SkBattlePanel class >> newLabel: aString color: aColor [
	"Answer a line of text, as every line of the game's views."

	^ TacText label: aString color: aColor
]

{ #category : 'building' }
SkBattlePanel class >> newLabelsFor: aString color: aColor [
	"Answer aString as lines of text, wrapped to fit my width."

	^ (self wrap: aString) withIndexCollect: [ :each :index |
			  (self newLabel: each color: aColor)
				  margin: (BlInsets left: (self indentOfLine: index));
				  yourself ]
]

{ #category : 'accessing' }
SkBattlePanel class >> noteColor [
	"The colour of the log's notes: dimmer than the white of its lines."

	^ Color r: 0.6 g: 0.63 b: 0.7
]

{ #category : 'accessing' }
SkBattlePanel class >> padding [

	^ 12
]

{ #category : 'accessing' }
SkBattlePanel class >> textWidth [
	"How wide a line of text may be."

	^ self width - (2 * self padding)
]

{ #category : 'accessing' }
SkBattlePanel class >> width [

	^ 340
]

{ #category : 'wrapping' }
SkBattlePanel class >> widthOf: aString [
	"How wide aString is, drawn as a line of mine, left free to be as wide as it needs."

	^ TacText widthOf: aString
]

{ #category : 'wrapping' }
SkBattlePanel class >> wrap: aString [
	"Cut aString between words into lines that fit my text once indented. A word too wide for a line gets one of its own."

	^ TacText wrap: aString within: self textWidth indent: (self indentOfLine: 2)
]

{ #category : 'showing' }
SkBattlePanel >> addButton: aString selected: aBoolean do: aBlock [

	self putButton: (TacButton label: aString selected: aBoolean do: aBlock)
]

{ #category : 'showing' }
SkBattlePanel >> addLogLine: aString [
	"Keep aString in the log, and show it under the last lines that fit."

	self addToLog: aString color: Color white
]

{ #category : 'showing' }
SkBattlePanel >> addLogNote: aString [
	"Keep aString in the log, and show it dimmer than the lines around it."

	self addToLog: aString color: self class noteColor
]

{ #category : 'showing' }
SkBattlePanel >> addQuietButton: aString do: aBlock [
	"A button dimmer than the others: what it stands for cannot be done now."

	self putButton: (TacButton quietLabel: aString do: aBlock)
]

{ #category : 'private' }
SkBattlePanel >> addToLog: aString color: aColor [

	| labels |
	logLines add: aString.
	labels := self class newLabelsFor: aString color: aColor.
	logLabels addAll: labels.
	logColumn addChildren: labels.
	[ logColumn childrenCount > self logLinesThatFit ] whileTrue: [ logColumn removeChildAt: 1 ]
]

{ #category : 'accessing' }
SkBattlePanel >> buttonNames [

	^ buttonBar children collect: [ :each | each label ]
]

{ #category : 'accessing' }
SkBattlePanel >> buttons [

	^ buttonBar children
]

{ #category : 'showing' }
SkBattlePanel >> dimButtons [
	"Show that the buttons do nothing for now. They keep their places, and I show them clear again as they are next added."

	buttonBar opacity: 0.4
]

{ #category : 'accessing' }
SkBattlePanel >> hintLines [

	^ hintColumn children collect: [ :each | each text asString ]
]

{ #category : 'initialization' }
SkBattlePanel >> initialize [
	"The buttons wrap onto another line when they are too many or too wide for one. A flow layout has no spacing: each button has a margin."

	super initialize.
	logLines := OrderedCollection new.
	logLabels := OrderedCollection new.
	statusColumn := self newColumn.
	buttonBar := BlElement new
		             layout: BlFlowLayout horizontal;
		             constraintsDo: [ :c |
				             c horizontal matchParent.
				             c vertical fitContent ];
		             yourself.
	hintColumn := self newColumn.
	logColumn := self newColumn.
	logColumn
		clipChildren: true;
		constraintsDo: [ :c | c vertical matchParent ];
		addEventHandlerOn: BlElementExtentChangedEvent do: [ :event | self refreshLog ].
	self
		layout: (BlLinearLayout vertical cellSpacing: 12);
		padding: (BlInsets all: self class padding);
		background: (Color r: 0.1 g: 0.1 b: 0.13);
		constraintsDo: [ :c |
				c horizontal exact: self class width.
				c vertical matchParent ];
		addChildren: {
				statusColumn.
				buttonBar.
				hintColumn.
				logColumn }
]

{ #category : 'accessing' }
SkBattlePanel >> logLabels [
	"The text elements of the log so far, wrapped lines each in its own, shown or not."

	^ logLabels copy
]

{ #category : 'accessing' }
SkBattlePanel >> logLines [
	"Every line of the log so far, shown or not, each as it was added, before it was wrapped."

	^ logLines copy
]

{ #category : 'showing' }
SkBattlePanel >> logLinesThatFit [
	"How many lines fit in the log column. The column's layout puts its spacing before every line, the first one included. Before its first layout the column has no height, and I keep up to maxLogLines."

	logColumn height isZero ifTrue: [ ^ self class maxLogLines ].
	^ logColumn height // (self class lineHeight + self class lineSpacing) max: 1
]

{ #category : 'initialization' }
SkBattlePanel >> newColumn [

	^ BlElement new
		  layout: (BlLinearLayout vertical cellSpacing: self class lineSpacing);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  yourself
]

{ #category : 'initialization' }
SkBattlePanel >> newLabel: aString [

	^ self class newLabel: aString
]

{ #category : 'private' }
SkBattlePanel >> putButton: aButton [

	buttonBar addChild: (aButton
			 margin: (BlInsets
					  top: 0
					  right: 6
					  bottom: 6
					  left: 0);
			 yourself)
]

{ #category : 'showing' }
SkBattlePanel >> refreshLog [
	"Show the last lines of the log that fit, after the log column changed size."

	logColumn removeChildren.
	logColumn addChildren: (logLabels last: (logLabels size min: self logLinesThatFit))
]

{ #category : 'showing' }
SkBattlePanel >> removeButtons [

	buttonBar removeChildren.
	buttonBar opacity: 1
]

{ #category : 'showing' }
SkBattlePanel >> showHints: aCollectionOfStrings [
	"Show under the buttons what the buttons and the clicks do now."

	hintColumn removeChildren.
	hintColumn addChildren: (aCollectionOfStrings flatCollect: [ :each | self class newLabelsFor: each color: Color white ])
]

{ #category : 'showing' }
SkBattlePanel >> showLog: aCollectionOfStrings [
	"Replace the log with aCollectionOfStrings."

	logLines := OrderedCollection new.
	logLabels := OrderedCollection new.
	logColumn removeChildren.
	aCollectionOfStrings do: [ :each | self addLogLine: each ]
]

{ #category : 'showing' }
SkBattlePanel >> showStatus: aCollectionOfStrings [

	statusColumn removeChildren.
	statusColumn addChildren: (aCollectionOfStrings flatCollect: [ :each | self class newLabelsFor: each color: Color white ])
]

{ #category : 'accessing' }
SkBattlePanel >> statusLines [

	^ statusColumn children collect: [ :each | each text asString ]
]

{ #category : 'accessing' }
SkBattlePanel >> visibleLogLines [
	"The lines of the log drawn whole inside the panel, as of the last layout."

	^ logColumn children
		  select: [ :each | each position y >= 0 and: [ each position y + each height <= logColumn height ] ]
		  thenCollect: [ :each | each text asString ]
]
