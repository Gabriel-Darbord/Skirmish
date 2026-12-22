Extension { #name : 'SkArrived' }

{ #category : '*Skirmish-View' }
SkArrived >> isShownOn: aBoardMap [
	"My fighter is not on the board yet: its side knows of it, and whoever sees its cell."

	^ (aBoardMap showsThoughtsOf: fighter name) or: [ aBoardMap showsCell: cell ]
]

{ #category : '*Skirmish-View' }
SkArrived >> logLine [
	"The board shows where."

	^ '{1} arrives' format: { fighter name }
]

{ #category : '*Skirmish-View' }
SkArrived >> playOn: aBattleView [

	aBattleView showArrival: self
]
