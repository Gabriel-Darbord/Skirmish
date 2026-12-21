Extension { #name : 'TacRejected' }

{ #category : '*Skirmish-View' }
TacRejected >> isKnownBy: aTeam [

	^ true
]

{ #category : '*Skirmish-View' }
TacRejected >> isShownOn: aBoardMap [
	"I show in the status, not in the log (see logOn:)."

	^ true
]

{ #category : '*Skirmish-View' }
TacRejected >> logOn: aPanel [
	"A rejection shows in the status until the next action, not in the log."

	
]

{ #category : '*Skirmish-View' }
TacRejected >> playOn: aBattleView [

	aBattleView showRejection: self
]
