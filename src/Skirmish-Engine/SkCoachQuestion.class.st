"
I am what a side's coach must decide at a step of a draft (see SkMatchDraft): step is #ban, #pick or #place, and sheet the draft as the coach may see it.

askTo: a coach answers what it decides. When the coach runs in its player's VM, I travel there and find its class by its name: answerKeeping: makes the coach at its first question and turns its answer into fields (see TacPlayerMachine>>ask:within:ifFailed:).
"
Class {
	#name : 'SkCoachQuestion',
	#superclass : 'Object',
	#instVars : [
		'step',
		'sheet',
		'coachName'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkCoachQuestion class >> step: aSymbol sheet: aDraftSheet coach: aName [
	"aName is the name of the coach's class."

	^ self new setStep: aSymbol sheet: aDraftSheet coachName: aName
]

{ #category : 'asking' }
SkCoachQuestion >> answerKeeping: aDictionary [
	"The answer as fields: the name of a character, or nil for none, or the cells. The coach is kept under a class, as the AIs are under the names of their fighters."

	| answer |
	answer := self askTo: (aDictionary at: SkCoach ifAbsentPut: [ self coachClass new ]).
	step = #place ifTrue: [ ^ answer ].
	(answer isKindOf: SkCharacter) ifTrue: [ ^ { answer name } ].
	(answer isNil or: [ answer isString ]) ifFalse: [ self error: 'answered something that is not a character' ].
	^ { answer }
]

{ #category : 'asking' }
SkCoachQuestion >> askTo: aCoach [

	step = #ban ifTrue: [ ^ aCoach banIn: sheet ].
	step = #pick ifTrue: [ ^ aCoach pickIn: sheet ].
	^ aCoach placesIn: sheet
]

{ #category : 'private' }
SkCoachQuestion >> coachClass [

	^ Smalltalk globals at: coachName asSymbol ifAbsent: [ self error: 'there is no class ' , coachName ]
]

{ #category : 'initialization' }
SkCoachQuestion >> setStep: aSymbol sheet: aDraftSheet coachName: aName [

	step := aSymbol.
	sheet := aDraftSheet.
	coachName := aName
]
