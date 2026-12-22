"
I test SkReplayView: a fight a person pauses, steps, rewinds, plays on from a turn and debugs. Out of a space, the view plays turns and jobs at once. A block stands for the debugger, so that no test opens one.
"
Class {
	#name : 'SkReplayViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkReplayViewTest >> logOf: aView [

	^ aView battle log collect: [ :each | each printString ] as: Array
]

{ #category : 'helpers' }
SkReplayViewTest >> match [
	"A short match: the recruits fall in a few rounds."

	^ SkMatch red: SkTeam recruits blue: SkTeam phalanx on: SkArenaMap field
]

{ #category : 'helpers' }
SkReplayViewTest >> pausedViewOf: aReplay [
	"A view of aReplay, paused at its start, whose debugger is a block that lets the AI play."

	| view |
	view := SkReplayView replaying: aReplay.
	view debugTurnsWith: [ :ai :turn | ai playTurn: turn ].
	view pause.
	view start.
	^ view
]

{ #category : 'tests' }
SkReplayViewTest >> testAJumpDuringASlideWaitsForItsEnd [
	"The slide moves a fighter of the board shown when it started: a new board would not hold it. The test stands in for a slide by setting isSliding, and ends it as the slide would."

	| view |
	view := self pausedViewOf: self match play replay.
	3 timesRepeat: [ self press: 'Step' in: view bar ].
	view instVarNamed: #isSliding put: true.
	self press: 'First' in: view bar.
	self assert: view turn equals: 3.
	view instVarNamed: #isSliding put: false.
	view playPending.
	self assert: view turn equals: 0.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testALiveFightIsRecordedAndCanGoBackToItsRecord [

	| view |
	view := SkReplayView live: ((self match replayOf: #(  )) branchAt: 0).
	view debugTurnsWith: [ :ai :turn | ai playTurn: turn ].
	view pause.
	view start.
	3 timesRepeat: [ self press: 'Step' in: view bar ].
	self assert: view isLive.
	self assert: view replay size equals: 3.
	self assert: view bar statusText equals: 'Turn 3, round 1, live'.
	self assert: view bar controlNames equals: #( 'First' 'Back' 'Run' 'Step' 'Debug' ).
	self press: 'Back' in: view bar.
	self deny: view isLive.
	self assert: view bar statusText equals: 'Turn 2 of 3, round 1'.
	self assert: view bar controlNames equals: #( 'First' 'Back' 'Run' 'Step' 'Last' 'Play on' 'Debug' ).
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testAReplayStepsGoesBackAndJumps [

	| result view size |
	result := self match play.
	size := result replay size.
	view := self pausedViewOf: result replay.
	self assert: view turn equals: 0.
	self assert: view bar controlNames equals: #( 'Run' 'Step' 'Last' 'Play on' 'Debug' ).
	self press: 'Step' in: view bar.
	self assert: view turn equals: 1.
	self assert: (self logOf: view) equals: ((result replay battleAt: 1) log collect: [ :each | each printString ] as: Array).
	self assertBoardShowsBattleOf: view.
	self press: 'Last' in: view bar.
	self assert: view turn equals: size.
	self assert: view battle isOver.
	self assert: view bar statusText equals: ('Turn {1} of {1}, round {2}' format: {
				 size.
				 result battle round }).
	self assert: view bar controlNames equals: #( 'First' 'Back' ).
	self press: 'Back' in: view bar.
	self assert: view turn equals: size - 1.
	self deny: view battle isOver.
	self assertBoardShowsBattleOf: view.
	self press: 'First' in: view bar.
	self assert: view turn equals: 0.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testAStepLeavesTheNotesOfItsTurnOnTheBoard [
	"The tacticians of the phalanx note where they cast and where they go. Each step shows the notes of its turn, and only those; a jump shows none."

	| replay view noted |
	replay := self match play replay.
	view := self pausedViewOf: replay.
	noted := 0.
	1 to: replay size do: [ :turn |
			| notes map |
			notes := (replay battleAt: turn - 1) playTurn select: [ :each | each isKindOf: SkCellNote ] thenCollect: [ :each | each text ].
			self press: 'Step' in: view bar.
			map := view board map.
			self assert: (map notedCells flatCollect: [ :each | map notesAt: each ] as: Array) sort equals: notes asArray sort.
			self assert: view board noteTags size equals: map notedCells size.
			noted := noted + notes size ].
	self assert: noted > 0.
	self press: 'Back' in: view bar.
	self assertEmpty: view board map notedCells
]

{ #category : 'tests' }
SkReplayViewTest >> testAskedToStepOrRunAfterAJumpDuringASlideTheViewJumpsFirst [
	"A turn played before the jump would belong to the battle the jump leaves, and put the board out of step."

	| result view |
	result := self match play.
	{
		('Step' -> 1).
		('Run' -> result replay size) } do: [ :each |
			view := self pausedViewOf: result replay.
			3 timesRepeat: [ self press: 'Step' in: view bar ].
			view instVarNamed: #isSliding put: true.
			self press: 'First' in: view bar.
			self press: each key in: view bar.
			self assert: view turn equals: 3.
			view instVarNamed: #isSliding put: false.
			view playPending.
			self assert: view turn equals: each value.
			self assert: view battle logString equals: (result replay battleAt: each value) logString.
			self assertBoardShowsBattleOf: view ]
]

{ #category : 'tests' }
SkReplayViewTest >> testDebugIsOfferedOnlyWhereADebuggerCanOpen [
	"A headless image quits on a Halt: it shows no Debug."

	| view |
	view := SkReplayView replaying: self match play replay.
	view pause.
	view start.
	self assert: (view bar controlNames includes: 'Debug') equals: Smalltalk isInteractive
]

{ #category : 'tests' }
SkReplayViewTest >> testDebugPlaysTheNextTurnInTheDebuggerThenPauses [

	| result view debugged |
	result := self match play.
	view := self pausedViewOf: result replay.
	debugged := OrderedCollection new.
	view debugTurnsWith: [ :ai :turn |
			debugged add: turn me name.
			ai playTurn: turn ].
	3 timesRepeat: [ self press: 'Step' in: view bar ].
	self press: 'Debug' in: view bar.
	self assert: debugged asArray equals: { (result replay battleAt: 3) currentFighter name }.
	self assert: view isLive.
	self assert: view turn equals: 4.
	self assert: view bar controlNames equals: #( 'First' 'Back' 'Run' 'Step' 'Debug' ).
	self assert: view battle logString equals: (result replay battleAt: 4) logString.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testInAWindowADebuggedTurnRunsInAProcessOfItsOwnWhileTheControlsWait [

	| result view jobProcess |
	result := self match play.
	view := SkReplayView replaying: result replay.
	view debugTurnsWith: [ :ai :turn |
			jobProcess := Processor activeProcess.
			ai playTurn: turn ].
	space root addChild: view.
	view pause.
	view start.
	space settle.
	self press: 'Step' in: view bar.
	space settle.
	self press: 'Debug' in: view bar.
	self assert: view isBusy.
	self assertEmpty: view bar controlNames.
	self
		assert: view bar statusText
		equals: ('Debugging {1}''s turn: go on in the debugger' format: { (result replay battleAt: 1) currentFighter name }).
	[ view isBusy ] whileTrue: [
			space settle.
			(Delay forMilliseconds: 10) wait ].
	space settle.
	self deny: jobProcess equals: Processor activeProcess.
	self assert: view turn equals: 2.
	self assert: view isLive.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testPlayOnLeavesTheRecordAndTheAIsGoOn [
	"The AIs' code did not change: they relive the record and play the same fight to its end, which is still one run of their code."

	| result view |
	result := self match play.
	view := self pausedViewOf: result replay.
	5 timesRepeat: [ self press: 'Step' in: view bar ].
	self press: 'Play on' in: view bar.
	self assert: view isLive.
	self assert: view battle isOver.
	self assert: view battle logString equals: result battle logString.
	self assert: view replay size equals: result replay size.
	self assert: view isOneRun.
	self assertBoardShowsBattleOf: view
]

{ #category : 'tests' }
SkReplayViewTest >> testPlayOnSaysWhereAnAIPlaysOtherwiseNow [
	"Ann played First orders idle. Her player then gave her the brute's AI: from turn 1, she would have played otherwise."

	| challenge ais record view |
	challenge := SkChallenge named: 'First orders'.
	ais := Dictionary newFrom: challenge startingAIs associations.
	record := (challenge replayWithAIs: ais of: #(  )) branchAt: 0.
	record battle play.
	ais at: 'Ann' put: SkBruteAI.
	view := self pausedViewOf: (challenge replayWithAIs: ais of: record replay record).
	2 timesRepeat: [ self press: 'Step' in: view bar ].
	view pause.
	self press: 'Play on' in: view bar.
	self assert: (view panel logLines includes: 'Ann''s AI would have played turn 1 otherwise: its code changed since').
	self assert: view isLive
]

{ #category : 'tests' }
SkReplayViewTest >> testRunPausesAtTheEndOfAnUnfinishedRecord [
	"The record of a live fight left at turn 3 ends there: Run stops at it, paused, and offers Play on."

	| view |
	view := SkReplayView live: ((self match replayOf: #(  )) branchAt: 0).
	view debugTurnsWith: [ :ai :turn | ai playTurn: turn ].
	view pause.
	view start.
	3 timesRepeat: [ self press: 'Step' in: view bar ].
	self press: 'Back' in: view bar.
	self press: 'Run' in: view bar.
	self assert: view turn equals: 3.
	self deny: view battle isOver.
	self assert: view bar controlNames equals: #( 'First' 'Back' 'Play on' 'Debug' )
]

{ #category : 'tests' }
SkReplayViewTest >> testRunPlaysTheRecordToItsEnd [

	| result view |
	result := self match play.
	view := self pausedViewOf: result replay.
	self press: 'Run' in: view bar.
	self assert: view battle isOver.
	self assert: view battle logString equals: result battle logString.
	self deny: view isLive
]

{ #category : 'tests' }
SkReplayViewTest >> testSightShowsWhatATeamSeesInFog [
	"Sight shows all, or what one team sees, which stays as the replay steps. A match without fog has no Sight."

	| view |
	view := self pausedViewOf: (SkMatch
			         red: SkTeam recruits
			         blue: SkTeam phalanx
			         on: SkArenaMap fen
			         withFog: true) play replay.
	self assert: (self chosenIn: view bar) equals: #( 'Sight: all' ).
	self assert: view board map viewer isNil.
	self choose: 'Sight: red' at: 1 in: view bar.
	self assert: view board map viewer equals: #red.
	self press: 'Step' in: view bar.
	self assert: (self chosenIn: view bar) equals: #( 'Sight: red' ).
	self assert: view board map viewer equals: #red.
	self assert: (self veilsOn: view board) > 0.
	self choose: 'Sight: blue' at: 1 in: view bar.
	self assert: view board map viewer equals: #blue.
	self choose: 'Sight: all' at: 1 in: view bar.
	self assert: view board map viewer isNil.
	self assert: (self veilsOn: view board) equals: 0.
	view := self pausedViewOf: (SkMatch red: SkTeam recruits blue: SkTeam phalanx on: SkArenaMap fen) play replay.
	self assertEmpty: (self dropdownsIn: view bar)
]

{ #category : 'tests' }
SkReplayViewTest >> testTakenOutOfItsWindowAViewPlaysNoMoreTurns [
	"Out of a space, a turn plays at once: a view the menu replaced would play the whole fight in the window's process. Put back, it goes on."

	| view |
	view := SkReplayView live: ((self match replayOf: #(  )) branchAt: 0).
	space root addChild: view.
	view pause.
	view start.
	space settle.
	space root removeChild: view.
	view run.
	self assert: view turn equals: 0.
	space root addChild: view.
	space
		requestPulse;
		waitUntilTrue: [ view turn > 0 ]
]
