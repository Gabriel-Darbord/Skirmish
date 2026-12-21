Extension { #name : 'SkTurnEnded' }

{ #category : '*Skirmish-View' }
SkTurnEnded >> isKnownBy: aTeam [

	^ true
]

{ #category : '*Skirmish-View' }
SkTurnEnded >> isShownOn: aBoardMap [
	"Everyone knows the turn order."

	^ true
]
