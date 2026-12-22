"
I say which turns of a finished match are worth a look.

My turns tell how the fight went: the balance of the battle before and after each, in the eyes of the tactician. They cost one replay. costliestTurns are the three that cost the team that lost the most.

tryOtherTurnsDo: looks for the turns that decide the match. For each turn of the team that lost, the fight goes back to just before it, the tactician plays that one turn, and the AIs play on. It takes seconds, as the AIs think again. otherTurns then holds those after which the team would have won, drawn, or lost by less, the best first. changedFighters names the fighters whose AI no longer plays as it did in the match.

A match without a winner has no team that lost: I have only its turns.

	(SkMatchReport on: (SkMatch red: SkTeam trio blue: SkTeam shell on: SkArenaMap field) play)
		tryOtherTurnsDo: [ :tried :total | ];
		otherTurns
"
Class {
	#name : 'SkMatchReport',
	#superclass : 'Object',
	#instVars : [
		'result',
		'turns',
		'otherTurns',
		'changedFighters'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkMatchReport class >> on: aMatchResult [

	^ self new setResult: aMatchResult
]

{ #category : 'accessing' }
SkMatchReport >> changedFighters [
	"The names of the fighters whose AI, as it is now, would not have played the match as it did. Their code changed since: my other turns come from the new code. Known once tryOtherTurnsDo: has run."

	^ changedFighters asArray
]

{ #category : 'accessing' }
SkMatchReport >> costliestTurns [
	"The three turns, of either team, that cost the team that lost the most, the costliest first. Fewer when fewer cost it anything."

	| side costly |
	self hasLoser ifFalse: [ ^ #(  ) ].
	side := self losingSide.
	costly := (turns select: [ :each | (each costFor: side) > 0 ]) sorted: [ :a :b | (a costFor: side) >= (b costFor: side) ].
	^ costly first: (3 min: costly size)
]

{ #category : 'accessing' }
SkMatchReport >> gainOf: anOtherTurn [
	"How much less behind the team that lost is at the end of the fight of anOtherTurn than at the end of the match."

	^ anOtherTurn balance - (SkTacticianAI new balanceOf: result battle for: self losingSide)
]

{ #category : 'testing' }
SkMatchReport >> hasLoser [

	^ result battle isDraw not
]

{ #category : 'testing' }
SkMatchReport >> hasTriedOtherTurns [

	^ otherTurns isNotNil
]

{ #category : 'initialization' }
SkMatchReport >> initialize [

	super initialize.
	changedFighters := OrderedCollection new
]

{ #category : 'accessing' }
SkMatchReport >> losingSide [
	"#red or #blue. A draw has none."

	self hasLoser ifFalse: [ ^ self error: 'Nobody lost a draw' ].
	^ SkMatch sideAgainst: result battle winner
]

{ #category : 'accessing' }
SkMatchReport >> losingTeam [

	^ result match teamOn: self losingSide
]

{ #category : 'accessing' }
SkMatchReport >> otherTurns [
	"The turns of the team that lost after which, had the tactician played them, it would have won, drawn, or lost by less, the best first. Nil until tryOtherTurnsDo: has run."

	^ otherTurns
]

{ #category : 'reading' }
SkMatchReport >> readTurns [
	"Play the match again, without its AIs, and weigh the battle after each turn."

	| judge battle balance |
	judge := SkTacticianAI new.
	battle := result newReplay.
	balance := judge balanceOf: battle for: #red.
	^ (1 to: result record size) collect: [ :number |
			  | fighter round before |
			  fighter := battle currentFighter.
			  round := battle round.
			  before := balance.
			  battle playTurn.
			  balance := judge balanceOf: battle for: #red.
			  SkReportedTurn
				  number: number
				  of: fighter
				  round: round
				  from: before
				  to: balance ]
]

{ #category : 'accessing' }
SkMatchReport >> result [

	^ result
]

{ #category : 'initialization' }
SkMatchReport >> setResult: aMatchResult [

	result := aMatchResult.
	turns := self readTurns
]

{ #category : 'trying' }
SkMatchReport >> tryOtherTurnsDo: aBlock [
	"Have the tactician play each turn of the team that lost, one at a time, and the AIs play on after it (see otherTurns). aBlock takes the number of the try about to start, and how many there are."

	| own others |
	own := turns select: [ :each | each side = self losingSide ].
	others := OrderedCollection new.
	changedFighters removeAll.
	own withIndexDo: [ :each :index |
			aBlock value: index value: own size.
			self
				tryTurn: each
				ifOther: [ :other | (other changesTheOutcome or: [ (self gainOf: other) >= 1 ]) ifTrue: [ others add: other ] ] ].
	otherTurns := others asArray sorted: #score descending , #balance descending
]

{ #category : 'trying' }
SkMatchReport >> tryTurn: aReportedTurn ifOther: aBlock [
	"Go back to just before aReportedTurn, have the tactician play it, then the AIs play on to the end. aBlock takes the SkOtherTurn. It does not run when the tactician does what the AI did: the fight would be the same."

	| branch |
	branch := result replay branchAt: aReportedTurn number - 1.
	branch differences do: [ :each | changedFighters addIfNotPresent: each value ].
	branch playNextTurnWith: (TacAIController ai: SkTacticianAI).
	(TacAIRunner transcript: branch replay record last value matches: (result record at: aReportedTurn number) value) ifTrue: [
		^ self ].
	branch battle play.
	aBlock value: (SkOtherTurn
			 of: aReportedTurn
			 result: (SkMatchResult match: result match battle: branch battle record: branch replay record asArray))
]

{ #category : 'accessing' }
SkMatchReport >> turns [
	"Every turn of the match, in order."

	^ turns
]
