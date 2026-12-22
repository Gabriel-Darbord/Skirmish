"
I am a sentry who keeps its post, whatever happens to the others: I play once an enemy comes within 5 cells of me, or hurts me. A captain who lets his men do the work.
"
Class {
	#name : 'SkWardenAI',
	#superclass : 'SkSentryAI',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'playing' }
SkWardenAI >> wakesIn: aTurn [

	^ aTurn me isHurt or: [ self isWatchCrossedAround: aTurn me in: aTurn ]
]
