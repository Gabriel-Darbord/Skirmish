"
The battle stopped a fighter's AI before it ended its turn: it ran out of time, signalled an error, or sent a request the battle does not take. The turn then ends. Like every explanation, I stay out of the log.
"
Class {
	#name : 'SkAIStopped',
	#superclass : 'SkExplanation',
	#instVars : [
		'reason'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkAIStopped class >> fighter: aFighter reason: aString [

	^ (self fighter: aFighter) setReason: aString
]

{ #category : 'printing' }
SkAIStopped >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: '''s AI was stopped: ';
		nextPutAll: reason
]

{ #category : 'accessing' }
SkAIStopped >> reason [

	^ reason
]

{ #category : 'initialization' }
SkAIStopped >> setReason: aString [

	reason := aString
]
