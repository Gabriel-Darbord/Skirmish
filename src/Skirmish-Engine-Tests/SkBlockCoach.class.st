"
I am a coach for tests: my class side holds a block for each question a test wants to answer, given the sheet. I answer the others plainly.
"
Class {
	#name : 'SkBlockCoach',
	#superclass : 'SkCoach',
	#classInstVars : [
		'answers'
	],
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'answering' }
SkBlockCoach class >> answer: aSelector with: aBlock [
	"Answer the question aSelector, such as #banIn:, with aBlock, given the sheet and the coach, until reset."

	answers ifNil: [ answers := Dictionary new ].
	answers at: aSelector put: aBlock
]

{ #category : 'answering' }
SkBlockCoach class >> answerOf: aCoach to: aSelector in: aDraft else: aBlock [

	answers ifNil: [ ^ aBlock value ].
	^ answers at: aSelector ifPresent: [ :answer | answer cull: aDraft cull: aCoach ] ifAbsent: aBlock
]

{ #category : 'testing' }
SkBlockCoach class >> isAbstract [
	"Not a coach for players: SkCoach all leaves me out."

	^ true
]

{ #category : 'answering' }
SkBlockCoach class >> reset [

	answers := nil
]

{ #category : 'deciding' }
SkBlockCoach >> banIn: aDraft [

	^ self class
		  answerOf: self
		  to: #banIn:
		  in: aDraft
		  else: [ super banIn: aDraft ]
]

{ #category : 'deciding' }
SkBlockCoach >> pickIn: aDraft [

	^ self class
		  answerOf: self
		  to: #pickIn:
		  in: aDraft
		  else: [ super pickIn: aDraft ]
]

{ #category : 'deciding' }
SkBlockCoach >> placesIn: aDraft [

	^ self class
		  answerOf: self
		  to: #placesIn:
		  in: aDraft
		  else: [ super placesIn: aDraft ]
]
