"
I show a battle: its board on the left, in a viewport that zooms it to fit, and a SkBattlePanel on the right. Each fighter is drawn as the figure of its kit (see SkFigures).

I change the battle only through `SkBattle>>apply:` and `SkBattle>>play`, and I show what changed by playing back the events they answer, in order. Each event says how it is logged with a `logOn:` extension method, and how it is shown with `playOn:`: a step, a push, a pull or a leap slides the fighter. The log shows, dimmer, what each AI said of its choice. A slide pauses the playback; its end resumes it. Once all is played back, the AIs act if their turn has come, each turn on a frame of its own. If playing back fails, I show the battle as it is, and the turn starts afresh with Move chosen.

In a battle with aims, the panel says what the side shown must do (orderLines).

When the battle waits for a person, and all is played back, the board outlines the current fighter. The panel's buttons choose Move or a spell, and the board tints the cells where the battle accepts that action. A click on a cell does the chosen action there. The battle judges every action, and I show the reason of a rejected one until the next action.

```
SkBattleView exampleAgainstAIs
SkBattleView exampleFightWithHealers
SkBattleView exampleMatch
```

`on:` builds me; `start` plays back. Shown in a space, my fighters slide; not shown, a slide ends at once.
"
Class {
	#name : 'SkBattleView',
	#superclass : 'BlElement',
	#instVars : [
		'battle',
		'board',
		'pending',
		'isPlaying',
		'isSliding',
		'rejection',
		'viewport',
		'panel',
		'endOffers',
		'endNotes',
		'isTurnDue',
		'isDetached',
		'viewer',
		'isBoardStale',
		'isLogStale',
		'floats',
		'prologue'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'examples' }
SkBattleView class >> exampleAgainstAIs [
	"Play Ann against the sample AIs of the three others: choose Move or a spell in the panel, then click a tinted cell."

	<example>
	| battle |
	battle := SkBattle exampleStart.
	battle control: 'Ann' with: TacHumanController new.
	^ (self on: battle) openAndStart
]

{ #category : 'examples' }
SkBattleView class >> exampleFightWithHealers [
	"Watch the sample AIs of SkBattle class>>exampleWithHealer fight: two strikers and a healer on each side."

	<example>
	^ (self on: SkBattle exampleWithHealer) openAndStart
]

{ #category : 'examples' }
SkBattleView class >> exampleMatch [
	"Watch a match of the arena between two sample teams."

	<example>
	^ (self on: (SkMatch red: SkTeam trio blue: SkTeam arcane on: SkArenaMap ford) newBattle) openAndStart
]

{ #category : 'instance creation' }
SkBattleView class >> on: aBattle [

	^ self new setBattle: aBattle
]

{ #category : 'actions' }
SkBattleView >> act: anAction [
	"Apply anAction and play back what happened. Once all is played back, the AIs act if their turn has come. The notes of the AI that played before stay: the person may still read them."

	rejection := nil.
	self playBack: (battle apply: anAction)
]

{ #category : 'panel' }
SkBattleView >> actionLine [
	"What a click does now, or that it can do nothing."

	board reachableCells ifEmpty: [
		^ self chosenSpell ifNil: [ 'Nowhere to move now.' ] ifNotNil: [ :spell | 'Nowhere to cast {1} now.' format: { spell } ] ].
	^ self chosenSpell
		  ifNil: [ 'Click a tinted cell to move there.' ]
		  ifNotNil: [ :spell | 'Click a tinted cell to cast {1} there.' format: { spell } ]
]

{ #category : 'playing' }
SkBattleView >> awaitPerson [

	board showSelection: (board map entityNamed: battle currentFighter name).
	self refreshPanel
]

{ #category : 'accessing' }
SkBattleView >> battle [

	^ battle
]

{ #category : 'accessing' }
SkBattleView >> board [

	^ board
]

{ #category : 'actions' }
SkBattleView >> chooseSpell: aNameOrNil [
	"The person chose to cast the spell named aNameOrNil, or to move when it is nil. The board tints where it may go."

	self isWaitingForPerson ifFalse: [ ^ self ].
	board map chooseSpell: aNameOrNil.
	self awaitPerson
]

{ #category : 'accessing' }
SkBattleView >> chosenSpell [
	"The name of the spell a click casts, or nil when a click moves."

	^ board map chosenSpell
]

{ #category : 'actions' }
SkBattleView >> clickCell: aCell [
	"A person clicked aCell: do the chosen action there."

	self isWaitingForPerson ifFalse: [ ^ self ].
	self act: (board map actionOf: battle currentFighter at: aCell)
]

{ #category : 'playing' }
SkBattleView >> drawBoard [
	"Redraw the board, if what it shows changed since it was drawn: the notes, a beacon, or, in fog, what the side shown sees."

	isBoardStale ifFalse: [ ^ self ].
	isBoardStale := false.
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> drawLog [
	"Show the log again, if the side shown changed since it was shown (see viewer:)."

	isLogStale ifFalse: [ ^ self ].
	isLogStale := false.
	self showWholeLog
]

{ #category : 'accessing' }
SkBattleView >> endOffers [
	"The buttons offered once the fight is over, as name -> block."

	^ endOffers copy
]

{ #category : 'actions' }
SkBattleView >> endTurn [
	"End the person's turn. The notes of the AI that played before go with it."

	self isWaitingForPerson ifFalse: [ ^ self ].
	self forgetNotes.
	self act: (SkEndTurn fighter: battle currentFighter name)
]

{ #category : 'effects' }
SkBattleView >> float: aString color: aColor over: aName [
	"Float aString up from the badge of the fighter named aName, in a dark pill, fading, over five steps of the board. It holds nothing back. It floats in the viewport, above the board, which rebuilds itself as badges change. Nothing floats over a fighter the board does not draw, or without animation."

	| entity anchor pill |
	board isAnimated ifFalse: [ ^ self ].
	entity := board map entities detect: [ :each | each name = aName ] ifNone: [ ^ self ].
	(board isDrawing: entity) ifFalse: [ ^ self ].
	anchor := (board localPointToParent: (board floatAnchorOf: entity))
	          - (aString size * 6 + 10 @ (22 + ((floats occurrencesOf: aName) * 30))).
	floats add: aName.
	pill := self newFloat: aString color: aColor.
	pill position: anchor.
	viewport addChild: pill.
	pill addAnimation: (BlNumberTransition new
			 from: 0;
			 to: 1;
			 duration: board stepDuration * 5;
			 onStepDo: [ :t :element |
					 element
						 position: anchor - (0 @ (t * 26));
						 opacity: (1 - t * 2.5 min: 1) ];
			 onFinishedDo: [
					 pill removeFromParent.
					 floats remove: aName ifAbsent: [ ] ];
			 yourself)
]

{ #category : 'effects' }
SkBattleView >> floatingTexts [
	"The texts floating above the board now."

	^ (viewport children copyWithout: board) flatCollect: [ :each |
		  each children select: [ :child | child isKindOf: BlTextElement ] thenCollect: [ :child | child text asString ] ]
]

{ #category : 'actions' }
SkBattleView >> forgetEndOffers [
	"Offer nothing once the fight is over: the screen that gave the offers no longer shows it, as when it moves into a window of its own."

	endOffers removeAll
]

{ #category : 'playing' }
SkBattleView >> forgetNotes [
	"The notes of the turn before are gone from the board: an AI plays its turn, or a person ends theirs."

	board map notedCells ifEmpty: [ ^ self ].
	board map clearNotes.
	isBoardStale := true
]

{ #category : 'initialization' }
SkBattleView >> initialize [

	super initialize.
	pending := OrderedCollection new.
	endOffers := OrderedCollection new.
	endNotes := [ :aBattle | #(  ) ].
	prologue := #(  ).
	isPlaying := false.
	isSliding := false.
	isTurnDue := false.
	isDetached := false.
	isBoardStale := false.
	isLogStale := false.
	floats := Bag new.
	self
		layout: BlLinearLayout horizontal;
		background: (Color r: 0.1 g: 0.1 b: 0.13);
		extent: 1200 @ 650
]

{ #category : 'testing' }
SkBattleView >> isWaitingForPerson [
	"Answer whether everything is played back and a person must act."

	^ isPlaying not and: [
			  isSliding not and: [
				  pending isEmpty and: [ battle isOver not and: [ (battle controllerOf: battle currentFighter) isAutomatic not ] ] ] ]
]

{ #category : 'playing' }
SkBattleView >> logLines [
	"The lines of the battle's log, all at once. In fog, those the side shown knows whatever it saw: what its own fighters did and what happened to them, and what everyone knows. Played back one by one, the log also shows what the side saw happen to the others."

	| lines |
	board map isFogged ifFalse: [ ^ battle log collect: [ :each | each printString ] ].
	lines := OrderedCollection new.
	battle log do: [ :each |
			(each isKnownBy: viewer)
				ifTrue: [ lines add: each printString ]
				ifFalse: [ each unseenLine ifNotNil: [ :line | lines add: line ] ] ].
	^ lines
]

{ #category : 'playing' }
SkBattleView >> markCurrent: aNameOrNil [
	"Outline the badge of the fighter named aNameOrNil in white. The others, with no badge colour, are outlined in their team's colour."

	board map entities do: [ :each | each badgeColor: (each name = aNameOrNil ifTrue: [ Color white ]) ].
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> mayPlayNextTurn [
	"Whether the next AI plays its turn once all is played back. Taken out of its window, a view plays no more turns: out of a space, a turn would play at once, and every turn after it, in the window's process. A subclass may hold it back too."

	^ isDetached not and: [ battle isAIToPlay ]
]

{ #category : 'initialization' }
SkBattleView >> newBoardColumn [
	"What stands left of the panel: the viewport of the board."

	^ viewport
]

{ #category : 'effects' }
SkBattleView >> newFloat: aString color: aColor [
	"A dark pill with aString in aColor, so that it reads over the board and the badges."

	^ BlElement new
		  layout: BlFrameLayout new;
		  constraintsDo: [ :c |
				  c horizontal fitContent.
				  c vertical fitContent ];
		  padding: (BlInsets
				   top: 4
				   left: 8
				   bottom: 4
				   right: 8);
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 11);
		  background: (Color
				   r: 0.07
				   g: 0.07
				   b: 0.09
				   alpha: 0.85);
		  border: (BlBorder paint: aColor width: 2);
		  preventMeAndChildrenMouseEvents;
		  addChild: (BlTextElement new text: (aString asRopedText
						    foreground: aColor;
						    fontSize: 22;
						    bold;
						    yourself));
		  yourself
]

{ #category : 'hooks' }
SkBattleView >> onAddedToSceneGraph [
	"Put back in a window, as when I pop out into one of my own, I go on."

	super onAddedToSceneGraph.
	isDetached ifFalse: [ ^ self ].
	isDetached := false.
	self playPending
]

{ #category : 'hooks' }
SkBattleView >> onRemovedFromSceneGraph [
	"Taken out of my window, as when the menu replaces me or my panel closes, I play no more turns (see mayPlayNextTurn)."

	super onRemovedFromSceneGraph.
	isDetached := true
]

{ #category : 'opening' }
SkBattleView >> openAndStart [
	"Open me in a window, then start in the window's own process, so that the slides are animated and never race a click."

	| space |
	space := BlSpace new.
	space
		title: 'Skirmish';
		extent: 1200 @ 650.
	self constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	space root addChild: self.
	space show.
	space enqueueTask: (BlTaskAction new action: [ self start ]).
	^ space
]

{ #category : 'panel' }
SkBattleView >> orderLines [
	"What the side shown must do, in a battle with aims. When I show all, that side is the first team: red, which the player of a scenario plays."

	| side |
	battle aims ifEmpty: [ ^ #(  ) ].
	side := viewer ifNil: [ battle teams first ].
	^ { ('Orders: ' , (', ' join: (battle aims collect: [ :each | each orderFor: side ]))) }
]

{ #category : 'accessing' }
SkBattleView >> panel [

	^ panel
]

{ #category : 'playing' }
SkBattleView >> play: anEvent [
	"Log anEvent, as the side shown sees it, and show what it changed."

	(anEvent isShownOn: board map)
		ifTrue: [ anEvent logOn: panel ]
		ifFalse: [ anEvent unseenLine ifNotNil: [ :line | panel addLogLine: line ] ].
	anEvent playOn: self
]

{ #category : 'playing' }
SkBattleView >> playBack: aCollection [
	"Play back aCollection, the events of a turn or of an action."

	board showSelection: nil.
	panel removeButtons.
	pending addAll: aCollection.
	self playPending
]

{ #category : 'playing' }
SkBattleView >> playEvents: aCollection [
	"Play back aCollection, the events of an AI's turn. The notes of the turn before are gone."

	self forgetNotes.
	self playBack: aCollection
]

{ #category : 'playing' }
SkBattleView >> playNextTurn [
	"Let the next AI play its turn, and play back what it did. In a space, the turn waits for the next frame, so that the window is drawn and takes clicks between turns. Out of a space, as in tests, there is no frame to wait for."

	self isAttachedToSceneGraph ifFalse: [ ^ self playEvents: self playTurn ].
	isTurnDue ifTrue: [ ^ self ].
	isTurnDue := true.
	self enqueueTask: (BlTaskAction new action: [
				 isTurnDue := false.
				 self mayPlayNextTurn ifTrue: [ self playEvents: self playTurn ] ])
]

{ #category : 'playing' }
SkBattleView >> playPending [
	"Play back the pending events in order. A slide pauses the playback; its end calls me again. Once all is played back, draw the board and the log again if they wait for it, and let the next AI play its turn if it may (see playNextTurn and mayPlayNextTurn). If playing back fails, show the battle as it is, so that the view never stays out of step."

	isPlaying ifTrue: [ ^ self ].
	isPlaying := true.
	[
		[ isSliding not and: [ pending isNotEmpty ] ] whileTrue: [ self play: pending removeFirst ].
		isSliding ifFalse: [
				self drawBoard.
				self drawLog ] ] ifCurtailed: [
			isPlaying := false.
			self showBattleAsItIs.
			self isWaitingForPerson ifTrue: [ self awaitPerson ] ].
	isPlaying := false.
	isSliding ifTrue: [ ^ self ].
	self mayPlayNextTurn ifTrue: [ ^ self playNextTurn ].
	self isWaitingForPerson ifTrue: [ ^ self awaitPerson ].
	self playedBack
]

{ #category : 'playing' }
SkBattleView >> playTurn [
	"Let the AI of the current fighter play its turn, and answer the events."

	^ battle playTurn
]

{ #category : 'playing' }
SkBattleView >> playedBack [
	"All is played back, and nobody acts until something else happens: the fight is over, or a subclass holds the next turn back."

	
]

{ #category : 'panel' }
SkBattleView >> pointsLines [
	"The points of the teams, on a map with beacons."

	board map hasBeacons ifFalse: [ ^ #(  ) ].
	^ { board map pointsLine }
]

{ #category : 'initialization' }
SkBattleView >> prologue: someLines [
	"Have the log start with someLines, which say what came before the battle, such as its draft."

	prologue := someLines.
	self showWholeLog
]

{ #category : 'panel' }
SkBattleView >> refreshButtons [

	panel removeButtons.
	panel addButton: 'Move' selected: self chosenSpell isNil do: [ self chooseSpell: nil ].
	battle currentFighter spells do: [ :each |
		panel addButton: each name selected: each name = self chosenSpell do: [ self chooseSpell: each name ] ].
	panel addButton: 'End turn' selected: false do: [ self endTurn ]
]

{ #category : 'panel' }
SkBattleView >> refreshPanel [
	"Show the turn, what a click does, the chosen spell, and the last rejection. Sent once the board shows the selection and its tint."

	| fighter lines |
	fighter := battle currentFighter.
	lines := OrderedCollection withAll: (self
			          turnLinesOf: fighter name
			          round: battle round
			          ap: fighter ap
			          mp: fighter mp).
	lines add: self actionLine.
	self chosenSpell ifNotNil: [ :name | lines add: (fighter spellNamed: name ifNone: [ name ]) printString ].
	rejection ifNotNil: [ :reason | lines add: 'Rejected: ' , reason ].
	panel showStatus: lines.
	self refreshButtons
]

{ #category : 'playing' }
SkBattleView >> removeEntity: anEntity [

	board map removeEntityNamed: anEntity name.
	board redrawKeepingSelection
]

{ #category : 'initialization' }
SkBattleView >> setBattle: aBattle [
	"Show aBattle as it is now. Nothing is played back yet: see start."

	battle := aBattle.
	board := SkBoardElement new
		         whenCellClickedDo: [ :cell | self clickCell: cell ];
		         yourself.
	viewport := board newViewport.
	panel := SkBattlePanel new.
	self addChildren: {
			self newBoardColumn.
			panel }.
	self showBattleAsItIs
]

{ #category : 'playing' }
SkBattleView >> showBattleAsItIs [
	"Show the battle as it is now, with its whole log, and forget the events not played back yet."

	pending removeAll.
	isSliding := false.
	board map: ((SkBoardMap battle: battle)
			 viewer: viewer;
			 yourself).
	self showWholeLog.
	battle isOver ifTrue: [ ^ self showEnd: battle log last ].
	self
		startTurnOf: battle currentFighter
		round: battle round
		ap: battle currentFighter ap
		mp: battle currentFighter mp
]

{ #category : 'playing' }
SkBattleView >> showBeaconTaken: aBeaconTaken [

	board map hold: aBeaconTaken cell by: aBeaconTaken fighter team.
	isBoardStale := true
]

{ #category : 'playing' }
SkBattleView >> showDamage: aDamaged [

	self showHp: aDamaged hp of: aDamaged fighter name.
	self float: '-' , aDamaged amount printString color: SkBoardElement damageColor over: aDamaged fighter name
]

{ #category : 'playing' }
SkBattleView >> showDeath: aDied [
	"Fade the fighter out, then take it off the board. The events after its death wait for the fade."

	| entity |
	self drawBoard.
	entity := board map entityNamed: aDied fighter name.
	(board isAnimated and: [ board isDrawing: entity ]) ifFalse: [ ^ self removeEntity: entity ].
	isSliding := true.
	board fade: entity then: [
			self removeEntity: entity.
			isSliding := false.
			self playPending ]
]

{ #category : 'playing' }
SkBattleView >> showEnd: aBattleEnded [

	self markCurrent: nil.
	panel showStatus: { aBattleEnded printString } , self pointsLines , (endNotes value: battle).
	self showEndOffers
]

{ #category : 'panel' }
SkBattleView >> showEndOffers [

	panel removeButtons.
	endOffers do: [ :each | panel addButton: each key selected: false do: each value ]
]

{ #category : 'playing' }
SkBattleView >> showGroundGone: aGroundGone [

	board map clearGroundAt: aGroundGone mark cell.
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> showGroundLaid: aGroundLaid [

	board map lay: aGroundLaid mark ground at: aGroundLaid mark cell.
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> showHealing: aHealed [

	self showHp: aHealed hp of: aHealed fighter name.
	self float: '+' , aHealed amount printString color: SkBoardElement healColor over: aHealed fighter name
]

{ #category : 'playing' }
SkBattleView >> showHp: aNumber of: aName [

	board map showHp: aNumber of: aName.
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> showNote: aCellNote [
	"Keep the note on the board's map, if the side shown may read it. The board draws the notes once, before a slide or at the end of the playback, since an AI may note many cells in a row (see drawBoard)."

	(board map showsThoughtsOf: aCellNote fighter name) ifFalse: [ ^ self ].
	board map note: aCellNote text at: aCellNote cell.
	isBoardStale := true
]

{ #category : 'playing' }
SkBattleView >> showPoints: aPointsScored [
	"The status shows the points from the next turn on."

	board map score: aPointsScored total for: aPointsScored team
]

{ #category : 'playing' }
SkBattleView >> showRejection: aRejected [

	rejection := aRejected reason
]

{ #category : 'playing' }
SkBattleView >> showSpellCast: aCast [
	"Glow the cells the spell hits that the side shown sees, in the colour of what it does. The events after it wait for the glow's end, so that its numbers come after it. Without a cell to glow, nothing waits."

	| spell cells |
	self drawBoard.
	board isAnimated ifFalse: [ ^ self ].
	(aCast isShownOn: board map) ifFalse: [ ^ self ].
	spell := aCast fighter spellNamed: aCast spellName ifNone: [ ^ self ].
	cells := (battle cellsHitBy: spell at: aCast cell)
		         select: [ :each | board map showsCell: each ]
		         thenCollect: [ :each | board map boardCellOf: each ].
	cells ifEmpty: [ ^ self ].
	isSliding := true.
	board glow: cells color: (SkBoardElement colorOfSpell: spell) then: [
			isSliding := false.
			self playPending ]
]

{ #category : 'panel' }
SkBattleView >> showStatus [
	"Show again the status of the battle as it is, all played back."

	battle isOver ifTrue: [ ^ panel showStatus: { battle log last printString } , self pointsLines , (endNotes value: battle) ].
	self isWaitingForPerson ifTrue: [ ^ self refreshPanel ].
	panel showStatus: (self
			 turnLinesOf: battle currentFighter name
			 round: battle round
			 ap: battle currentFighter ap
			 mp: battle currentFighter mp)
]

{ #category : 'playing' }
SkBattleView >> showStatusEnded: aStatusEnded [

	board map end: aStatusEnded kind of: aStatusEnded fighter name.
	board redrawKeepingSelection
]

{ #category : 'playing' }
SkBattleView >> showStatusGiven: aStatusGiven [

	board map give: aStatusGiven status kind to: aStatusGiven fighter name.
	board redrawKeepingSelection.
	self float: aStatusGiven status kind asString color: SkBoardElement effectColor over: aStatusGiven fighter name
]

{ #category : 'playing' }
SkBattleView >> showStep: aMoved [
	"Slide the fighter, if the board draws it; else only move it. The notes written before show during the slide. In fog, what the side shown sees changes with each step: the board is drawn again after the slide, before the next one or once all is played back, never during a slide."

	| entity cell |
	self drawBoard.
	entity := board map entityNamed: aMoved fighter name.
	cell := board map boardCellOf: aMoved to.
	(board isDrawing: entity) ifFalse: [
			entity position: cell.
			^ isBoardStale := true ].
	isSliding := true.
	board slide: entity to: cell then: [
			isSliding := false.
			board map isFogged ifTrue: [ isBoardStale := true ].
			self playPending ]
]

{ #category : 'playing' }
SkBattleView >> showTurnStart: aTurnStarted [

	self
		startTurnOf: aTurnStarted fighter
		round: aTurnStarted round
		ap: aTurnStarted ap
		mp: aTurnStarted mp
]

{ #category : 'playing' }
SkBattleView >> showWholeLog [
	"Show what came before the battle, then its log. In fog, the log keeps only what the side shown knows (see logLines)."

	panel showLog: #(  ).
	prologue do: [ :each | panel addLogNote: each ].
	self logLines do: [ :each | panel addLogLine: each ]
]

{ #category : 'playing' }
SkBattleView >> start [
	"Let the AIs act until a person's turn comes, and play back what they did. A battle over already is shown as it is since setBattle:, but its end offers come only now."

	battle isOver ifTrue: [ ^ self showEndOffers ].
	self playPending
]

{ #category : 'playing' }
SkBattleView >> startTurnOf: aFighter round: aNumber ap: anAp mp: anMp [
	"Show the start of a turn: the fighter moves until the person chooses a spell. A rejection shown before belongs to the turn before."

	rejection := nil.
	self markCurrent: aFighter name.
	board map chooseSpell: nil.
	panel showStatus: (self
			 turnLinesOf: aFighter name
			 round: aNumber
			 ap: anAp
			 mp: anMp)
]

{ #category : 'panel' }
SkBattleView >> turnLinesOf: aName round: aNumber ap: anAp mp: anMp [
	"The lines of the status that tell whose turn it is, the points on a map with beacons, and the orders in a battle with aims. The AP and MP of a fighter the side shown does not see stay out: they would tell its statuses."

	| round |
	round := 'Round {1}: {2}''s turn' format: {
			         aNumber.
			         aName }.
	(board map showsFighterNamed: aName) ifFalse: [ ^ { round } , self pointsLines , self orderLines ].
	^ {
		  round.
		  ('{1} AP, {2} MP' format: {
				   anAp.
				   anMp }) } , self pointsLines , self orderLines
]

{ #category : 'accessing' }
SkBattleView >> viewer [
	"The team whose sight I show on a map with fog, or nil when I show all."

	^ viewer
]

{ #category : 'accessing' }
SkBattleView >> viewer: aTeamOrNil [
	"Show what the team aTeamOrNil sees on a map with fog, or all when it is nil: a person playing a side sees what it sees. The log and the status show again what it knows (see logLines). While events play back, the board and the log wait for their end: a fighter may be sliding."

	viewer := aTeamOrNil.
	board map viewer: aTeamOrNil.
	isBoardStale := true.
	isLogStale := true.
	(isPlaying or: [ isSliding or: [ pending isNotEmpty ] ]) ifTrue: [ ^ self ].
	self drawBoard.
	self drawLog.
	self showStatus
]

{ #category : 'accessing' }
SkBattleView >> viewport [

	^ viewport
]

{ #category : 'actions' }
SkBattleView >> whenOverOffer: aString do: aBlock [
	"Once the fight is over and played back, show a button named aString that runs aBlock. Give the offers before start."

	endOffers add: aString -> aBlock
]

{ #category : 'actions' }
SkBattleView >> whenOverShow: aBlock [
	"Once the fight is over and played back, show below its end the lines that aBlock answers for the battle. Give them before start."

	endNotes := aBlock
]
