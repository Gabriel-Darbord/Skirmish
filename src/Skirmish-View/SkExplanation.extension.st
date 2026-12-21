Extension { #name : 'SkExplanation' }

{ #category : '*Skirmish-View' }
SkExplanation >> isShownOn: aBoardMap [
	"In fog, a side reads only what its own AIs say: the others' would tell what they see."

	^ aBoardMap showsThoughtsOf: fighter name
]

{ #category : '*Skirmish-View' }
SkExplanation >> logOn: aPanel [
	"Add my line to the log of aPanel, as a note: dimmer than the actions I explain."

	aPanel addLogNote: self printString
]
