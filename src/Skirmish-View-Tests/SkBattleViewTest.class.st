Class {
	#name : 'SkBattleViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'tests' }
SkBattleViewTest >> assertLogOf: aView [
	"The panel's log is the battle's log, without what the board shows, and with notes in between: what the AIs said, and why one was stopped."

	| isNote |
	isNote := [ :line |
		          battle fighters anySatisfy: [ :each |
			          (line beginsWith: each name , ': ') or: [ line beginsWith: each name , '''s AI was stopped' ] ] ].
	self assert: (aView panel logLines reject: isNote) asArray equals: (battle log collect: [ :each | each logLine ] thenReject: [ :each | each isNil ]) asArray
]

{ #category : 'helpers' }
SkBattleViewTest >> cast: aName at: aCell in: aView [
	"As a person does: choose the spell, then click the cell."

	aView chooseSpell: aName.
	aView clickCell: aCell
]

{ #category : 'helpers' }
SkBattleViewTest >> click: aString in: aView [
	"Click the panel's button whose name holds aString, as a mouse would."

	(aView panel buttons detect: [ :each | each label includesSubstring: aString ]) eventSimulator click
]

{ #category : 'helpers' }
SkBattleViewTest >> clickTool: aString in: aView [
	"Click the button over the board whose label is aString, or starts with it."

	((self buttonsIn: aView toolbar) detect: [ :each | each label beginsWith: aString ]) eventSimulator click
]

{ #category : 'helpers' }
SkBattleViewTest >> duelWhereCatArrives [
	"Ann against Bob, both played by people. Cat of blue comes at 4@3 in round 2."

	| fighter |
	fighter := [ :name :team :cell |
	           (SkFighter named: name team: team)
		           position: cell;
		           addSpell: self strike;
		           yourself ].
	^ SkBattle
		  terrain: (SkTerrain rows: #( '0000' '0~20' '0000' ))
		  fighters: {
				  (fighter value: 'Ann' value: #red value: 1 @ 1).
				  (fighter value: 'Bob' value: #blue value: 3 @ 1) }
		  aims: #(  )
		  arrivals: { (SkArrival of: (fighter value: 'Cat' value: #blue value: 4 @ 3) inRound: 2) }
]

{ #category : 'tests' }
SkBattleViewTest >> playedBy: aBlock [
	"A controller whose AI plays each turn with aBlock, which takes the turn and the AI."

	^ TacAIController making: [ SkBlockAI on: aBlock ] label: 'Block AI'
]

{ #category : 'helpers' }
SkBattleViewTest >> pressKey: aKey place: aNumber in: aView [
	"Press and release the key aKey, which is at the place aNumber on the keyboard, as the window tells it."

	aView eventSimulator events: ({
			 BlKeyDownEvent new.
			 BlKeyUpEvent new } collect: [ :each |
				 each
					 key: aKey;
					 scanCode: aNumber;
					 yourself ])
]

{ #category : 'tests' }
SkBattleViewTest >> shownView [

	^ self shownViewWithSteps: Duration zero
]

{ #category : 'tests' }
SkBattleViewTest >> shownViewWithSteps: aDuration [
	"Answer a started view, in the test's space, whose fighters take aDuration to slide one cell."

	| view |
	view := SkBattleView on: battle.
	view board stepDuration: aDuration.
	view constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ].
	space extent: 1200 @ 650.
	space root addChild: view.
	space settle.
	view start.
	^ view
]

{ #category : 'tests' }
SkBattleViewTest >> startedView [

	| view |
	view := SkBattleView on: battle.
	view start.
	^ view
]

{ #category : 'tests' }
SkBattleViewTest >> testACastPutsItsSpellAway [
	"The next click walks."

	| view |
	view := self startedView.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: view isWaitingForPerson.
	self assert: view chosenSpell isNil.
	self assert: view board selectedEntity name equals: 'Ann'.
	view clickCell: 1 @ 2.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 2
]

{ #category : 'tests' }
SkBattleViewTest >> testAFightOfAIsIsPlayedBackToTheEnd [

	| view |
	battle := SkBattle exampleStart.
	view := self startedView.
	self assert: battle isOver.
	self deny: view isWaitingForPerson.
	self assert: view panel statusLines asArray equals: { battle log last printString }.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testAFightOfAIsIsPlayedBackWhileShown [
	"In a window, an AI plays its turn at a frame of its own: the window is drawn between turns."

	| view |
	battle := SkBattle exampleStart.
	view := self shownViewWithSteps: 5 milliSeconds.
	self assert: battle round equals: 1.
	self assert: battle actionsThisTurn equals: 0.
	space
		requestPulse;
		waitUntilTrue: [ battle log size > 1 ].
	self deny: battle isOver.
	self assert: view panel logLines size < battle log size.
	space settle.
	self assert: battle isOver.
	self assert: view panel statusLines asArray equals: { battle log last printString }.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testAFighterThatArrivesJoinsTheBoardAndTheTurnOrder [

	| view |
	battle := self duelWhereCatArrives.
	view := self shownViewWithSteps: 10 milliSeconds.
	self assert: (view panel statusLines includes: 'Round 2: Cat arriving').
	self assert: (view timeline cards collect: [ :each | each name ]) asArray equals: #( 'Ann' 'Bob' ).
	view endTurn.
	space settle.
	view endTurn.
	space settle.
	self assert: battle round equals: 2.
	self assert: (view timeline cards collect: [ :each | each name ]) asArray equals: #( 'Ann' 'Bob' 'Cat' ).
	self assert: (view panel logLines includes: 'Cat arrives').
	self deny: (view panel statusLines includes: 'Round 2: Cat arriving').
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testAFighterTurnsWhereItWalksAndCasts [

	| view |
	view := self shownView.
	self assert: (view board map facingOf: 'Ann') equals: #east.
	view clickCell: 1 @ 2.
	self assert: (view board map facingOf: 'Ann') equals: #south.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testAIsPlayAfterThePerson [

	| view |
	battle control: 'Bob' with: (TacAIController ai: SkBruteAI).
	view := self startedView.
	view endTurn.
	self assert: view isWaitingForPerson.
	self assert: view panel statusLines first equals: 'Round 2: Ann''s turn'.
	self assert: (battle fighterNamed: 'Ann') hp < 12.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testAKeyHeldDownCountsOnce [
	"Else a key held down would choose a spell and put it away again and again, or end one turn after the other."

	| view held |
	view := self startedView.
	held := BlKeyDownEvent new
		        key: KeyboardKey enter;
		        isRepeated: true;
		        yourself.
	view press: held.
	self assert: battle currentFighter name equals: 'Ann'.
	held isRepeated: false.
	view press: held.
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkBattleViewTest >> testASpellThatCostsTooMuchIsDimmerAndStillShowsItsRange [
	"Two Bolts leave 2 AP, too few for Strike."

	| view strike |
	view := self startedView.
	2 timesRepeat: [ self cast: 'Bolt' at: 1 @ 3 in: view ].
	strike := view panel buttons first.
	self assert: (self colorOf: strike children first) equals: (self colorOf: (TacButton quietLabel: 'x' do: [ ]) children first).
	view toggleSpell: 'Strike'.
	self assert: view chosenSpell equals: 'Strike'.
	self assertEmpty: view board reachableCells.
	self denyEmpty: view board rangeMarkers
]

{ #category : 'tests' }
SkBattleViewTest >> testAnAIsRejectionIsNotThePersons [
	"Bob's AI asks to walk into the water. The battle rejects it and ends Bob's turn; Ann's turn must not show Bob's rejection."

	| view |
	battle control: 'Bob' with: (self playedBy: [ :turn :ai | turn moveTo: 2 @ 2 ]).
	view := self startedView.
	view endTurn.
	self assert: view isWaitingForPerson.
	self assert: view panel statusLines first equals: 'Round 2: Ann''s turn'.
	view panel statusLines do: [ :each | self deny: (each beginsWith: 'Rejected') ]
]

{ #category : 'tests' }
SkBattleViewTest >> testBoardFillsItsViewport [

	| view board viewport |
	view := self shownView.
	board := view board boundsInSpace.
	viewport := view viewport boundsInSpace.
	self assert: view viewport zoom > 1.
	self assert: (viewport containsRect: board).
	self assert: (board center - viewport center) r < 2
]

{ #category : 'tests' }
SkBattleViewTest >> testButtonsChooseTheActionAndEndTheTurn [
	"A click on the button of the chosen spell puts it away."

	| view |
	view := self shownView.
	self click: 'Bolt' in: view.
	self assert: view chosenSpell equals: 'Bolt'.
	self assert: view panel buttonNames asArray equals: #( '1 Strike (3 AP)' '2 Bolt (2 AP)' 'End turn' ).
	self assert: (view panel buttons collect: [ :each | each isSelected ] as: Array) equals: #( false true false ).
	self click: 'Bolt' in: view.
	self assert: view chosenSpell isNil.
	self click: 'End turn' in: view.
	space settle.
	self assert: view panel statusLines first equals: 'Round 1: Bob''s turn'
]

{ #category : 'tests' }
SkBattleViewTest >> testCastAtAnEmptyCell [

	| view |
	view := self startedView.
	view chooseSpell: 'Bolt'.
	view clickCell: 1 @ 3.
	self assert: (battle fighterNamed: 'Ann') ap equals: 4.
	self assert: (battle fighterNamed: 'Bob') hp equals: 4.
	self assert: view panel logLines last equals: 'Ann casts Bolt'.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testChangingTheSightDuringASlideWaitsForItsEnd [
	"Ann's AI steps out of what blue sees while the sight changes to blue: the board waits for the slide's end, then leaves her out."

	| view ann |
	battle := self duelInFog.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn moveTo: 2 @ 1 ]).
	view := self shownViewWithSteps: 300 milliSeconds.
	space
		requestPulse;
		waitUntilTrue: [ battle currentFighter name = 'Bob' ].
	view viewer: #blue.
	space settle.
	ann := view board map entityNamed: 'Ann'.
	self assert: view isWaitingForPerson.
	self assert: ann position equals: 1 @ 0.
	self deny: (view board isDrawing: ann)
]

{ #category : 'tests' }
SkBattleViewTest >> testChosenSpellShowsItsCostRangeAndEffect [

	| view |
	view := self startedView.
	view chooseSpell: 'Bolt'.
	self
		assert: view panel hintLines asArray
		equals: #( 'Bolt (2 AP, range 1-3, 2 damage)' 'Esc or right click: cancel' ).
	view chooseSpell: nil.
	self
		assert: view panel hintLines asArray
		equals: #( '1-2: spells, Return: end turn' )
]

{ #category : 'tests' }
SkBattleViewTest >> testChosenSpellTintsItsLegalCasts [
	"The tint shows where the battle accepts the chosen spell, empty cells included. Move brings back the moves."

	| view map legal |
	view := self startedView.
	view chooseSpell: 'Bolt'.
	map := view board map.
	legal := Set new.
	map cellsDo: [ :cell |
		(battle isLegal: (SkCast fighter: 'Ann' spell: 'Bolt' at: (map battleCellOf: cell))) ifTrue: [ legal add: cell ] ].
	self assert: view board reachableCells asSet equals: legal.
	self assert: (legal includes: 2 @ 0).
	view chooseSpell: nil.
	self assertCollection: view board reachableCells hasSameElements: {
			(0 @ 1).
			(0 @ 2).
			(1 @ 0).
			(1 @ 2) }
]

{ #category : 'tests' }
SkBattleViewTest >> testClickOnAFighterCastsTheChosenSpell [
	"Bob stands 2 cells away: out of Strike's range, in Bolt's. A rejected cast keeps the spell chosen, for another try."

	| view |
	view := self startedView.
	self cast: 'Strike' at: 3 @ 1 in: view.
	self assert: view panel hintLines first equals: 'The cell is out of range'.
	self assert: view chosenSpell equals: 'Strike'.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: 'Bob 2'.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testClickOnAnEmptyCellMoves [

	| view |
	view := self startedView.
	view clickCell: 1 @ 3.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3.
	self assert: (view board map entityNamed: 'Ann') position equals: 0 @ 2.
	self assert: view panel statusLines second equals: '6 AP, 1 MP'.
	self assert: view isWaitingForPerson.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testClicksAreIgnoredWhenNoPersonMayAct [

	| view lines |
	view := self startedView.
	2 timesRepeat: [ self cast: 'Bolt' at: 3 @ 1 in: view ].
	lines := view panel logLines.
	view
		clickCell: 1 @ 2;
		endTurn.
	self assert: view panel logLines equals: lines.
	self assert: view panel statusLines asArray equals: #( 'Team red wins in round 1' )
]

{ #category : 'tests' }
SkBattleViewTest >> testClicksAreIgnoredWhileAnAIIsPlayedBack [
	"Once Bob's AI has acted, the battle waits for Ann, but the view still shows Bob walking: what Ann clicks then must not reach the battle, nor bring back the buttons and the tint. Before Bob's AI acts, at the next frame, clicks are ignored too."

	| view |
	battle control: 'Bob' with: (TacAIController ai: SkBruteAI).
	view := self shownViewWithSteps: 20 milliSeconds.
	view endTurn.
	self assert: battle currentFighter name equals: 'Bob'.
	self deny: view isWaitingForPerson.
	view clickCell: 1 @ 2.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	space
		requestPulse;
		waitUntilTrue: [ battle currentFighter name = 'Ann' ].
	self deny: view isWaitingForPerson.
	self assertEmpty: view panel buttons.
	view
		clickCell: 1 @ 2;
		chooseSpell: 'Bolt'.
	self assertEmpty: view panel buttons.
	self assert: view board selectedEntity isNil.
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: view chosenSpell isNil.
	self assert: view isWaitingForPerson.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testCurrentFighterBadgeIsWhite [

	| view ann bob |
	view := self startedView.
	ann := view board map entityNamed: 'Ann'.
	bob := view board map entityNamed: 'Bob'.
	self assert: ann badgeColor equals: Color white.
	self assert: bob badgeColor equals: bob color.
	view endTurn.
	self assert: bob badgeColor equals: Color white.
	self assert: ann badgeColor equals: ann color
]

{ #category : 'tests' }
SkBattleViewTest >> testDeathEndsTheFight [

	| view |
	view := self startedView.
	2 timesRepeat: [ self cast: 'Bolt' at: 3 @ 1 in: view ].
	self assert: battle isOver.
	self deny: view isWaitingForPerson.
	self assert: (view board map entities collect: [ :each | each name ] as: Array) equals: #( 'Ann' ).
	self assert: view panel statusLines asArray equals: #( 'Team red wins in round 1' ).
	self assertEmpty: view panel buttonNames.
	self assertEmpty: view panel hintLines.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testDeathOnItsOwnTurn [
	"Ann, the last of her team, kills herself: Bob's team wins at once. Blast reaches only her own cell, so the board tints only that one."

	| view |
	battle := self duelWithAnnSpells: { (SkSpell
			           named: 'Blast'
			           cost: 1
			           range: 0
			           to: 0
			           damage: 99) }.
	view := self startedView.
	view chooseSpell: 'Blast'.
	self assert: view board reachableCells asArray equals: { (0 @ 0) }.
	view clickCell: 1 @ 1.
	self assert: battle isOver.
	self deny: view isWaitingForPerson.
	self assert: view panel statusLines asArray equals: #( 'Team blue wins in round 1' ).
	self assert: (view board map entities collect: [ :each | each name ] as: Array) equals: #( 'Bob' ).
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testDraw [
	"Ann's blast kills Bob and herself."

	| ann view |
	ann := (SkFighter named: 'Ann' team: #red)
		       maxHp: 3;
		       initiative: 10;
		       position: 1 @ 1;
		       addSpell: self fireball;
		       yourself.
	battle := SkBattle terrain: (SkTerrain rows: #( '00' )) fighters: {
			          ann.
			          ((SkFighter named: 'Bob' team: #blue)
				           maxHp: 3;
				           initiative: 5;
				           position: 2 @ 1;
				           yourself) }.
	battle fighters do: [ :each | battle control: each name with: TacHumanController new ].
	view := self startedView.
	view act: (SkCast fighter: 'Ann' spell: 'Fireball' at: 2 @ 1).
	self assert: view panel statusLines asArray equals: #( 'Draw in round 1' ).
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testEndTurnPassesToTheNextPerson [

	| view |
	view := self startedView.
	view endTurn.
	self assert: view isWaitingForPerson.
	self assert: view panel statusLines first equals: 'Round 1: Bob''s turn'.
	self assert: view board selectedEntity name equals: 'Bob'.
	self assert: view panel buttonNames asArray equals: #( '1 Strike (3 AP)' 'End turn' ).
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testFailedPlaybackShowsTheBattleAsItIs [
	"The view cannot know how far its board fell behind, so it shows the battle anew and starts the turn afresh, with no spell chosen."

	| view |
	view := SkBrokenBattleView on: battle.
	view start.
	view chooseSpell: 'Bolt'.
	self
		should: [ view clickCell: 3 @ 1 ]
		raise: Error
		withExceptionDo: [ :error | self assert: error messageText equals: 'Damage cannot be shown' ].
	self assert: view isWaitingForPerson.
	self assert: view chosenSpell isNil.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: 'Bob 2'.
	self assert: view panel buttonNames asArray equals: #( '1 Strike (3 AP)' '2 Bolt (2 AP)' 'End turn' ).
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testFightWithHealersIsPlayedBackToTheEnd [

	| view |
	battle := SkBattle exampleWithHealer.
	view := self startedView.
	self assert: battle isOver.
	self assert: view panel statusLines asArray equals: #( 'Team blue wins in round 5' ).
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testFighterWithNoSpellCanOnlyWalk [

	| view |
	battle := self duelWithAnnSpells: #(  ).
	view := self startedView.
	self assert: view chosenSpell isNil.
	self assert: view panel statusLines asArray equals: #( 'Round 1: Ann''s turn' '6 AP, 3 MP' ).
	self assert: view panel hintLines asArray equals: #( 'Return: end turn' ).
	self assert: view panel buttonNames asArray equals: #( 'End turn' ).
	view clickCell: 3 @ 1.
	self assert: view panel hintLines first equals: 'Another fighter stands there'.
	self assertLogOf: view.
	view clickCell: 1 @ 2.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 2
]

{ #category : 'tests' }
SkBattleViewTest >> testHealingShowsTheNewHp [
	"Ann bolts Bob down to 2 HP, then heals him back up to his 4."

	| view |
	battle := self duelWithAnnSpells: {
			          self bolt.
			          self mend }.
	view := self startedView.
	view chooseSpell: 'Bolt'.
	view clickCell: 3 @ 1.
	view chooseSpell: 'Mend'.
	view clickCell: 3 @ 1.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: 'Bob 4'.
	self assert: view panel logLines last equals: 'Bob gains 2 HP, 4 now'.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testHoveringWhereAnAreaSpellMayBeCastTintsItsBlast [
	"Fireball at Bob tints its 4 cells, over the hover and reach tints, and Bob, whose body hides his cell. Ann's own cell is too near for Fireball: hovering it shows no blast."

	| view board blast |
	battle := self duelWithAnnSpells: { self fireball }.
	view := self startedView.
	board := view board.
	view chooseSpell: 'Fireball'.
	board hoverCell: 2 @ 0.
	blast := board blastMarkers.
	self assert: blast size equals: 5.
	blast do: [ :each | self assert: each parent identicalTo: board ].
	self assert: (board children indexOf: (blast at: 2)) > (board children indexOf: board hoverMarker).
	board hoverCell: 0 @ 0.
	self assertEmpty: board blastMarkers.
	blast do: [ :each | self assert: each parent isNil ]
]

{ #category : 'tests' }
SkBattleViewTest >> testInFogTheBoardIsDrawnAgainOnceASlideEnds [
	"In a window, Ann slides one cell: once there, the board draws her there and shows what red sees from her new cell."

	| view ann |
	battle := self duelInFog.
	view := self shownViewWithSteps: 20 milliSeconds.
	view viewer: #red.
	self assert: (self veilsOn: view board) equals: 9.
	view clickCell: 2 @ 1.
	space settle.
	ann := view board map entityNamed: 'Ann'.
	self assert: ann position equals: 1 @ 0.
	self assert: (view board isDrawing: ann).
	self assert: (self veilsOn: view board) equals: 7
]

{ #category : 'tests' }
SkBattleViewTest >> testInFogTheCardOfAFighterOutOfSightTellsNoHp [
	"The board tells nothing of Bob, who is out of red's sight; the turn order says only who he is."

	| view |
	battle := self duelInFog.
	view := (SkBattleView on: battle)
		        viewer: #red;
		        yourself.
	view start.
	view board hoverCell: 5 @ 0.
	self assert: view card isNil.
	view pointAtFighter: 'Bob'.
	self assert: (view card lines first: 2) equals: #( 'Bob, Fighter (blue)' 'Out of sight' ).
	view pointAtFighter: nil.
	self assert: view card isNil
]

{ #category : 'tests' }
SkBattleViewTest >> testInFogThePersonSeesWhatTheirSideSees [
	"Ann plays red with a sight of 2. Bob's AI walks from out of her sight to the beacon in it. The log tells his turn starts, then the beacon he takes; what his AI says and notes stays out. The board draws him once he is in sight, the ring turns blue, and the status shows blue's point."

	| view lines |
	battle := self duelInFog.
	battle control: 'Bob' with: self walkingToTheBeacon.
	view := (SkBattleView on: battle)
		        viewer: #red;
		        yourself.
	view start.
	self assert: (self badgesDrawnOn: view board) equals: { (view board map entityNamed: 'Ann') badgeText }.
	self assert: (self veilsOn: view board) equals: 9.
	view endTurn.
	lines := view panel logLines.
	self assert: (lines includes: 'Round 1: Bob').
	self
		assert: (lines select: [ :each | each beginsWith: 'Bob' ]) asArray
		equals: #( 'Bob takes a beacon' ).
	self assert: (lines includes: 'Team blue scores 1 point, 1 in all').
	self assertEmpty: view board map notedCells.
	self assert: (self badgesDrawnOn: view board) size equals: 2.
	self assert: (self ringsOn: view board) equals: { (view board map colorOfTeam: #blue) }.
	self assert: (view panel statusLines includes: 'Beacons: red 0, blue 1 (10 to win)')
]

{ #category : 'tests' }
SkBattleViewTest >> testInFogTheStatusHidesTheApAndMpOfAFighterOutOfSight [
	"Bob's AI is to play, out of red's sight: shown for red, the status names him without his AP and MP."

	| view |
	battle := self duelInFog.
	battle control: 'Bob' with: (self playedBy: [ :turn :ai |  ]).
	battle apply: (SkEndTurn fighter: 'Ann').
	view := SkBattleView on: battle.
	self assert: view panel statusLines asArray equals: #( 'Round 1: Bob''s turn' '6 AP, 3 MP' 'Beacons: red 0, blue 0 (10 to win)' ).
	view viewer: #red.
	self assert: view panel statusLines asArray equals: #( 'Round 1: Bob''s turn' 'Beacons: red 0, blue 0 (10 to win)' )
]

{ #category : 'tests' }
SkBattleViewTest >> testMouseClickOnTheBoardMoves [
	"A real click, through the zoomed and centred viewport, reaches the cell under the mouse."

	| view board |
	view := self shownView.
	board := view board.
	board eventSimulator clickAt:
		(board localPointToGlobal: ((board topOfCell: 0 @ 2) inject: 0 @ 0 into: [ :sum :each | sum + each ]) / 4).
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testNextActionClearsTheRejection [
	"So does choosing a spell."

	| view |
	view := self startedView.
	{
		[ view clickCell: 1 @ 2 ].
		[ view chooseSpell: 'Bolt' ] } do: [ :next |
			view clickCell: 2 @ 2.
			self assert: view panel hintLines first equals: 'The cell is water'.
			next value.
			self deny: (view panel hintLines includes: 'The cell is water') ]
]

{ #category : 'tests' }
SkBattleViewTest >> testNowhereToActSaysSo [
	"Three Bolts at an empty cell spend Ann's 6 AP: Bolt can go nowhere, and the board still shows, paler, how far it reaches."

	| view |
	view := self startedView.
	3 timesRepeat: [ self cast: 'Bolt' at: 1 @ 3 in: view ].
	self deny: (view panel hintLines includes: 'Nowhere to walk').
	view chooseSpell: 'Bolt'.
	self assertEmpty: view board reachableCells.
	self denyEmpty: view board rangeMarkers.
	self assert: view panel hintLines first equals: 'Nowhere to cast'
]

{ #category : 'tests' }
SkBattleViewTest >> testOpeningABattleAlreadyOver [

	| view |
	battle
		apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1);
		apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1).
	view := self startedView.
	self deny: view isWaitingForPerson.
	self assert: view panel statusLines asArray equals: #( 'Team red wins in round 1' ).
	self assertEmpty: view panel buttons.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testOpeningShowsTheBattleAsItIs [

	| view |
	battle apply: (SkMove fighter: 'Ann' to: 1 @ 2).
	view := self startedView.
	self assert: (view board map entityNamed: 'Ann') position equals: 0 @ 1.
	self assert: view panel statusLines second equals: '6 AP, 2 MP'.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testPointingAtAFighterTellsAboutIt [
	"Ann, who plays, shows the MP she has left; Bob, those of his next turn. The card goes with the pointer, and is no floating text."

	| view |
	view := self startedView.
	view clickCell: 1 @ 2.
	self assert: view card isNil.
	view board hoverCell: 0 @ 1.
	self
		assert: view card lines
		equals:
		#( 'Ann, Fighter (red)' 'HP 12 of 12, 6 AP, 2 MP' 'Strike (3 AP, range 1-1, 5 damage)' 'Bolt (2 AP, range 1-3, 2 damage)' ).
	view board hoverCell: 2 @ 0.
	self assert: view card lines equals: #( 'Bob, Fighter (blue)' 'HP 4 of 4, 6 AP, 3 MP' 'Strike (3 AP, range 1-1, 5 damage)' ).
	self assertEmpty: view floatingTexts.
	view board hoverCell: 3 @ 0.
	self assert: view card isNil
]

{ #category : 'tests' }
SkBattleViewTest >> testPointingAtAFighterWorksWhileAIsPlay [

	| view entity |
	battle := SkBattle exampleStart.
	view := SkBattleView on: battle.
	entity := view board map entities first.
	self deny: view isWaitingForPerson.
	view board hoverCell: entity position.
	self assert: (view card lines first beginsWith: entity name).
	self denyEmpty: view board aimMarkers
]

{ #category : 'tests' }
SkBattleViewTest >> testPointingInTheTurnOrderIsPointingOnTheBoard [
	"With Bolt chosen, a click on Bob there casts it at him; without a spell, it does nothing."

	| view bob |
	view := self shownView.
	bob := view timeline cards second.
	bob eventSimulator mouseMoveInside.
	self assert: view board hoveredCell equals: 2 @ 0.
	self assert: view card lines first equals: 'Bob, Fighter (blue)'.
	bob eventSimulator click.
	self assert: battle log size equals: 1.
	view chooseSpell: 'Bolt'.
	bob eventSimulator click.
	space settle.
	self assert: (battle fighterNamed: 'Bob') hp equals: 2.
	view timeline cards first eventSimulator mouseMoveInside.
	self assert: view board hoveredCell equals: 0 @ 0
]

{ #category : 'tests' }
SkBattleViewTest >> testRejectedActionShowsWhy [

	| view |
	view := self startedView.
	view clickCell: 2 @ 2.
	self assert: view panel hintLines first equals: 'The cell is water'.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: view isWaitingForPerson.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testRotatingDuringASlideWaitsForItsEnd [

	| view |
	view := self shownViewWithSteps: 60 milliSeconds.
	view clickCell: 1 @ 3.
	view toolbar turnRight.
	self assert: view board map rotation equals: 0.
	space settle.
	self assert: view board map rotation equals: 1.
	self assert: view isWaitingForPerson.
	self assert: (view board map entityNamed: 'Ann') position equals: (view board map boardCellOf: 1 @ 3)
]

{ #category : 'tests' }
SkBattleViewTest >> testShownACastGlowsWhereItHitsThenItsNumbersFloat [
	"Shown, Ann's Bolt makes Bob's cell glow in the colour of damage, and the damage waits for the glow's end; then '-2' floats over Bob, and goes."

	| view |
	view := self shownViewWithSteps: 60 milliSeconds.
	view chooseSpell: 'Bolt'.
	view clickCell: 3 @ 1.
	self assert: view board glowMarkers size equals: 1.
	self assert: view board glowMarkers first border paint color equals: SkBoardElement damageColor.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: (view board map badgeOf: 'Bob' hp: 4).
	self deny: view isWaitingForPerson.
	space
		requestPulse;
		waitUntilTrue: [ view floatingTexts includes: '-2' ].
	self assertEmpty: view board glowMarkers.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: (view board map badgeOf: 'Bob' hp: 2).
	space settle.
	self assertEmpty: view floatingTexts.
	self assert: view isWaitingForPerson
]

{ #category : 'tests' }
SkBattleViewTest >> testShownACastWhoseCellsAreOutOfSightHoldsNothingBack [
	"Blue sees Ann, but not the cell her Strike hits: nothing glows, and the turn goes on at once."

	| view |
	battle := self duelInFogWithBobAt: 4 @ 1 sight: 3.
	view := self shownViewWithSteps: 60 milliSeconds.
	view viewer: #blue.
	self assert: (view board map showsFighterNamed: 'Ann').
	self deny: (view board map showsCell: 1 @ 2).
	view chooseSpell: 'Strike'.
	view clickCell: 1 @ 2.
	self assert: (battle log anySatisfy: [ :each | each isKindOf: SkSpellCast ]).
	self assertEmpty: view board glowMarkers.
	self assert: view isWaitingForPerson
]

{ #category : 'tests' }
SkBattleViewTest >> testShownADeathFadesBeforeTheFightEnds [
	"Shown, Bob fades out when Ann's second Bolt kills him; the end of the fight waits for the fade."

	| view |
	view := self shownViewWithSteps: 40 milliSeconds.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	space settle.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	space
		requestPulse;
		waitUntilTrue: [ view board glowMarkers isEmpty ].
	self assert: battle isOver.
	self assert: (view board map entities anySatisfy: [ :each | each name = 'Bob' ]).
	space settle.
	self deny: (view board map entities anySatisfy: [ :each | each name = 'Bob' ]).
	self assert: view panel statusLines first equals: battle log last printString
]

{ #category : 'tests' }
SkBattleViewTest >> testShownTheNotesOfATurnAreDrawnBeforeItsFighterSlides [
	"Bob notes where he goes, then walks there: the note shows during his slide, not after it."

	| view |
	battle control: 'Bob' with: (self playedBy: [ :turn :ai |
				 turn note: 'go' at: 2 @ 1.
				 turn moveTo: 2 @ 1 ]).
	view := self shownViewWithSteps: 400 milliSeconds.
	view endTurn.
	space
		requestPulse;
		waitUntilTrue: [ view board noteTags isNotEmpty ].
	self deny: view isWaitingForPerson.
	self assert: (view board map entityNamed: 'Bob') position equals: 2 @ 0.
	space settle.
	self assert: (view board map entityNamed: 'Bob') position equals: 1 @ 0.
	self assert: (self noteTagsOn: view board) equals: #( 'go' )
]

{ #category : 'tests' }
SkBattleViewTest >> testSlideHoldsBackTheNextEvents [
	"Shown, a fighter slides one cell per step. The events after a step wait for its end, and the person cannot act meanwhile, though the battle would accept the click."

	| view ann |
	view := self shownViewWithSteps: 20 milliSeconds.
	view clickCell: 1 @ 2.
	ann := view board map entityNamed: 'Ann'.
	self assert: ann position equals: 0 @ 0.
	self deny: view isWaitingForPerson.
	view
		clickCell: 1 @ 3;
		endTurn.
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 2.
	self assert: battle currentFighter name equals: 'Ann'.
	self assert: ann position equals: 0 @ 1.
	self assert: view isWaitingForPerson.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testSpellOnTheCastersOwnCellIsTinted [

	| view |
	battle := self duelWithAnnSpells: { self mend }.
	view := self startedView.
	self deny: (view board reachableCells includes: 0 @ 0).
	view chooseSpell: 'Mend'.
	self assert: (view board reachableCells includes: 0 @ 0)
]

{ #category : 'tests' }
SkBattleViewTest >> testStartWaitsForThePerson [

	| view |
	view := self startedView.
	self assert: view isWaitingForPerson.
	self assert: view panel statusLines asArray equals: #( 'Round 1: Ann''s turn' '6 AP, 3 MP' ).
	self assert: view panel hintLines first equals: '1-2: spells, Return: end turn'.
	self assert: view panel buttonNames asArray equals: #( '1 Strike (3 AP)' '2 Bolt (2 AP)' 'End turn' ).
	self assert: view chosenSpell isNil.
	self assert: view board selectedEntity name equals: 'Ann'.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testStatusesAndLaidGroundsShowAsTheyComeAndGo [
	"Ann poisons Bob for a turn and lays a bramble for three rounds. The board shows both, then each goes as the battle says."

	| view dart thorns bramble |
	dart := (SkSpell
		         named: 'Dart'
		         cost: 2
		         range: 1
		         to: 3
		         damage: 1) withStatus: (SkStatus poison: 1 turns: 1).
	thorns := (SkSpell
		           named: 'Thorns'
		           cost: 2
		           range: 1
		           to: 3
		           damage: 0) laying: SkGround bramble.
	battle := self duelWithAnnSpells: {
			          dart.
			          thorns }.
	view := self startedView.
	view chooseSpell: 'Dart'.
	view clickCell: 3 @ 1.
	self assert: (view board map statusesOf: 'Bob') equals: #( #poison ).
	self assert: (self badgeOf: 'Bob' on: view board) children size equals: 2.
	view chooseSpell: 'Thorns'.
	view clickCell: 1 @ 3.
	bramble := view board map groundAt: 0 @ 2 ifFound: [ :ground | ground ] ifNone: [ nil ].
	self assert: bramble equals: SkGround bramble.
	self assertBoardShowsBattleOf: view.
	view endTurn.
	view endTurn.
	self assertEmpty: (view board map statusesOf: 'Bob').
	self assert: (self badgeOf: 'Bob' on: view board) children size equals: 1.
	4 timesRepeat: [ view endTurn ].
	self assert: (self groundOf: 0 @ 2 on: view board map) isNil.
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testTheArrowsTurnTheBoardEitherWay [

	| view |
	view := self shownView.
	self pressKey: KeyboardKey left place: 80 in: view.
	self assert: view board map rotation equals: 3.
	2 timesRepeat: [ self pressKey: KeyboardKey right place: 79 in: view ].
	self assert: view board map rotation equals: 1
]

{ #category : 'tests' }
SkBattleViewTest >> testTheBlastGoesWhenTheActionChanges [

	| view board |
	battle := self duelWithAnnSpells: { self fireball }.
	view := self startedView.
	board := view board.
	view chooseSpell: 'Fireball'.
	board hoverCell: 2 @ 0.
	self denyEmpty: board blastMarkers.
	view chooseSpell: nil.
	self assertEmpty: board blastMarkers.
	view chooseSpell: 'Fireball'.
	self assert: board blastMarkers size equals: 5
]

{ #category : 'tests' }
SkBattleViewTest >> testTheBlastGoesWhenTheSpellCanNoLongerBeCast [
	"After the cast, Ann has 2 AP left, too few for another Fireball: the hovered cell is no longer tinted, nor its blast."

	| view board |
	battle := self duelWithAnnSpells: { self fireball }.
	view := self startedView.
	board := view board.
	view chooseSpell: 'Fireball'.
	board hoverCell: 2 @ 0.
	view clickCell: 3 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 1.
	self assert: board hoveredCell equals: 2 @ 0.
	self assertEmpty: board blastMarkers
]

{ #category : 'tests' }
SkBattleViewTest >> testTheBoardStaysRotatedWhenDrawnAnew [
	"The buttons over the board rotate it, either way. A replay that goes back shows the battle anew, seen from the same side."

	| view |
	view := self shownView.
	self clickTool: '< Rotate' in: view.
	self assert: view board map rotation equals: 3.
	2 timesRepeat: [ self clickTool: 'Rotate >' in: view ].
	self assert: view board map rotation equals: 1.
	view showBattleAsItIs.
	self assert: view board map rotation equals: 1.
	self assert: (view board map entityNamed: 'Bob') position equals: (view board map boardCellOf: 3 @ 1)
]

{ #category : 'tests' }
SkBattleViewTest >> testTheCardFollowsWhatIsPlayedBack [

	| view |
	view := self startedView.
	view board hoverCell: 2 @ 0.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: view card lines second equals: 'HP 2 of 4, 6 AP, 3 MP'.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: view card isNil
]

{ #category : 'tests' }
SkBattleViewTest >> testTheKeyNHidesTheNames [

	| view |
	view := self shownView.
	self pressKey: KeyboardKey N place: 17 in: view.
	self assert: (self badgesDrawnOn: view board) equals: (battle fighters collect: [ :each | each hp printString ]) asArray sort.
	self pressKey: KeyboardKey N place: 17 in: view.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testTheKeyRRotatesTheBoardWhereClicksStillAct [
	"Ann stays selected, the board fills its frame again, and a click on what shows a battle cell walks there."

	| view board |
	view := self shownView.
	board := view board.
	self pressKey: KeyboardKey R place: 21 in: view.
	self assert: board map rotation equals: 1.
	self assert: board selectedEntity equals: (board map entityNamed: 'Ann').
	self
		assertCollection: (board reachableCells collect: [ :each | board map battleCellOf: each ])
		hasSameElements: (battle destinationsOf: battle currentFighter).
	space settle.
	self assert: (board boundsInSpace center - view viewport boundsInSpace center) r < 2.
	board eventSimulator clickAt:
		(board localPointToGlobal:
			 ((board topOfCell: (board map boardCellOf: 1 @ 3)) inject: 0 @ 0 into: [ :sum :each | sum + each ]) / 4).
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3.
	self assert: (board map entityNamed: 'Ann') position equals: (board map boardCellOf: 1 @ 3)
]

{ #category : 'tests' }
SkBattleViewTest >> testTheKeyTShowsTheBoardFromAboveWhereClicksStillAct [
	"Ann stays selected, the board fills its frame again, and the next fight is seen from above too."

	| view board |
	view := self shownView.
	board := view board.
	self pressKey: KeyboardKey T place: 23 in: view.
	self assert: board isFromAbove.
	self assert: board selectedEntity equals: (board map entityNamed: 'Ann').
	space settle.
	self assert: (board boundsInSpace center - view viewport boundsInSpace center) r < 2.
	board eventSimulator clickAt: (board localPointToGlobal: (board middleOf: 0 @ 2)).
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3.
	self assertBoardShowsBattleOf: view.
	self assert: (SkBattleView on: self duel) board isFromAbove.
	self pressKey: KeyboardKey T place: 23 in: view.
	self deny: board isFromAbove
]

{ #category : 'tests' }
SkBattleViewTest >> testTheKeysChooseASpellPutItAwayAndEndTheTurn [
	"The keys of 1, 2 and 3 above the letters, whatever they write: on a French keyboard, no digit without Shift. Then 2 on the keypad. There is no third spell."

	| view other |
	view := self shownView.
	other := KeyboardKey value: $& asInteger.
	self pressKey: other place: 30 in: view.
	self assert: view chosenSpell equals: 'Strike'.
	self pressKey: other place: 31 in: view.
	self assert: view chosenSpell equals: 'Bolt'.
	self pressKey: other place: 32 in: view.
	self assert: view chosenSpell equals: 'Bolt'.
	self pressKey: other place: 31 in: view.
	self assert: view chosenSpell isNil.
	self pressKey: other place: 90 in: view.
	self assert: view chosenSpell equals: 'Bolt'.
	self pressKey: KeyboardKey escape place: 41 in: view.
	self assert: view chosenSpell isNil.
	self pressKey: KeyboardKey enter place: 40 in: view.
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkBattleViewTest >> testTheKeysStillWorkAfterAClickOnAButton [

	| view |
	view := self shownView.
	self click: 'Bolt' in: view.
	self pressKey: KeyboardKey escape place: 41 in: view.
	self assert: view chosenSpell isNil
]

{ #category : 'tests' }
SkBattleViewTest >> testTheLogLeavesOutWhatTheBoardShows [
	"No line for a walk nor for the end of a turn, and a cast does not say where."

	| view |
	view := self startedView.
	view clickCell: 1 @ 2.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	view endTurn.
	self assert: view panel logLines asArray equals: #( 'Round 1: Ann' 'Ann casts Bolt' 'Bob loses 2 HP, 2 left'
	   'Round 1: Bob' )
]

{ #category : 'tests' }
SkBattleViewTest >> testTheLogShowsWhatAnAISaysAsANote [

	| view lines note |
	battle control: 'Bob' with: (self playedBy: [ :turn :ai |
				 turn say: 'Coming for Ann'.
				 turn moveTo: 2 @ 1 ]).
	view := self startedView.
	view endTurn.
	lines := view panel logLines.
	self assert: (lines first: 3) asArray equals: #( 'Round 1: Ann' 'Round 1: Bob' 'Bob: Coming for Ann' ).
	note := view panel logLabels detect: [ :each | each text asString = 'Bob: Coming for Ann' ].
	self assert: (self colorOf: note) equals: SkBattlePanel noteColor.
	self assertLogOf: view
]

{ #category : 'tests' }
SkBattleViewTest >> testTheRightButtonPutsTheSpellAwayThenWalks [

	| view board point |
	view := self shownView.
	board := view board.
	point := board localPointToGlobal: ((board topOfCell: 0 @ 2) inject: 0 @ 0 into: [ :sum :each | sum + each ]) / 4.
	view chooseSpell: 'Bolt'.
	board eventSimulator clickButton: BlMouseButton secondary at: point.
	self assert: view chosenSpell isNil.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 1.
	self assert: (battle fighterNamed: 'Ann') ap equals: 6.
	board eventSimulator clickButton: BlMouseButton secondary at: point.
	space settle.
	self assert: (battle fighterNamed: 'Ann') position equals: 1 @ 3
]

{ #category : 'tests' }
SkBattleViewTest >> testTheToolsAreLitWhenTheyAreOn [

	| view lit |
	view := self shownView.
	lit := [ (self buttonsIn: view toolbar) select: [ :each | each isSelected ] thenCollect: [ :each | each label ] ].
	self assert: lit value asArray equals: #( 'Names (N)' ).
	self clickTool: 'Names' in: view.
	self clickTool: 'Top view' in: view.
	self assert: lit value asArray equals: #( 'Top view (T)' )
]

{ #category : 'tests' }
SkBattleViewTest >> testTheTurnOrderOfTheLargestFightFitsUnderTheBoard [
	"Twelve fighters, once all have arrived, in a window of the size the game opens with."

	| view cards column |
	battle := SkMission theCinderGate newBattle.
	battle allFighters do: [ :each | battle control: each name with: TacHumanController new ].
	[ battle arrivals isEmpty ] whileFalse: [ battle apply: (SkEndTurn fighter: battle currentFighter name) ].
	view := self shownView.
	cards := view timeline cards.
	self assert: cards size equals: 12.
	column := view timeline boundsInSpace.
	cards do: [ :each | self assert: (column containsRect: each boundsInSpace) ]
]

{ #category : 'tests' }
SkBattleViewTest >> testTheTurnOrderShowsWhoPlaysAndTheHpLeft [

	| view |
	view := self startedView.
	self assert: (view timeline cards collect: [ :each | each name ]) equals: #( 'Ann' 'Bob' ).
	self assert: (view timeline cards collect: [ :each | each isPlaying ]) equals: #( true false ).
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: (view timeline cards collect: [ :each | each shownHp ]) equals: {
			1.
			(1 / 2) }.
	view endTurn.
	self assert: (view timeline cards collect: [ :each | each isPlaying ]) equals: #( false true ).
	view endTurn.
	self cast: 'Bolt' at: 3 @ 1 in: view.
	self assert: (view timeline cards collect: [ :each | each name ]) equals: #( 'Ann' )
]

{ #category : 'tests' }
SkBattleViewTest >> testTurnStartShowsApAndMp [

	| view |
	view := self startedView.
	view showTurnStart: (SkTurnStarted fighter: (battle fighterNamed: 'Bob') round: 3).
	self assert: view panel statusLines asArray equals: #( 'Round 3: Bob''s turn' '6 AP, 3 MP' )
]

{ #category : 'tests' }
SkBattleViewTest >> testUnshownTheEffectsTakeNoTime [
	"Out of a space, a cast neither glows nor holds back what follows, and nothing floats."

	| view |
	view := self startedView.
	view chooseSpell: 'Bolt'.
	view clickCell: 3 @ 1.
	self assertEmpty: view board glowMarkers.
	self assertEmpty: view floatingTexts.
	self assert: (view board map entityNamed: 'Bob') badgeText equals: (view board map badgeOf: 'Bob' hp: 2).
	self assert: view isWaitingForPerson
]

{ #category : 'tests' }
SkBattleViewTest >> testWatchingShowsAllAndASideShownAtOnceShowsWhatItKnows [
	"Without a viewer, all is drawn and logged. Shown for red at once, as when the sight changes, the log keeps what red knows whatever it saw: the beacon Bob took stays."

	| view lines |
	battle := self duelInFog.
	battle control: 'Bob' with: self walkingToTheBeacon.
	view := self startedView.
	self assert: (self badgesDrawnOn: view board) size equals: 2.
	view endTurn.
	self assertLogOf: view.
	self assert: view board map notedCells asArray equals: { (2 @ 0) }.
	view viewer: #red.
	lines := view panel logLines.
	self assert: (lines includes: 'Bob takes a beacon').
	self assert: (self veilsOn: view board) > 0
]

{ #category : 'tests' }
SkBattleViewTest >> testWhatAnAINotesShowsOnTheBoardUntilThePersonEndsTheirTurn [
	"Bob notes three cells in his first turn, one of them twice, and one off the board. The notes stay out of the log, and on the board while Ann acts, even when the battle rejects her action. They go when she ends her turn."

	| view map |
	battle control: 'Bob' with: (self playedBy: [ :turn :ai |
				 turn round = 1 ifTrue: [
						 turn note: 'here' at: 2 @ 1.
						 turn note: 'Ann' on: (turn battle fighterNamed: 'Ann').
						 turn note: 'again' at: 2 @ 1.
						 turn note: 'away' at: 9 @ 9.
						 turn note: 'hill' at: 3 @ 2 ].
				 turn moveTo: 2 @ 1 ]).
	view := self startedView.
	view endTurn.
	map := view board map.
	self assert: map notedCells asArray equals: {
			(1 @ 0).
			(0 @ 0).
			(2 @ 1) }.
	self assert: (map notesAt: 1 @ 0) asArray equals: #( 'here' 'again' ).
	self assert: (self noteTagsOn: view board) equals: #( 'Ann' 'here +1' 'hill' ).
	self assertBoardShowsBattleOf: view.
	self assertLogOf: view.
	view clickCell: 4 @ 3.
	view clickCell: 1 @ 2.
	self assert: (self noteTagsOn: view board) equals: #( 'Ann' 'here +1' 'hill' ).
	view endTurn.
	self assertEmpty: map notedCells.
	self assertEmpty: view board noteTags
]

{ #category : 'helpers' }
SkBattleViewTest >> walkingToTheBeacon [
	"An AI for Bob that says why, notes the beacon's cell, and walks there: from out of red's sight into it."

	^ self playedBy: [ :turn :ai |
			  turn say: 'To the beacon'.
			  turn note: 'here' at: 3 @ 1.
			  turn moveTo: 3 @ 1 ]
]
