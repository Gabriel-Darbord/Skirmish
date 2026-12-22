"
How an AI plays its turns: through SkTurn, in its own process, within its time limit, on a copy of the battle.
"
Class {
	#name : 'SkAITest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkAITest >> answerOf: aBlock in: aBattle [
	"Let an AI play the current fighter's turn: aBlock gets the turn, and its answer is mine."

	| answer |
	aBattle control: aBattle currentFighter name with: (self playedBy: [ :turn :ai | answer := aBlock value: turn ]).
	aBattle playTurn.
	^ answer
]

{ #category : 'asserting' }
SkAITest >> assertReplayOfTurnPlayedBy: aBlock [
	"Ann's turn played by aBlock, then replayed from its record without it, gives the same events."

	| battle record lines replay |
	record := OrderedCollection new.
	battle := self duel.
	battle control: 'Ann' with: ((self playedBy: aBlock)
			 recordingIn: record;
			 yourself).
	lines := self linesOf: battle playTurn.
	self assert: (record collect: [ :each | each key ] as: Array) equals: #( 'Ann' ).
	replay := self duel.
	replay control: 'Ann' with: (TacReplayController of: record).
	self assert: (self linesOf: replay playTurn) equals: lines.
	self assert: (replay hasTheStateOf: battle).
	^ lines
]

{ #category : 'building' }
SkAITest >> duel [

	^ self duelOn: #( '00000' '00000' )
]

{ #category : 'helpers' }
SkAITest >> objectsReachedFrom: anObject [
	"Every object that variables lead to from anObject, itself included, but for classes, code, symbols and what never changes."

	| reached left |
	reached := IdentitySet new.
	left := OrderedCollection with: anObject.
	[ left isEmpty ] whileFalse: [
			| each |
			each := left removeLast.
			(each class isImmediateClass or: [
					 each isSymbol or: [
						 each isBehavior or: [
							 (each isKindOf: CompiledCode) or: [ (#( nil true false ) includes: each) or: [ reached includes: each ] ] ] ] ]) ifFalse: [
					reached add: each.
					1 to: each class instSize do: [ :index | left add: (each instVarAt: index) ].
					(each class isVariable and: [ each class isPointers ]) ifTrue: [
						1 to: each basicSize do: [ :index | left add: (each basicAt: index) ] ] ] ].
	^ reached
]

{ #category : 'tests - turn' }
SkAITest >> testAFallenFighterCannotBeCastOnButItsCellCan [

	| battle |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          ((self fighter: 'Bob' team: #blue at: 2 @ 1)
				           maxHp: 4;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 5 @ 2) }.
	self
		assert: (self
				 answerOf: [ :turn |
						 | bob |
						 bob := turn enemies first.
						 turn cast: 'Strike' on: bob.
						 {
							 bob isAlive.
							 (turn canCast: 'Strike' on: bob).
							 (turn canCast: 'Strike' at: bob position) } ]
				 in: battle)
		equals: #( false false true )
]

{ #category : 'tests' }
SkAITest >> testAHaltLeftInAnAIStopsItAndOpensNoDebugger [
	"Without a window, an unhandled Halt would quit the image."

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn moveTo: 2 @ 1.
				 Halt now: 'look' ]).
	self
		assert: ((self linesOf: battle play) first: 2)
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann''s AI was stopped: it failed: Halt: look' )
]

{ #category : 'tests' }
SkAITest >> testANameThatIsNoStringOfTheSystemStopsTheAI [
	"Its class could be the player's own, whose code would run in the battle's process."

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn act: (SkCast fighter: 'Ann' spell: 'Strike' asText at: 3 @ 1) ]).
	self assert: (self linesOf: battle play) first equals: 'Ann''s AI was stopped: it sent an action the battle does not know'
]

{ #category : 'tests' }
SkAITest >> testANoteOnSomethingElseThanACellStopsTheAI [

	| battle events |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn note: 'here' at: 'B4' ]).
	events := battle play.
	self assert: events first printString equals: 'Ann''s AI was stopped: it noted on something that is not a cell'
]

{ #category : 'tests' }
SkAITest >> testAReplayGivesTheSameEventsWithoutTheAI [

	| lines |
	lines := self assertReplayOfTurnPlayedBy: [ :turn :ai |
			         turn say: 'Here I go'.
			         turn moveTo: 2 @ 1.
			         turn say: 'Now what?'.
			         1 / 0 ].
	self
		assert: (lines first: 4)
		equals:
		#( 'Ann: Here I go' 'Ann steps from (1@1) to (2@1), facing east' 'Ann: Now what?' 'Ann''s AI was stopped: it failed: ZeroDivide' )
]

{ #category : 'tests' }
SkAITest >> testAReplayIsNotChangedByAnActionTheAIChangesAfterSendingIt [

	| lines |
	lines := self assertReplayOfTurnPlayedBy: [ :turn :ai |
			         | move |
			         move := turn actionToMoveTo: 2 @ 1.
			         turn act: move.
			         move destination setX: 1 setY: 2 ].
	self assert: lines first equals: 'Ann steps from (1@1) to (2@1), facing east'
]

{ #category : 'tests' }
SkAITest >> testAReplayOfATurnStoppedForTimeDoesNotWait [

	| lines record battle replay |
	lines := self assertReplayOfTurnPlayedBy: [ :turn :ai |
			         turn moveTo: 2 @ 1.
			         [ true ] whileTrue ].
	self
		assert: (lines first: 2)
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann''s AI was stopped: it ran out of time' ).
	record := OrderedCollection new.
	battle := self duel.
	battle
		control: 'Ann'
		with: ((TacAIController making: [ SkBlockAI on: [ :turn :ai | [ true ] whileTrue ] ] label: 'Slow' timeLimit: 1 second)
				 recordingIn: record;
				 yourself).
	battle playTurn.
	replay := self duel.
	replay control: 'Ann' with: (TacReplayController of: record).
	self assert: [ replay playTurn ] timeToRun < 100 milliSeconds
]

{ #category : 'tests' }
SkAITest >> testAReplayOutOfStepFails [

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (TacReplayController of: { ('Bob' -> #(  )) }).
	self
		should: [ battle playTurn ]
		raise: Error
		whoseDescriptionIncludes: 'a turn of Bob where Ann''s comes'
		description: 'other fighter'.
	battle := self duel.
	battle control: 'Ann' with: (TacReplayController of: #(  )).
	self
		should: [ battle playTurn ]
		raise: Error
		whoseDescriptionIncludes: 'no more turns'
		description: 'end'
]

{ #category : 'tests' }
SkAITest >> testAStoppedAICannotActInItsEnsureBlocks [
	"Its ensure blocks run after its turn, and an action there stops them. The battle plays in a process of its own, so that a hang fails the test instead of stopping it."

	| battle unwound lines played |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 [ [ true ] whileTrue ] ensure: [
						 unwound := #started.
						 turn endTurn.
						 unwound := #acted ] ]).
	played := Semaphore new.
	[
		lines := self linesOf: battle play.
		played signal ] fork.
	self deny: (played waitTimeoutMilliseconds: 2000) description: 'The battle waits for the AI for ever'.
	self
		assert: lines
		equals: #( 'Ann''s AI was stopped: it ran out of time' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: unwound equals: #started
]

{ #category : 'tests' }
SkAITest >> testAnAIActsThroughItsTurn [

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn moveTo: 2 @ 1.
				 turn cast: 'Strike' on: turn enemies first ]).
	self
		assert: (self linesOf: battle play)
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann casts Strike at (3@1), facing east'
			   'Bob loses 4 HP, 6 left' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkAITest >> testAnAIIsSwitchedDuringTheFight [
	"Bob first does nothing; given SkBruteAI, he walks up and strikes."

	| battle |
	battle := self duelOn: #( '000000' ).
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	battle control: 'Bob' with: (TacAIController ai: SkIdleAI).
	battle
		playTurn;
		playTurn.
	battle control: 'Bob' with: (TacAIController ai: SkBruteAI).
	battle
		playTurn;
		playTurn.
	self assert: (battle fighterNamed: 'Ann') hp equals: 2
]

{ #category : 'tests' }
SkAITest >> testAnAIKnowsHowLongItMayStillThink [

	| battle times |
	times := OrderedCollection new.
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	battle fighters do: [ :each |
			battle control: each name with: (self playedBy: [ :turn :ai |
						 times add: turn timeLeft.
						 (Delay forMilliseconds: 60) wait.
						 times add: turn timeLeft.
						 turn endTurn ]) ].
	battle playTurn.
	self assert: times size equals: 2.
	self assert: times first <= 200 milliSeconds.
	self assert: times first > 150 milliSeconds.
	self assert: times first - times second >= 60 milliSeconds
]

{ #category : 'tests' }
SkAITest >> testAnAIKnowsItMayThinkOnItsReserveUntilItsTurnIsOver [

	| battle times turns |
	times := OrderedCollection new.
	turns := OrderedCollection new.
	battle := self battleOn: #( '000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	battle fighters do: [ :each |
			battle control: each name with: (TacAIController
					 making: [
							 SkBlockAI on: [ :turn :ai |
									 turns add: turn.
									 times add: turn timeLeft.
									 turn endTurn ] ]
					 label: 'Block AI'
					 timeLimit: 100 milliSeconds
					 reserve: 300 milliSeconds) ].
	battle playTurn.
	self assert: times size equals: 1.
	self assert: times first <= 400 milliSeconds.
	self assert: times first > 350 milliSeconds.
	self assert: turns first timeLeft equals: Duration zero
]

{ #category : 'tests' }
SkAITest >> testAnAIStoppedInTheTranscriptLeavesItFree [
	"Its process is terminated, not just suspended, so that it releases the Transcript's lock."

	| battle written |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | [ true ] whileTrue: [ Transcript show: '' ] ]).
	battle play.
	written := Semaphore new.
	[
		Transcript show: ''.
		written signal ] fork.
	self deny: (written waitTimeoutMilliseconds: 1000) description: 'The Transcript is still locked'
]

{ #category : 'tests' }
SkAITest >> testAnAIStopsWhenItEndsItsTurn [

	| battle after |
	battle := self duel.
	after := false.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn endTurn.
				 after := true ]).
	self assert: (self linesOf: battle play) equals: #( 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self deny: after
]

{ #category : 'tests' }
SkAITest >> testAnAIStopsWhenItsActionsEndTheTurn [

	| battle casts |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           maxAp: 100;
				           initiative: 2;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	casts := 0.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 [ true ] whileTrue: [
						 turn cast: 'Strike' at: 1 @ 2.
						 casts := casts + 1 ] ]).
	battle play.
	self assert: casts equals: SkBattle maxActionsPerTurn - 1.
	self assert: battle currentFighter name equals: 'Bob'
]

{ #category : 'tests' }
SkAITest >> testAnAIThatHandlesEveryExceptionIsStoppedAllTheSame [

	| battle aiProcess |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 aiProcess := Processor activeProcess.
				 [ [ true ] whileTrue ]
					 on: Exception
					 do: [ :exception | exception retry ] ]).
	self assert: (self linesOf: battle play) first equals: 'Ann''s AI was stopped: it ran out of time'.
	self assert: aiProcess isTerminated
]

{ #category : 'tests' }
SkAITest >> testAnAIThatSendsAnActionOfItsOwnIsStopped [

	| battle lines |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn act: (SkForgedAction fighter: 'Ann') ]).
	lines := self linesOf: battle playTurn.
	self assert: lines first equals: 'Ann''s AI was stopped: it sent an action the battle does not know'.
	self assert: (battle fighterNamed: 'Bob') hp equals: 10
]

{ #category : 'tests' }
SkAITest >> testAnAIThatThinksTooLongLosesItsTurn [

	| battle aiProcess |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 aiProcess := Processor activeProcess.
				 [ true ] whileTrue ]).
	self
		assert: (self linesOf: battle play)
		equals: #( 'Ann''s AI was stopped: it ran out of time' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' ).
	self assert: aiProcess isTerminated
]

{ #category : 'tests' }
SkAITest >> testAnActionOnTheAIsCopyChangesOnlyTheCopy [

	| battle seen |
	battle := self duel.
	seen := OrderedCollection new.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn battle apply: (SkMove fighter: 'Ann' to: 1 @ 2).
				 seen add: turn me position.
				 turn moveTo: 2 @ 1.
				 seen
					 add: turn me position;
					 add: turn me mp ]).
	battle play.
	self assert: seen asArray equals: {
			(1 @ 2).
			(2 @ 1).
			2 }.
	self
		assert: (self linesOf: battle log)
		equals: #( 'Round 1: Ann starts the turn with 6 AP and 3 MP' 'Ann steps from (1@1) to (2@1), facing east'
			   'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests' }
SkAITest >> testAnErrorStopsTheAIAndEndsTheTurn [

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn moveTo: 2 @ 1.
				 1 / 0 ]).
	self
		assert: (self linesOf: battle play)
		equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann''s AI was stopped: it failed: ZeroDivide'
			   'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests' }
SkAITest >> testAnIllegalActionEndsTheTurn [

	| battle after events |
	battle := self duel.
	after := false.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn cast: 'Strike' at: 5 @ 2.
				 after := true ]).
	events := battle play.
	self deny: after.
	self assert: events first isRejected.
	self assert: events first reason equals: 'the cell is out of range'.
	self
		assert: (self linesOf: events allButFirst)
		equals: #( 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests - turn' }
SkAITest >> testCellsToCastAreInReadingOrder [

	| battle |
	battle := self duel.
	self assert: (self answerOf: [ :turn | turn cellsToCast: 'Strike' ] in: battle) equals: {
			(2 @ 1).
			(1 @ 2) }
]

{ #category : 'tests' }
SkAITest >> testEachFighterKeepsItsOwnAIForTheWholeBattle [
	"Ann, who plays first, dies of exhaustion as her last turn starts: Bob's last turn is that of the round before."

	| battle controller remarks |
	battle := self battleOn: #( '00000' ) with: {
			          (self fighter: 'Ann' team: #red at: 1 @ 1).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1) }.
	controller := self playedBy: [ :turn :ai |
			              ai notes at: #turns put: (ai notes at: #turns ifAbsent: [ 0 ]) + 1.
			              turn say: 'turn ' , (ai notes at: #turns) printString ].
	battle control: 'Ann' with: controller.
	battle control: 'Bob' with: controller.
	remarks := (self linesOf: battle play) select: [ :each | each includesSubstring: ': turn' ].
	self assert: (remarks first: 4) equals: #( 'Ann: turn 1' 'Bob: turn 1' 'Ann: turn 2' 'Bob: turn 2' ).
	self assert: remarks last equals: 'Bob: turn ' , (battle round - 1) printString
]

{ #category : 'tests - turn' }
SkAITest >> testMoveAwayGoesToTheFarthestCellThenTheShorterWalkThenReadingOrder [

	| battle |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 2 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 1 @ 1) }.
	self
		assert: (self
				 answerOf: [ :turn |
						 turn moveAwayFrom: turn enemies first.
						 turn me position ]
				 in: battle)
		equals: 5 @ 1
]

{ #category : 'tests - turn' }
SkAITest >> testMoveTowardStaysNextToTheFighter [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 2 @ 1) }.
	self
		assert: (self
				 answerOf: [ :turn |
						 turn moveToward: turn enemies first.
						 turn me mp ]
				 in: battle)
		equals: 3
]

{ #category : 'tests - turn' }
SkAITest >> testMoveTowardWalksAsFarAsTheMpGo [

	| battle |
	battle := self battleOn: #( '00000000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 8 @ 1) }.
	self
		assert: (self
				 answerOf: [ :turn |
						 turn moveToward: turn enemies first.
						 turn me position ]
				 in: battle)
		equals: 4 @ 1
]

{ #category : 'tests - turn' }
SkAITest >> testNearestCountsCellsAlongTheGridAndTiesGoToTheFirst [

	| battle |
	battle := self battleOn: #( '00000' '00000' '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1).
			          ((self fighter: 'Cid' team: #blue at: 2 @ 2)
				           maxHp: 5;
				           yourself) }.
	self assert: (self answerOf: [ :turn | (turn nearest: turn enemies) name ] in: battle) equals: 'Bob'
]

{ #category : 'tests' }
SkAITest >> testNewAIMakesAClassThatPlaysFromATemplate [

	| aiClass battle |
	[
		aiClass := SkAI newAIIn: 'Skirmish-Test-NewAIs'.
		self assert: (aiClass name beginsWith: 'MyAI').
		self assert: aiClass superclass equals: SkAI.
		battle := self duelOn: #( '000000' ).
		battle control: 'Ann' with: (TacAIController ai: aiClass).
		self
			assert: (self linesOf: battle play)
			equals: #( 'Ann steps from (1@1) to (2@1), facing east' 'Ann casts Strike at (3@1), facing east'
				   'Bob loses 4 HP, 6 left' 'Ann casts Strike at (3@1), facing east' 'Bob loses 4 HP, 2 left' 'Ann ends the turn'
				   'Round 1: Bob starts the turn with 6 AP and 3 MP' ) ] ensure: [ self class removePackageNamed: 'Skirmish-Test-NewAIs' ]
]

{ #category : 'tests' }
SkAITest >> testNotesComeWithThePlayButStayOutOfTheLog [

	| battle notes |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 turn note: 42 at: 2 @ 1.
				 turn note: 'target' on: turn enemies first ]).
	notes := battle play select: [ :each | each isKindOf: SkCellNote ].
	self assert: (notes collect: [ :each | each printString ] as: Array) equals: {
			'Ann noted ''42'' at (2@1)'.
			('Ann noted ''target'' at ' , (battle fighterNamed: 'Bob') position printString) }.
	self assert: notes first fighter name equals: 'Ann'.
	battle log do: [ :each | self deny: (each isKindOf: SkExplanation) ]
]

{ #category : 'tests' }
SkAITest >> testPlayStopsWhenAPersonsTurnComes [

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	battle play.
	self assert: battle currentFighter name equals: 'Bob'.
	self deny: battle isAIToPlay.
	self assertEmpty: battle play.
	self assertEmpty: battle playTurn
]

{ #category : 'tests' }
SkAITest >> testRemarksAreCutAndCounted [

	| battle remarks |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | 30 timesRepeat: [ turn say: (String new: 500 withAll: $a) ] ]).
	remarks := battle play select: [ :each | each isKindOf: SkRemark ].
	self assert: remarks size equals: TacAIRunner maxRemarksPerTurn.
	self assert: remarks first text size equals: TacAIRunner maxRemarkSize
]

{ #category : 'tests' }
SkAITest >> testRemarksComeWithThePlayButStayOutOfTheLog [

	| battle events |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai | turn say: 'Waiting for Bob' ]).
	events := battle play.
	self assert: events first printString equals: 'Ann: Waiting for Bob'.
	self
		assert: (self linesOf: battle log)
		equals:
		#( 'Round 1: Ann starts the turn with 6 AP and 3 MP' 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests' }
SkAITest >> testTheAIIsMadeAndRunsBelowTheBattlesProcess [

	| battle maker player priority |
	battle := self duel.
	battle control: 'Ann' with: (TacAIController
			 making: [
					 maker := Processor activeProcess.
					 SkBlockAI on: [ :turn :ai |
							 player := Processor activeProcess.
							 priority := Processor activePriority ] ]
			 label: 'Block AI').
	battle play.
	self assert: maker identicalTo: player.
	self deny: player identicalTo: Processor activeProcess.
	self assert: priority < Processor activePriority
]

{ #category : 'tests - samples' }
SkAITest >> testTheBruteWalksThenHitsAsOftenAsItCan [

	| battle |
	battle := self battleOn: #( '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 5 @ 1) }.
	battle control: 'Ann' with: (TacAIController ai: SkBruteAI).
	battle playTurn.
	self assert: (battle fighterNamed: 'Ann') position equals: 4 @ 1.
	self assert: (battle fighterNamed: 'Bob') hp equals: 2
]

{ #category : 'tests' }
SkAITest >> testTheCopyAnAIGetsSharesNothingItCouldChange [
	"Six rounds of a match with traps, shields, beacons and fog, then every object the battle and its copy both reach: each one is read-only."

	| battle shared |
	battle := (SkMatch
		           red: SkTeam snares
		           blue: SkTeam shell
		           on: SkArenaMap fen
		           withFog: true) newBattle.
	[ battle marks isEmpty or: [ battle round < 3 ] ] whileTrue: [ battle playTurn ].
	shared := (self objectsReachedFrom: battle) intersection: (self objectsReachedFrom: battle copy).
	self assert: (shared anySatisfy: [ :each | each class == SkMark ]).
	self assertEmpty: (shared reject: [ :each | each isReadOnlyObject ])
]

{ #category : 'tests' }
SkAITest >> testTheEnsureBlocksOfAnAIRunAfterItsTurnWithoutActing [

	| battle unwound lines |
	battle := self duel.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 [ turn endTurn ] ensure: [
						 turn say: 'Too late'.
						 unwound := true ] ]).
	lines := self linesOf: battle play.
	self assert: lines first equals: 'Ann ends the turn'.
	self deny: (lines includes: 'Ann: Too late').
	self assert: unwound
]

{ #category : 'tests' }
SkAITest >> testTheFightersTheAIHoldsShowWhatItsActionsDid [

	| battle seen |
	battle := self duel.
	seen := OrderedCollection new.
	battle control: 'Ann' with: (self playedBy: [ :turn :ai |
				 | bob |
				 bob := turn enemies first.
				 seen add: bob hp.
				 turn moveTo: 2 @ 1.
				 turn cast: 'Strike' on: bob.
				 seen
					 add: bob hp;
					 add: turn me position;
					 add: turn me ap ]).
	battle play.
	self assert: seen asArray equals: {
			10.
			6.
			(2 @ 1).
			3 }
]

{ #category : 'tests - samples' }
SkAITest >> testTheHealerHealsTheMostHurtFirst [

	| battle |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ((SkFighter named: 'Eve' team: #red)
				           position: 1 @ 1;
				           initiative: 1;
				           addSpell: self mend;
				           yourself).
			          ((self fighter: 'Abe' team: #red at: 2 @ 1)
				           loseHp: 2;
				           yourself).
			          ((self fighter: 'Ann' team: #red at: 1 @ 2)
				           loseHp: 6;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 5 @ 2) }.
	battle control: 'Eve' with: (TacAIController ai: SkHealerAI).
	self
		assert: ((self linesOf: battle playTurn) first: 2)
		equals: #( 'Eve casts Mend at (1@2), facing south' 'Ann gains 3 HP, 7 now' )
]

{ #category : 'tests - samples' }
SkAITest >> testTheMageBlastsWhereItHitsTheMostEnemies [

	| battle |
	battle := self battleOn: #( '00000' '00000' ) with: {
			          ((SkFighter named: 'Ben' team: #red)
				           position: 1 @ 1;
				           initiative: 1;
				           addSpell: self fireball;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 4 @ 1).
			          (self fighter: 'Dee' team: #blue at: 4 @ 2) }.
	battle control: 'Ben' with: (TacAIController ai: SkMageAI).
	self assert: ((self linesOf: battle playTurn) includes: 'Ben casts Fireball at (4@1), facing east').
	self assert: ((battle enemiesOf: (battle fighterNamed: 'Ben')) collect: [ :each | each hp ] as: Array) equals: #( 7 7 )
]

{ #category : 'tests - samples' }
SkAITest >> testTheMageStepsBackFromACloseEnemy [

	| battle |
	battle := self battleOn: #( '000000' ) with: {
			          ((SkFighter named: 'Ben' team: #red)
				           position: 2 @ 1;
				           initiative: 1;
				           addSpell: self fireball;
				           yourself).
			          (self fighter: 'Cid' team: #blue at: 1 @ 1) }.
	battle control: 'Ben' with: (TacAIController ai: SkMageAI).
	battle playTurn.
	self assert: (battle fighterNamed: 'Ben') position equals: 5 @ 1.
	self assert: (battle fighterNamed: 'Cid') hp equals: 7
]

{ #category : 'tests' }
SkAITest >> testTheSameStartAndAIsGiveTheSameFight [

	| logOf |
	logOf := [
		         | battle |
		         battle := self battleOn: #( '000000' '001100' '000000' ) with: {
				                   (self fighter: 'Ann' team: #red at: 1 @ 1).
				                   ((self fighter: 'Ben' team: #red at: 1 @ 3)
					                    addSpell: self fireball;
					                    yourself).
				                   (self fighter: 'Cid' team: #blue at: 6 @ 1).
				                   ((self fighter: 'Dee' team: #blue at: 6 @ 3)
					                    addSpell: self mend;
					                    yourself) }.
		         battle control: 'Ann' with: (TacAIController ai: SkBruteAI).
		         battle control: 'Ben' with: (TacAIController ai: SkMageAI).
		         battle control: 'Cid' with: (TacAIController ai: SkBruteAI).
		         battle control: 'Dee' with: (TacAIController ai: SkHealerAI).
		         battle play.
		         self assert: battle isOver.
		         battle logString ].
	self assert: logOf value equals: logOf value
]

{ #category : 'tests' }
SkAITest >> testTheTurnEndsWhenTheAIReturns [

	| battle |
	battle := self duel.
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	self assert: (self linesOf: battle play) equals: #( 'Ann ends the turn' 'Round 1: Bob starts the turn with 6 AP and 3 MP' )
]

{ #category : 'tests - turn' }
SkAITest >> testWeakestHasTheFewestHp [

	| battle |
	battle := self battleOn: #( '00000' '00000' '00000' ) with: {
			          ((self fighter: 'Ann' team: #red at: 1 @ 1)
				           initiative: 1;
				           yourself).
			          (self fighter: 'Bob' team: #blue at: 3 @ 1).
			          ((self fighter: 'Cid' team: #blue at: 2 @ 3)
				           maxHp: 5;
				           yourself) }.
	self assert: (self answerOf: [ :turn | (turn weakest: turn enemies) name ] in: battle) equals: 'Cid'
]
