Extension { #name : 'SkMoved' }

{ #category : '*Skirmish-View' }
SkMoved >> isShownOn: aBoardMap [
	"Seen when my fighter is seen where it stands, or where it steps."

	^ (super isShownOn: aBoardMap) or: [ aBoardMap showsCell: to ]
]

{ #category : '*Skirmish-View' }
SkMoved >> playOn: aBattleView [

	aBattleView showStep: self
]
