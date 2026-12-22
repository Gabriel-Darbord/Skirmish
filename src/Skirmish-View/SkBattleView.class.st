"
I show a battle: its board, in a viewport that zooms it to fit, with the turn order (SkTimeline) under it, and a SkBattlePanel on the right. Each fighter is drawn as the figure of its class (see SkArt).

I change the battle only through `SkBattle>>apply:` and `SkBattle>>play`, and I show what changed by playing back the events they answer, in order. Each event says how it is logged with a `logOn:` extension method, and how it is shown with `playOn:`: a step, a push, a pull or a leap slides the fighter. The log shows, dimmer, what each AI said of its choice. A slide pauses the playback; its end resumes it. Once all is played back, the AIs act if their turn has come, each turn on a frame of its own. If playing back fails, I show the battle as it is, and the turn starts afresh with no spell chosen.

In a battle with aims, the panel says what the side shown must do (orderLines).

When the battle waits for a person, and all is played back, the board outlines the current fighter and tints the cells where a click acts. A click walks there, or casts the spell chosen with a button or a key, which puts the spell away. A right click or Escape puts it away without casting. Before the click, the board shows what it would do (SkBoardElement>>showAim). The battle judges every action, and I show the reason of a rejected one until the next.

The buttons over the board (SkBoardToolbar), or the arrows, T and N, turn it, show it from above, and show the names or not, at once or when the slide under way ends.

Pointing at a fighter, on the board or in the turn order, shows its SkFighterCard, whoever plays.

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
		'prologue',
		'timeline',
		'card',
		'playing',
		'changesDue',
		'toolbar'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'accessing' }
SkBattleView class >> digitOf: aKeyEvent [
	"The digit whose key was pressed, or 0. Keys are known by their place, as SDL numbers them, since a French keyboard needs Shift to write a digit with those above the letters: 1 to 9 are 30 to 38 there, and 89 to 97 on the keypad."

	| place |
	place := aKeyEvent scanCode ifNil: [ ^ 0 ].
	(place between: 30 and: 38) ifTrue: [ ^ place - 29 ].
	(place between: 89 and: 97) ifTrue: [ ^ place - 88 ].
	^ 0
]

{ #category : 'examples' }
SkBattleView class >> exampleAgainstAIs [
	"Play Ann against the sample AIs of the three others: click a white cell to walk there, or choose a spell and click a blue one."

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
	"Apply anAction and play back what happened. Once all is played back, the AIs act if their turn has come. Done, a cast puts its spell away, so that the next click walks; rejected, it keeps the spell for another try. The notes of the AI that played before stay: the person may still read them."

	rejection := nil.
	(battle isLegal: anAction) ifTrue: [ board map chooseSpell: nil ].
	self playBack: (battle apply: anAction)
]

{ #category : 'playing' }
SkBattleView >> awaitPerson [
	"Take the keys too: a button clicked before, or a list closed, may have them."

	board showSelection: (board map entityNamed: battle currentFighter name).
	self refreshPanel.
	self requestFocus
]

{ #category : 'accessing' }
SkBattleView >> battle [

	^ battle
]

{ #category : 'accessing' }
SkBattleView >> board [

	^ board
]

{ #category : 'accessing' }
SkBattleView >> card [
	"The SkFighterCard of the fighter pointed at, or nil."

	^ card
]

{ #category : 'actions' }
SkBattleView >> changeBoard: aBlock [
	"aBlock turns the board, or shows it another way: at once, or at the end of the slide or of the glow under way, which knows the cells as they are now."

	changesDue add: aBlock.
	self changeBoardAsAsked
]

{ #category : 'playing' }
SkBattleView >> changeBoardAsAsked [
	"Make the changes to the board asked for while a fighter slid."

	isSliding ifTrue: [ ^ self ].
	[ changesDue isEmpty ] whileFalse: [ changesDue removeFirst value ]
]

{ #category : 'actions' }
SkBattleView >> chooseSpell: aNameOrNil [
	"The person chose to cast the spell named aNameOrNil, or to walk when it is nil. The board tints where a click may act. What was rejected before no longer matters."

	self isWaitingForPerson ifFalse: [ ^ self ].
	rejection := nil.
	board map chooseSpell: aNameOrNil.
	self awaitPerson
]

{ #category : 'accessing' }
SkBattleView >> chosenSpell [
	"The name of the spell a click casts, or nil when a click walks."

	^ board map chosenSpell
]

{ #category : 'actions' }
SkBattleView >> clickCell: aCell [
	"A person clicked aCell: cast the chosen spell there, or walk there."

	self isWaitingForPerson ifFalse: [ ^ self ].
	self act: (board map actionOf: battle currentFighter at: aCell)
]

{ #category : 'pointing' }
SkBattleView >> clickFighter: aName [
	"A person clicked the fighter named aName in the turn order: with a spell chosen, it is as if they clicked it on the board."

	self chosenSpell ifNil: [ ^ self ].
	board map shownEntities
		detect: [ :each | each name = aName ]
		ifFound: [ :each | self clickCell: (board map battleCellOf: each position) ]
]

{ #category : 'playing' }
SkBattleView >> drawBoard [
	"Redraw the board, if what it shows changed since it was drawn: the notes, a beacon, or, in fog, what the side shown sees."

	isBoardStale ifFalse: [ ^ self ].
	isBoardStale := false.
	board redrawKeepingSelection.
	self refreshTimeline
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

{ #category : 'playing' }
SkBattleView >> face: aName to: aDirection [
	"The fighter named aName turns toward aDirection."

	board map face: aName to: aDirection.
	board showFacingOf: aName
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

	^ viewport children
		  select: [ :each | each id = #float ]
		  thenCollect: [ :each | (each children detect: [ :child | child isKindOf: BlTextElement ]) text asString ]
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

{ #category : 'pointing' }
SkBattleView >> hideCard [

	card ifNil: [ ^ self ].
	card removeFromParent.
	card := nil
]

{ #category : 'panel' }
SkBattleView >> hintLines [
	"Why the last action was rejected, or that there is nowhere to act; then the chosen spell and how to put it away, or else the keys."

	| lines |
	lines := OrderedCollection new.
	rejection ifNotNil: [ :reason | lines add: reason capitalized ].
	board reachableCells ifEmpty: [ lines add: (self chosenSpell ifNil: [ 'Nowhere to walk' ] ifNotNil: [ 'Nowhere to cast' ]) ].
	self chosenSpell ifNil: [ lines add: self keysLine ] ifNotNil: [ :name |
			lines
				add: (battle currentFighter spellNamed: name ifNone: [ name ]) printString;
				add: 'Esc or right click: cancel' ].
	^ lines
]

{ #category : 'initialization' }
SkBattleView >> initialize [

	super initialize.
	pending := OrderedCollection new.
	endOffers := OrderedCollection new.
	endNotes := [ :aBattle | #(  ) ].
	prologue := #(  ).
	changesDue := OrderedCollection new.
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
		extent: 1200 @ 650;
		addEventHandlerOn: BlKeyDownEvent do: [ :event | self press: event ]
]

{ #category : 'testing' }
SkBattleView >> isWaitingForPerson [
	"Answer whether everything is played back and a person must act."

	^ isPlaying not and: [
			  isSliding not and: [
				  pending isEmpty and: [ battle isOver not and: [ (battle controllerOf: battle currentFighter) isAutomatic not ] ] ] ]
]

{ #category : 'panel' }
SkBattleView >> keysLine [

	| size keys |
	size := battle currentFighter spells size.
	keys := 'Return: end turn'.
	size = 0 ifTrue: [ ^ keys ].
	size = 1 ifTrue: [ ^ '1: spell, ' , keys ].
	^ '1-{1}: spells, {2}' format: {
			  size.
			  keys }
]

{ #category : 'playing' }
SkBattleView >> logLines [
	"The lines of the battle's log, all at once. In fog, those the side shown knows whatever it saw: what its own fighters did and what happened to them, and what everyone knows. Played back one by one, the log also shows what the side saw happen to the others."

	| isKnown |
	isKnown := board map isFogged
		           ifTrue: [ [ :event | event isKnownBy: viewer ] ]
		           ifFalse: [ [ :event | true ] ].
	^ battle log
		  collect: [ :each |
				  (isKnown value: each)
					  ifTrue: [ each logLine ]
					  ifFalse: [ each unseenLine ] ]
		  thenReject: [ :each | each isNil ]
]

{ #category : 'playing' }
SkBattleView >> markCurrent: aNameOrNil [
	"Outline the badge of the fighter named aNameOrNil in white, and frame it in the turn order. The others, with no badge colour, are outlined in their team's colour."

	playing := aNameOrNil.
	board map entities do: [ :each | each badgeColor: (each name = aNameOrNil ifTrue: [ Color white ]) ].
	board redrawKeepingSelection.
	self refreshTimeline
]

{ #category : 'playing' }
SkBattleView >> mayPlayNextTurn [
	"Whether the next AI plays its turn once all is played back. Taken out of its window, a view plays no more turns: out of a space, a turn would play at once, and every turn after it, in the window's process. A subclass may hold it back too."

	^ isDetached not and: [ battle isAIToPlay ]
]

{ #category : 'initialization' }
SkBattleView >> newBoardBars [
	"What stands under the turn order, such as the controls of a replay."

	^ #(  )
]

{ #category : 'initialization' }
SkBattleView >> newBoardColumn [
	"What stands left of the panel: the viewport of the board, with the turn order under it."

	^ BlElement new
		  layout: BlLinearLayout vertical;
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical matchParent ];
		  addChildren: {
				  viewport.
				  timeline } , self newBoardBars;
		  yourself
]

{ #category : 'effects' }
SkBattleView >> newFloat: aString color: aColor [
	"A dark pill with aString in aColor, so that it reads over the board and the badges."

	^ BlElement new
		  id: #float;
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
	panel dimButtons.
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
		self changeBoardAsAsked.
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

{ #category : 'pointing' }
SkBattleView >> pointAtCell: aCellOrNil [
	"The pointer came over the battle cell aCellOrNil, or left the board: tell about the fighter there, if the side shown sees one."

	self hideCard.
	aCellOrNil ifNil: [ ^ self ].
	board map shownEntities
		detect: [ :each | (board map battleCellOf: each position) = aCellOrNil ]
		ifFound: [ :each | self showCardOf: each name ]
]

{ #category : 'pointing' }
SkBattleView >> pointAtFighter: aNameOrNil [
	"The pointer came over the fighter named aNameOrNil in the turn order, or left it: it is as if it came over the fighter on the board. Of a fighter the side shown does not see, tell only who it is."

	self hideCard.
	board hoverCell:
		(board map shownEntities detect: [ :each | each name = aNameOrNil ] ifFound: [ :each | each position ] ifNone: [ nil ]).
	(aNameOrNil isNotNil and: [ card isNil ]) ifTrue: [ self showCardOf: aNameOrNil ]
]

{ #category : 'panel' }
SkBattleView >> pointsLines [
	"The points of the teams, on a map with beacons."

	board map hasBeacons ifFalse: [ ^ #(  ) ].
	^ { board map pointsLine }
]

{ #category : 'actions' }
SkBattleView >> press: aKeyEvent [
	"The arrows turn the board, T shows it from above and N shows the names, whoever plays. The digits choose a spell, Escape puts it away, and Return ends the turn. A key held down counts once."

	| key spells digit |
	aKeyEvent isRepeated ifTrue: [ ^ self ].
	key := aKeyEvent key.
	key = KeyboardKey left ifTrue: [ ^ toolbar turnLeft ].
	({
		 KeyboardKey right.
		 KeyboardKey R } includes: key) ifTrue: [ ^ toolbar turnRight ].
	key = KeyboardKey T ifTrue: [ ^ toolbar toggleViewFromAbove ].
	key = KeyboardKey N ifTrue: [ ^ toolbar toggleNames ].
	self isWaitingForPerson ifFalse: [ ^ self ].
	key = KeyboardKey escape ifTrue: [ ^ self chooseSpell: nil ].
	({
		 KeyboardKey enter.
		 KeyboardKey keypadEnter } includes: key) ifTrue: [ ^ self endTurn ].
	spells := battle currentFighter spells.
	digit := self class digitOf: aKeyEvent.
	(digit between: 1 and: spells size) ifTrue: [ self toggleSpell: (spells at: digit) name ]
]

{ #category : 'initialization' }
SkBattleView >> prologue: someLines [
	"Have the log start with someLines, which say what came before the battle, such as its draft."

	prologue := someLines.
	self showWholeLog
]

{ #category : 'panel' }
SkBattleView >> refreshButtons [
	"A button for each spell, with the key that chooses it and its cost. One that costs more than the AP left is dimmer, but shows its range all the same."

	| fighter |
	fighter := battle currentFighter.
	panel removeButtons.
	fighter spells withIndexDo: [ :each :index |
			| label action |
			label := '{1} {2} ({3} AP)' format: {
					         index.
					         each name.
					         each cost }.
			action := [ self toggleSpell: each name ].
			(each cost > fighter ap and: [ each name ~= self chosenSpell ])
				ifTrue: [ panel addQuietButton: label do: action ]
				ifFalse: [ panel addButton: label selected: each name = self chosenSpell do: action ] ].
	panel addButton: 'End turn' selected: false do: [ self endTurn ]
]

{ #category : 'panel' }
SkBattleView >> refreshPanel [
	"Show the turn, the spells, and what a click does. Sent once the board shows the selection and its tint."

	| fighter |
	fighter := battle currentFighter.
	panel showStatus: (self
			 turnLinesOf: fighter name
			 round: battle round
			 ap: fighter ap
			 mp: fighter mp).
	self refreshButtons.
	panel showHints: self hintLines
]

{ #category : 'playing' }
SkBattleView >> refreshTimeline [

	timeline show: board map playing: playing
]

{ #category : 'playing' }
SkBattleView >> removeEntity: anEntity [

	board map removeEntityNamed: anEntity name.
	board redrawKeepingSelection.
	self refreshTimeline
]

{ #category : 'actions' }
SkBattleView >> rightClickCell: aCellOrNil [
	"A person clicked aCellOrNil with the other button: put the chosen spell away, or, with none chosen, walk there as any click does. It is nil outside the board."

	self chosenSpell ifNotNil: [ ^ self chooseSpell: nil ].
	aCellOrNil ifNotNil: [ self clickCell: aCellOrNil ]
]

{ #category : 'initialization' }
SkBattleView >> setBattle: aBattle [
	"Show aBattle as it is now. Nothing is played back yet: see start."

	battle := aBattle.
	board := SkBoardElement new
		         whenCellClickedDo: [ :cell | self clickCell: cell ];
		         whenSecondaryClickDo: [ :cellOrNil | self rightClickCell: cellOrNil ];
		         whenCellHoveredDo: [ :cellOrNil | self pointAtCell: cellOrNil ];
		         yourself.
	viewport := board newViewport.
	toolbar := SkBoardToolbar board: board in: viewport changingBy: [ :change | self changeBoard: change ].
	viewport addChild: toolbar.
	timeline := SkTimeline new
		            whenPointedDo: [ :aNameOrNil | self pointAtFighter: aNameOrNil ];
		            whenClickedDo: [ :aName | self clickFighter: aName ];
		            yourself.
	panel := SkBattlePanel new.
	self addChildren: {
			self newBoardColumn.
			panel }.
	self showBattleAsItIs
]

{ #category : 'playing' }
SkBattleView >> showArrival: anArrived [
	"The fighter joins the board, on a cell that glows in the colour of its team. The events after it wait for the glow's end."

	| map |
	map := board map.
	map arrive: anArrived.
	board redrawKeepingSelection.
	self refreshTimeline.
	(board isAnimated and: [ anArrived isShownOn: map ]) ifFalse: [ ^ self ].
	isSliding := true.
	board glow: { (map boardCellOf: anArrived cell) } color: (map colorOfTeam: anArrived fighter team) then: [
			isSliding := false.
			self playPending ]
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

{ #category : 'pointing' }
SkBattleView >> showCardOf: aName [
	"Tell about the fighter named aName over a corner of the board. While it plays, it has the AP and MP it has left; else, those it starts its next turn with."

	| fighter isPlayingNow |
	fighter := battle fighterNamed: aName.
	isPlayingNow := aName = playing.
	self hideCard.
	card := SkFighterCard
		        of: fighter
		        hp: ((board map showsFighterNamed: aName) ifTrue: [ board map hpOf: aName ])
		        ap: (isPlayingNow
				         ifTrue: [ fighter ap ]
				         ifFalse: [ fighter maxAp ])
		        mp: (isPlayingNow
				         ifTrue: [ fighter mp ]
				         ifFalse: [ fighter nextMp ]).
	viewport addChild: card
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
	panel
		showHints: #(  );
		showStatus: { aBattleEnded printString } , self pointsLines , (endNotes value: battle).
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
	board redrawKeepingSelection.
	self refreshTimeline
]

{ #category : 'playing' }
SkBattleView >> showMishap: aString of: aName [
	"A push ended badly for the fighter named aName: float why, over the HP it costs."

	self float: aString color: SkBoardElement damageColor over: aName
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
	self face: aCast fighter name to: aCast facing.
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
	self face: aMoved fighter name to: aMoved facing.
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
	"Show the start of a turn: a click walks until the person chooses a spell. A rejection shown before belongs to the turn before, and so do the buttons."

	rejection := nil.
	self markCurrent: aFighter name.
	board map chooseSpell: nil.
	panel
		removeButtons;
		showHints: #(  );
		showStatus: (self
				 turnLinesOf: aFighter name
				 round: aNumber
				 ap: anAp
				 mp: anMp)
]

{ #category : 'accessing' }
SkBattleView >> timeline [

	^ timeline
]

{ #category : 'actions' }
SkBattleView >> toggleSpell: aName [
	"Choose the spell named aName, or put it away when it is the one chosen."

	self chooseSpell: (self chosenSpell = aName ifFalse: [ aName ])
]

{ #category : 'accessing' }
SkBattleView >> toolbar [

	^ toolbar
]

{ #category : 'panel' }
SkBattleView >> turnLinesOf: aName round: aNumber ap: anAp mp: anMp [
	"The lines of the status that tell whose turn it is, the points on a map with beacons, the orders in a battle with aims, and who arrives. The AP and MP of a fighter the side shown does not see stay out: they would tell its statuses."

	| round |
	round := 'Round {1}: {2}''s turn' format: {
			         aNumber.
			         aName }.
	(board map showsFighterNamed: aName) ifFalse: [ ^ { round } , self pointsLines , self orderLines , board map arrivalLines ].
	^ {
		  round.
		  ('{1} AP, {2} MP' format: {
				   anAp.
				   anMp }) } , self pointsLines , self orderLines , board map arrivalLines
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
