"
I ask a person what their side must decide now in the draft of a match: whom to ban, whom to field next, or where their three fighters start. I show the draft as a coach would see it, on its SkDraftSheet: both teams, without the AIs of the other, and nothing of what the other side decided at the same step.

To ban or to pick is a click on a button next to the character. To place, a person clicks a fighter, then the cell where it starts; on another fighter, the two change places. The fighters stand on the map's start cells at first.

Once the person has decided, I run a block, whenDecidedDo:. The one of whenLeftDo: runs when they leave the rest of the draft to their team's coach. SkGameView then has the other side decide, and shows a new view of the draft, or the fight.

	(SkDraftView on: aMatchDraft for: #red) whenDecidedDo: [ ... ]; whenLeftDo: [ ... ]
"
Class {
	#name : 'SkDraftView',
	#superclass : 'SkPartView',
	#instVars : [
		'draft',
		'side',
		'decidedAction',
		'leaveAction',
		'sheet',
		'cells',
		'held',
		'board'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkDraftView class >> on: aMatchDraft for: aSide [
	"aSide must have something to decide now in aMatchDraft."

	^ self new setDraft: aMatchDraft side: aSide
]

{ #category : 'deciding' }
SkDraftView >> ban: aNameOrNil [

	draft ban: aNameOrNil by: side.
	decidedAction value
]

{ #category : 'accessing' }
SkDraftView >> board [
	"The board where the person places their fighters, or nil at another step."

	^ board
]

{ #category : 'accessing' }
SkDraftView >> cells [
	"Where the person's fighters start now, in the order of their picks."

	^ cells
]

{ #category : 'placing' }
SkDraftView >> clickCell: aCell [
	"Take the fighter of aCell; or put the one taken there, in exchange for the fighter who has that cell. A cell outside the zone does nothing."

	| index |
	(sheet startCells includes: aCell) ifFalse: [ ^ self ].
	index := cells indexOf: aCell.
	held
		ifNil: [
				index = 0 ifTrue: [ ^ self ].
				held := index ]
		ifNotNil: [
				index = 0 ifFalse: [ cells at: index put: (cells at: held) ].
				cells at: held put: aCell.
				held := nil ].
	self showFighters
]

{ #category : 'placing' }
SkDraftView >> fightersFor: someCharacters on: aSide at: someCells [

	^ someCharacters
		  with: someCells
		  collect: [ :each :cell | each fighterNamed: (draft match fighterNameOf: each on: aSide) team: aSide at: cell ]
]

{ #category : 'building' }
SkDraftView >> newHeader [
	"What to decide, and the buttons that do not depend on a character. Placing, also that the enemies may stand elsewhere."

	| buttons question |
	buttons := OrderedCollection new.
	draft step = #ban ifTrue: [ buttons add: (TacButton label: 'Ban nobody' do: [ self ban: nil ]) ].
	draft step = #place ifTrue: [ buttons add: (TacButton label: 'Start the fight' do: [ self place ]) ].
	buttons add: (TacButton quietLabel: 'Leave the rest to ' , self team coach name do: [ leaveAction value ]).
	question := self row: { (self label: self question) } , buttons.
	draft step = #place ifFalse: [ ^ question ].
	^ self column: {
			  question.
			  (self note:
				   ('{1} places its fighters at the same time: they may not start where you see them.' format: { self otherTeam name })) }
]

{ #category : 'building' }
SkDraftView >> newPlacingBoard [
	"The map with the fighters of both sides on its start cells. The person moves their own."

	| viewport |
	cells := sheet mapStarts copy.
	board := SkBoardElement new
		         whenCellClickedDo: [ :cell | self clickCell: cell ];
		         yourself.
	self showFighters.
	viewport := board newViewportRotatedBy: [ board rotateIn: viewport ].
	^ viewport
]

{ #category : 'building' }
SkDraftView >> newRowOf: aCharacter side: aSide [
	"Its figure, its name, its kit and its build, and what a person can do with it now, or what became of it."

	^ self row: {
			  ((SkArt figureOf: aCharacter kitName team: (SkBoardMap namedTeamColors at: aSide)) asElementOfHeight: 56).
			  ((self column: {
					    (self label: ('{1}, {2}' format: {
								      aCharacter name.
								      aCharacter kitName })).
					    (self note: aCharacter build printString) }) constraintsDo: [ :c | c horizontal exact: 340 ]).
			  (self newStateOf: aCharacter) }
]

{ #category : 'building' }
SkDraftView >> newStateOf: aCharacter [
	"A button to ban it or to pick it, when the person may, else what became of it."

	(sheet banned includes: aCharacter) ifTrue: [ ^ self note: 'Banned' ].
	((sheet picks includes: aCharacter) or: [ sheet enemyPicks includes: aCharacter ]) ifTrue: [ ^ self label: 'Fights' ].
	(draft step = #ban and: [ sheet enemies includes: aCharacter ]) ifTrue: [
		^ TacButton label: 'Ban' do: [ self ban: aCharacter name ] ].
	(draft step = #pick and: [ sheet choices includes: aCharacter ]) ifTrue: [
		^ TacButton label: 'Pick' do: [ self pick: aCharacter name ] ].
	^ self note: ''
]

{ #category : 'building' }
SkDraftView >> newTeam: aTeam side: aSide characters: someCharacters [

	^ self column: { (self label: ('{1} ({2})' format: {
					    aTeam name.
					    aSide })) } , (someCharacters collect: [ :each | self newRowOf: each side: aSide ])
]

{ #category : 'building' }
SkDraftView >> newTeams [
	"Both teams side by side, the person's first."

	^ BlElement new
		  layout: (BlLinearLayout horizontal cellSpacing: 48);
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical fitContent ];
		  addChild: (self newTeam: self team side: side characters: sheet allies);
		  addChild: (self newTeam: self otherTeam side: (SkMatch sideAgainst: side) characters: sheet enemies);
		  yourself
]

{ #category : 'accessing' }
SkDraftView >> otherTeam [

	^ draft teamOf: (SkMatch sideAgainst: side)
]

{ #category : 'deciding' }
SkDraftView >> pick: aName [

	draft pick: aName by: side.
	decidedAction value
]

{ #category : 'deciding' }
SkDraftView >> place [
	"The fighters start where they stand now."

	draft place: cells by: side.
	decidedAction value
]

{ #category : 'accessing' }
SkDraftView >> question [
	"What the person must decide now."

	draft step = #ban ifTrue: [ ^ 'Ban a character of {1}: it will not fight.' format: { self otherTeam name } ].
	draft step = #pick ifTrue: [
			^ 'Pick a fighter: number {1} of {2}.' format: {
					  (sheet picks size + 1).
					  SkTeam fightersPerTeam } ].
	^ 'Place your fighters: click one, then the cell where it starts. On another fighter, they change places.'
]

{ #category : 'initialization' }
SkDraftView >> setDraft: aMatchDraft side: aSide [

	draft := aMatchDraft.
	side := aSide.
	decidedAction := [ ].
	leaveAction := [ ].
	sheet := draft sheetFor: side.
	self
		layout: (BlLinearLayout vertical cellSpacing: 16);
		padding: (BlInsets all: 24);
		constraintsDo: [ :c |
				c horizontal matchParent.
				c vertical matchParent ];
		addChild: self newHeader;
		addChild: (draft step = #place
				 ifTrue: [ self newPlacingBoard ]
				 ifFalse: [ self newTeams ])
]

{ #category : 'placing' }
SkDraftView >> showFighters [
	"Draw the fighters where they start now, and the cells where the one taken may go. The enemies are on the map's start cells: nobody knows yet whether their coach moves them."

	| other battle |
	other := SkMatch sideAgainst: side.
	battle := SkBattle
		          terrain: sheet terrain
		          fighters:
		          (self fightersFor: sheet picks on: side at: cells)
		          , (self fightersFor: sheet enemyPicks on: other at: sheet enemyMapStarts).
	board map: (SkPlacingMap battle: battle zone: sheet startCells).
	board showSelection:
		(held ifNotNil: [ :index | board map entityNamed: (draft match fighterNameOf: (sheet picks at: index) on: side) ])
]

{ #category : 'accessing' }
SkDraftView >> team [
	"The person's team."

	^ draft teamOf: side
]

{ #category : 'initialization' }
SkDraftView >> whenDecidedDo: aBlock [
	"Run aBlock once the person has decided."

	decidedAction := aBlock
]

{ #category : 'initialization' }
SkDraftView >> whenLeftDo: aBlock [
	"Run aBlock when the person leaves the rest of the draft to their team's coach."

	leaveAction := aBlock
]
