"
I say which goals of a challenge a finished battle met. `lines` gives one line per goal, as the panel shows them.
"
Class {
	#name : 'SkVerdict',
	#superclass : 'Object',
	#instVars : [
		'goals',
		'met'
	],
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'instance creation' }
SkVerdict class >> goals: someGoals met: someMetGoals [

	^ self new setGoals: someGoals met: someMetGoals
]

{ #category : 'accessing' }
SkVerdict >> goals [

	^ goals
]

{ #category : 'testing' }
SkVerdict >> isComplete [
	"Whether every goal was met."

	^ met size = goals size
]

{ #category : 'testing' }
SkVerdict >> isMet: aGoal [

	^ met includes: aGoal
]

{ #category : 'printing' }
SkVerdict >> lines [
	"A line per goal, in the challenge's order, saying whether it was met."

	^ goals collect: [ :each |
			  ((self isMet: each)
				   ifTrue: [ 'Met: ' ]
				   ifFalse: [ 'Missed: ' ]) , each printString ]
]

{ #category : 'accessing' }
SkVerdict >> metCount [

	^ met size
]

{ #category : 'printing' }
SkVerdict >> printOn: aStream [

	aStream
		print: met size;
		nextPutAll: ' of ';
		print: goals size;
		nextPutAll: ' goals'
]

{ #category : 'initialization' }
SkVerdict >> setGoals: someGoals met: someMetGoals [

	goals := someGoals asArray.
	met := someMetGoals asArray
]
