"
I am the team builder: I show an SkTeamDraft and change it. At the top, the team's name, Save, and what the team lacks to fight; under them, a card for each character: its figure and name, its kit and its AI, which a click changes to the next, what it would be in a fight, the spells of its kit to pick, and the points of its attributes.

A click changes the draft and shows again the card it changed, and the status; typing in a name shows the status only, so that its field keeps the keyboard. Save writes the team's method (SkTeamDraft>>save).

	SkTeamBuilder on: (SkTeamDraft newIn: #MyTeams package: 'MyAIs')
"
Class {
	#name : 'SkTeamBuilder',
	#superclass : 'BlElement',
	#instVars : [
		'draft',
		'status',
		'cards',
		'saveLine'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkTeamBuilder class >> cardColor [

	^ Color r: 0.15 g: 0.15 b: 0.19
]

{ #category : 'accessing' }
SkTeamBuilder class >> hintOf: anAttribute [
	"What anAttribute gives, in a word or two: the card shows the numbers."

	^ {
		  (#vitality -> 'hit points').
		  (#power -> 'damage').
		  (#wisdom -> 'healing').
		  (#agility -> 'initiative').
		  (#reach -> 'range') } asDictionary at: anAttribute ifAbsent: [ '' ]
]

{ #category : 'instance creation' }
SkTeamBuilder class >> on: aDraft [

	^ self new setDraft: aDraft
]

{ #category : 'accessing' }
SkTeamBuilder class >> problemColor [

	^ Color r: 0.95 g: 0.65 b: 0.35
]

{ #category : 'accessing' }
SkTeamBuilder class >> readyColor [

	^ Color r: 0.55 g: 0.85 b: 0.55
]

{ #category : 'building' }
SkTeamBuilder >> button: aLabel of: aCharacterDraft do: aBlock [

	^ self
		  button: aLabel
		  selected: false
		  enabled: true
		  of: aCharacterDraft
		  do: aBlock
]

{ #category : 'building' }
SkTeamBuilder >> button: aLabel selected: isSelected enabled: isEnabled of: aCharacterDraft do: aBlock [
	"A button that changes aCharacterDraft with aBlock, then shows its card again. A button that cannot change it is dim and does nothing."

	isEnabled ifFalse: [ ^ TacButton disabledLabel: aLabel ].
	^ TacButton label: aLabel selected: isSelected do: [
			  aBlock value.
			  self showCardOf: aCharacterDraft ]
]

{ #category : 'accessing' }
SkTeamBuilder >> cards [
	"The card of each character, in the order of the draft's."

	^ cards
]

{ #category : 'building' }
SkTeamBuilder >> column: someElements [

	^ BlElement new
		  layout: (BlLinearLayout vertical cellSpacing: 8);
		  constraintsDo: [ :c |
				  c horizontal fitContent.
				  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]

{ #category : 'accessing' }
SkTeamBuilder >> draft [

	^ draft
]

{ #category : 'updating' }
SkTeamBuilder >> fillCardOf: aCharacterDraft [
	"Fill the card of aCharacterDraft as it is now. The spells take the width of the longest line a spell can have."

	(cards at: (draft characters indexOf: aCharacterDraft))
		removeChildren;
		addChild: (self fixed: (self identityOf: aCharacterDraft) width: 200);
		addChild: (self fixed: (self spellsOf: aCharacterDraft) width: 420);
		addChild: (self pointsOf: aCharacterDraft)
]

{ #category : 'building' }
SkTeamBuilder >> fixed: anElement width: aWidth [
	"anElement in a box aWidth wide, so that what follows it lines up from row to row."

	^ BlElement new
		  layout: BlLinearLayout horizontal;
		  constraintsDo: [ :c |
				  c horizontal exact: aWidth.
				  c vertical fitContent ];
		  addChild: anElement;
		  yourself
]

{ #category : 'building' }
SkTeamBuilder >> identityOf: aCharacterDraft [
	"Its figure, its name, its kit and its AI, and what it would be in a fight."

	| fighter |
	fighter := aCharacterDraft fighter.
	^ self column: {
			  ((SkArt figureOf: aCharacterDraft kitName team: (SkBoardMap namedTeamColors at: #red)) asElementOfHeight: 72).
			  (TacTextField text: aCharacterDraft name width: 180 whenChangedDo: [ :aString |
					   aCharacterDraft name: aString.
					   self noteChange ]).
			  (self row: {
					   (self fixed: (self label: 'Class') width: 40).
					   (self button: aCharacterDraft kitName of: aCharacterDraft do: [ aCharacterDraft nextKit ]) }).
			  (self row: {
					   (self fixed: (self label: 'AI') width: 40).
					   (self button: aCharacterDraft aiClass name of: aCharacterDraft do: [ aCharacterDraft nextAI ]) }).
			  (self note: ('HP {1}, initiative {2}, MP {3}' format: {
						    fighter maxHp.
						    fighter initiative.
						    fighter maxMp })) }
]

{ #category : 'building' }
SkTeamBuilder >> label: aString [

	^ SkBattlePanel newLabel: aString
]

{ #category : 'building' }
SkTeamBuilder >> newCard [

	^ BlElement new
		  layout: (BlLinearLayout horizontal cellSpacing: 32);
		  padding: (BlInsets all: 16);
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 10);
		  background: self class cardColor;
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  yourself
]

{ #category : 'building' }
SkTeamBuilder >> newHeader [
	"The team's name, and Save."

	^ self row: {
			  (self label: 'Team').
			  (TacTextField text: draft name width: 260 whenChangedDo: [ :aString |
					   draft name: aString.
					   self noteChange ]).
			  (TacButton label: 'Save' do: [ self save ]) }
]

{ #category : 'building' }
SkTeamBuilder >> note: aString [

	^ SkBattlePanel newLabel: aString color: SkBattlePanel noteColor
]

{ #category : 'updating' }
SkTeamBuilder >> noteChange [
	"The draft changed: what Save would write and what the team lacks may have changed too."

	saveLine := ''.
	self showStatus
]

{ #category : 'building' }
SkTeamBuilder >> pointsOf: aCharacterDraft [
	"Each attribute with its points, and buttons to take one off or add one."

	^ self column: { (self note: ('Points: {1} of {2} left' format: {
					    aCharacterDraft pointsLeft.
					    SkBuild points })) } , (SkBuild attributeNames collect: [ :each |
				   self row: {
						   (self fixed: (self label: each capitalized) width: 60).
						   (self
							    button: '-'
							    selected: false
							    enabled: (aCharacterDraft canLower: each)
							    of: aCharacterDraft
							    do: [ aCharacterDraft lower: each ]).
						   (self label: (aCharacterDraft pointsIn: each) printString).
						   (self
							    button: '+'
							    selected: false
							    enabled: (aCharacterDraft canRaise: each)
							    of: aCharacterDraft
							    do: [ aCharacterDraft raise: each ]).
						   (self note: (self class hintOf: each)) } ])
]

{ #category : 'building' }
SkTeamBuilder >> row: someElements [

	^ BlElement new
		  layout: (BlLinearLayout horizontal
				   cellSpacing: 8;
				   alignCenterLeft;
				   yourself);
		  constraintsDo: [ :c |
				  c horizontal fitContent.
				  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]

{ #category : 'actions' }
SkTeamBuilder >> save [
	"Write the team's method and say where, or say why not."

	draft saveProblems
		ifEmpty: [
				draft save.
				saveLine := 'Saved in {1}.' format: { draft methodName } ]
		ifNotEmpty: [ :problems | saveLine := 'Not saved: {1}.' format: { problems first } ].
	self showStatus
]

{ #category : 'initialization' }
SkTeamBuilder >> setDraft: aDraft [

	draft := aDraft.
	saveLine := ''.
	status := self column: #(  ).
	cards := draft characters collect: [ :each | self newCard ] as: Array.
	self
		layout: (BlLinearLayout vertical cellSpacing: 16);
		padding: (BlInsets all: 40);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical fitContent ];
		addChild: self newHeader;
		addChild: status;
		addChildren: cards.
	draft characters do: [ :each | self fillCardOf: each ].
	self showStatus
]

{ #category : 'updating' }
SkTeamBuilder >> showCardOf: aCharacterDraft [
	"Show aCharacterDraft again in its card, as it is now, and the status."

	self fillCardOf: aCharacterDraft.
	self noteChange
]

{ #category : 'updating' }
SkTeamBuilder >> showStatus [
	"What Save did, or where it writes the team's method, and whether it rewrites code it did not write; then whether the team can fight, or what keeps it from fighting."

	| problems |
	problems := draft problems.
	status
		removeChildren;
		addChild: (self note: (saveLine ifEmpty: [ 'Save writes {1}.' format: { draft methodName } ])).
	draft rewritesCode ifTrue: [
			status addChild: (SkBattlePanel
					 newLabel: 'Save rewrites this method its own way: its comments, and what the builder cannot show, will be lost.'
					 color: self class problemColor) ].
	problems
		ifEmpty: [ status addChild: (SkBattlePanel newLabel: 'The team can fight.' color: self class readyColor) ]
		ifNotEmpty: [ problems do: [ :each | status addChild: (SkBattlePanel newLabel: each color: self class problemColor) ] ]
]

{ #category : 'building' }
SkTeamBuilder >> spellsOf: aCharacterDraft [
	"The spells of its kit, each with a button that picks or drops it, and what it does with the build as it is."

	| build |
	build := aCharacterDraft build.
	^ self column: { (self note: ('Spells: {1} of {2} picked' format: {
					    aCharacterDraft spellNames size.
					    SkBuild spellsPerCharacter })) } , (aCharacterDraft kit spells collect: [ :each |
				   self row: {
						   (self
							    fixed: (self
									     button: each name
									     selected: (aCharacterDraft picks: each name)
									     enabled: (aCharacterDraft canPick: each name)
									     of: aCharacterDraft
									     do: [ aCharacterDraft toggle: each name ])
							    width: 110).
						   (self note: (build boost: each) summary) } ])
]
