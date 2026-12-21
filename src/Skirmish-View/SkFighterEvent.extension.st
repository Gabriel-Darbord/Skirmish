Extension { #name : 'SkFighterEvent' }

{ #category : '*Skirmish-View' }
SkFighterEvent >> isKnownBy: aTeam [
	"A team knows what its own fighters do and what happens to them."

	^ fighter team = aTeam
]

{ #category : '*Skirmish-View' }
SkFighterEvent >> isShownOn: aBoardMap [
	"Seen when my fighter is."

	^ aBoardMap showsFighterNamed: fighter name
]
