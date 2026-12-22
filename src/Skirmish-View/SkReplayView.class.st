"
I show a fight of AIs that a person can pause, step and rewind, leave at any turn to play on live, and debug turn by turn. A TacReplayBar under the board holds the controls; I am its model.

My replay is the fight's record. I show its battle after turn turns. Replaying, the battle plays the record again, without the AIs; live, the AIs play, and each turn adds to the record. A step back, or any jump, rebuilds the battle from the record and replays from there.

Play on and Debug branch off the record at my turn (TacReplay>>branchAt:): the AIs relive the turns before, then play live. Debug runs the next turn in the debugger. Both run in a process of their own, my job, while the controls wait; then I take the branch over. Out of a space, as in tests, they run at once.

	(SkReplayView replaying: aMatchResult replay) openAndStart.
	(SkReplayView live: ((aMatch replayOf: #()) branchAt: 0)) openAndStart
"
Class {
	#name : 'SkReplayView',
	#superclass : 'SkBattleView',
	#instVars : [
		'replay',
		'turn',
		'isLive',
		'isHeld',
		'isStepping',
		'bar',
		'job',
		'debugging',
		'isOneRun',
		'canDebug',
		'seekTarget'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'examples' }
SkReplayView class >> exampleMatch [
	"Watch a match of the arena live: pause it, step it, go back, debug a turn."

	<example>
	| match |
	match := SkMatch red: SkTeam trio blue: SkTeam shadows on: SkArenaMap glade.
	^ (self live: ((match replayOf: #(  )) branchAt: 0)) openAndStart
]

{ #category : 'instance creation' }
SkReplayView class >> live: aBranch [
	"Show the battle of aBranch going on live, its AIs playing."

	^ self new
		  setReplay: aBranch replay
		  battle: aBranch battle
		  turn: aBranch turn
		  live: true
]

{ #category : 'instance creation' }
SkReplayView class >> replaying: aReplay [
	"Show the fight aReplay holds from its start, without the AIs."

	^ self new
		  setReplay: aReplay
		  battle: (aReplay battleAt: 0)
		  turn: 0
		  live: false
]

{ #category : 'accessing' }
SkReplayView >> bar [

	^ bar
]

{ #category : 'controls' }
SkReplayView >> canBranch [
	"Whether the fight can leave the record here: paused, all played back, and an AI to play next."

	^ isHeld and: [ self isIdle and: [ battle isAIToPlay ] ]
]

{ #category : 'controls' }
SkReplayView >> canGoBack [

	^ self isBusy not and: [ turn > 0 ]
]

{ #category : 'controls' }
SkReplayView >> canGoForward [

	^ self isBusy not and: [ battle isAIToPlay and: [ self hasNextTurn ] ]
]

{ #category : 'controls' }
SkReplayView >> canGoToLast [

	^ self isBusy not and: [ isLive not and: [ turn < replay size ] ]
]

{ #category : 'branching' }
SkReplayView >> debugNextTurn [
	"Leave the record here, and play the next turn in the debugger. Once it is over, show it and pause."

	| name |
	name := battle currentFighter name.
	self
		runJob: ('Debugging {1}''s turn: go on in the debugger' format: { name })
		doing: [
				| branch |
				branch := replay branchAt: turn.
				branch debugNextTurnWith: debugging.
				branch -> branch battle playTurn ]
		debugged: true
]

{ #category : 'initialization' }
SkReplayView >> debugTurnsWith: aBlock [
	"Debug a turn with aBlock, which plays it in the AI's process, given the AI and the turn. By default it opens the debugger before the AI plays, and Debug shows only where a debugger can open: a headless image would quit instead. Tests give a block that opens none."

	debugging := aBlock.
	canDebug := true
]

{ #category : 'branching' }
SkReplayView >> failJob: aString [

	job := nil.
	panel addLogNote: 'The fight could not go on from here: ' , aString.
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> goBack [

	self showTurn: turn - 1
]

{ #category : 'controls' }
SkReplayView >> goToFirst [

	self showTurn: 0
]

{ #category : 'controls' }
SkReplayView >> goToLast [

	self showTurn: replay size
]

{ #category : 'testing' }
SkReplayView >> hasNextTurn [
	"Whether a next turn can be played: live, the AIs play it; replaying, the record must hold it."

	^ isLive or: [ turn < replay size ]
]

{ #category : 'initialization' }
SkReplayView >> initialize [

	super initialize.
	isHeld := false.
	isStepping := false.
	isOneRun := true.
	debugging := [ :ai :aTurn | TacAIController debugTurnOf: ai with: aTurn ].
	canDebug := Smalltalk isInteractive
]

{ #category : 'testing' }
SkReplayView >> isBusy [
	"Whether a job runs: the AIs relive the record, or a turn is in the debugger."

	^ job isNotNil
]

{ #category : 'testing' }
SkReplayView >> isIdle [
	"Whether all is played back and no job runs."

	^ isPlaying not and: [ isSliding not and: [ pending isEmpty and: [ self isBusy not ] ] ]
]

{ #category : 'testing' }
SkReplayView >> isLive [
	"Whether the AIs play, rather than the record."

	^ isLive
]

{ #category : 'testing' }
SkReplayView >> isOneRun [
	"Whether my record is what the AIs' code plays from the start: no AI played otherwise when it relived the record, and no turn was debugged. A challenge counts a verdict only then."

	^ isOneRun
]

{ #category : 'controls' }
SkReplayView >> isRunning [

	^ isHeld not and: [ self canGoForward ]
]

{ #category : 'playing' }
SkReplayView >> mayPlayNextTurn [
	"The next turn waits while I am paused, unless I step, while a job runs, and while a jump waits for the end of a slide."

	^ super mayPlayNextTurn and: [
		  self isBusy not and: [ seekTarget isNil and: [ (isHeld not or: [ isStepping ]) and: [ self hasNextTurn ] ] ] ]
]

{ #category : 'initialization' }
SkReplayView >> newBoardColumn [
	"The viewport of the board, with the replay's controls under it."

	bar := TacReplayBar on: self.
	^ BlElement new
		  layout: BlLinearLayout vertical;
		  constraintsDo: [ :c |
				  c horizontal matchParent.
				  c vertical matchParent ];
		  addChildren: {
				  viewport.
				  bar };
		  yourself
]

{ #category : 'controls' }
SkReplayView >> pause [

	isHeld := true.
	self refreshBar
]

{ #category : 'branching' }
SkReplayView >> playOn [
	"Leave the record here: the AIs relive the turns before, then play live."

	self runJob: ('The AIs relive {1} turns' format: { turn }) doing: [ (replay branchAt: turn) -> #(  ) ] debugged: false
]

{ #category : 'playing' }
SkReplayView >> playTurn [

	| events |
	isStepping := false.
	events := super playTurn.
	turn := turn + 1.
	self refreshBar.
	^ events
]

{ #category : 'playing' }
SkReplayView >> playedBack [
	"All is played back. A jump asked during a slide happens now, then what was asked after it: to run, or to step. At the end of the record, I pause: the fight goes on only by Play on."

	seekTarget ifNotNil: [ :target | ^ self showTurn: target thenHeld: isHeld stepping: isStepping ].
	self hasNextTurn ifFalse: [ isHeld := true ].
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> refreshBar [

	bar refresh
]

{ #category : 'accessing' }
SkReplayView >> replay [

	^ replay
]

{ #category : 'controls' }
SkReplayView >> replayActions [
	"Once paused, Play on leaves the record here, and Debug plays the next turn in the debugger. On a map with fog, Sight shows what one team sees, or all, at any time."

	| actions |
	actions := OrderedCollection new.
	self canBranch ifTrue: [
			isLive ifFalse: [ actions add: 'Play on' -> [ self playOn ] ].
			canDebug ifTrue: [ actions add: 'Debug' -> [ self debugNextTurn ] ] ].
	battle terrain hasFog ifTrue: [ actions add: self sightLabel -> [ self showNextSight ] ].
	^ actions asArray
]

{ #category : 'controls' }
SkReplayView >> replayStatus [

	job ifNotNil: [ :text | ^ text ].
	^ isLive
		  ifTrue: [
				  'Turn {1}, round {2}, live' format: {
						  turn.
						  battle round } ]
		  ifFalse: [
				  'Turn {1} of {2}, round {3}' format: {
						  turn.
						  replay size.
						  battle round } ]
]

{ #category : 'controls' }
SkReplayView >> run [

	isHeld := false.
	self playPending.
	self refreshBar
]

{ #category : 'branching' }
SkReplayView >> runJob: aString doing: aBlock debugged: aBoolean [
	"Run aBlock, which answers a branch and the events of the turns it played live, then take the branch over (see takeOver:debugged:). In a space, aBlock runs in a process of its own, below the window's, so that the window is drawn and takes clicks meanwhile; the controls wait, and say aString. Out of a space, as in tests, it runs at once."

	self isAttachedToSceneGraph ifFalse: [ ^ self takeOver: aBlock value debugged: aBoolean ].
	job := aString.
	self refreshBar.
	[
		| result |
		result := [ aBlock value ]
			          on: Error
			          do: [ :error | error return: error description ].
		self enqueueTask: (BlTaskAction new action: [
					 result isString
						 ifTrue: [ self failJob: result ]
						 ifFalse: [ self takeOver: result debugged: aBoolean ] ]) ]
		forkAt: Processor userBackgroundPriority
		named: 'Skirmish: ' , aString
]

{ #category : 'initialization' }
SkReplayView >> setReplay: aReplay battle: aBattle turn: anInteger live: aBoolean [

	replay := aReplay.
	turn := anInteger.
	isLive := aBoolean.
	self setBattle: aBattle.
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> showNextSight [
	"Show what the next team sees: all, then each team in turn, then all again."

	| sights |
	sights := { nil } , battle teams.
	self viewer: (sights at: (sights indexOf: viewer) \\ sights size + 1).
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> showTurn: anInteger [
	"Show the battle after anInteger turns of the record, rebuilt from it, and pause. Live, this leaves the AIs: the record of what they did stays. While a fighter slides, the jump waits for the slide's end: the slide still moves the fighter of the board shown now. A record that no longer fits the fight's start, as when a team changed since, says so in the log."

	| rebuilt |
	isHeld := true.
	isStepping := false.
	isSliding ifTrue: [
			pending removeAll.
			seekTarget := anInteger.
			^ self refreshBar ].
	rebuilt := [ replay battleAt: anInteger ]
		           on: Error
		           do: [ :error |
				           panel addLogNote: 'The record no longer fits this fight: ' , error description.
				           ^ self refreshBar ].
	isLive := false.
	turn := anInteger.
	battle := rebuilt.
	self showBattleAsItIs.
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> showTurn: anInteger thenHeld: wasHeld stepping: wasStepping [
	"The slide a jump waited for is over: show the battle after anInteger turns, then go on running or stepping if that was asked since."

	seekTarget := nil.
	self showTurn: anInteger.
	isHeld := wasHeld.
	isStepping := wasStepping.
	(isHeld and: [ isStepping not ]) ifFalse: [ self playPending ].
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> sightLabel [

	^ 'Sight: ' , (viewer ifNil: [ 'all' ])
]

{ #category : 'playing' }
SkReplayView >> start [

	super start.
	self refreshBar
]

{ #category : 'controls' }
SkReplayView >> step [
	"Play the next turn, then pause."

	isHeld := true.
	isStepping := true.
	self playPending
]

{ #category : 'branching' }
SkReplayView >> takeOver: aBranchAndEvents debugged: aBoolean [
	"Show the branch's battle from now on, going on live: it stands where mine stood before the events, which I play back. Played on, it runs; debugged, it pauses after the turn. The record stays one run of the AIs if they relived it all as it was, and no turn was debugged: its code may have changed in the debugger."

	| branch |
	branch := aBranchAndEvents key.
	job := nil.
	isOneRun := aBoolean not and: [ branch differences isEmpty ].
	battle := branch battle.
	replay := branch replay.
	turn := branch turn.
	isLive := true.
	isHeld := aBoolean.
	branch firstDifferences do: [ :each |
			panel addLogNote: ('{1}''s AI would have played turn {2} otherwise: its code changed since' format: {
						 each value.
						 each key }) ].
	self refreshBar.
	self playEvents: aBranchAndEvents value
]

{ #category : 'accessing' }
SkReplayView >> turn [
	"How many turns of the record my battle played."

	^ turn
]
