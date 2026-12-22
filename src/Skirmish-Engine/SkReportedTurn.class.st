"
I am a turn of a finished match, in its report (see SkMatchReport): its number, its round, whose turn it was, and the balance of the battle before and after it. The balance is how far ahead the red team was, as the tactician sees it (SkTacticianAI>>balanceOf:for:): below 0, blue was ahead.
"
Class {
	#name : 'SkReportedTurn',
	#superclass : 'Object',
	#instVars : [
		'number',
		'fighterName',
		'side',
		'round',
		'before',
		'after'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkReportedTurn class >> number: aNumber of: aFighter round: aRound from: aBalance to: anotherBalance [
	"The turn of aFighter in round aRound, which took the balance of the battle from aBalance to anotherBalance, both in favour of red."

	^ self new
		  setNumber: aNumber
		  fighter: aFighter
		  round: aRound
		  before: aBalance
		  after: anotherBalance
]

{ #category : 'accessing' }
SkReportedTurn >> after [
	"The balance once the turn is over: how far ahead red is, or blue when it is below 0."

	^ after
]

{ #category : 'accessing' }
SkReportedTurn >> before [
	"The balance as the turn starts: how far ahead red is, or blue when it is below 0."

	^ before
]

{ #category : 'accessing' }
SkReportedTurn >> costFor: aSide [
	"How much aSide lost of its lead in the turn: below 0, it gained."

	^ aSide = #red
		  ifTrue: [ before - after ]
		  ifFalse: [ after - before ]
]

{ #category : 'accessing' }
SkReportedTurn >> fighterName [

	^ fighterName
]

{ #category : 'accessing' }
SkReportedTurn >> number [
	"1 for the first turn of the match."

	^ number
]

{ #category : 'printing' }
SkReportedTurn >> printOn: aStream [

	aStream
		nextPutAll: 'Turn ';
		print: number;
		nextPutAll: ', round ';
		print: round;
		nextPutAll: ': ';
		nextPutAll: fighterName;
		nextPutAll: ' of ';
		nextPutAll: side
]

{ #category : 'accessing' }
SkReportedTurn >> round [

	^ round
]

{ #category : 'initialization' }
SkReportedTurn >> setNumber: aNumber fighter: aFighter round: aRound before: aBalance after: anotherBalance [

	number := aNumber.
	fighterName := aFighter name.
	side := aFighter team.
	round := aRound.
	before := aBalance.
	after := anotherBalance
]

{ #category : 'accessing' }
SkReportedTurn >> side [
	"The side of the fighter whose turn it was, #red or #blue."

	^ side
]
