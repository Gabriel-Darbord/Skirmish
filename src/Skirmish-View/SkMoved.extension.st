Extension { #name : 'SkMoved' }

{ #category : '*Skirmish-View' }
SkMoved >> forecastOn: aForecast [

	(aForecast changeOf: fighter) move: self isWalk: true
]

{ #category : '*Skirmish-View' }
SkMoved >> isShownOn: aBoardMap [
	"Seen when my fighter is seen where it stands, or where it steps."

	^ (super isShownOn: aBoardMap) or: [ aBoardMap showsCell: to ]
]

{ #category : '*Skirmish-View' }
SkMoved >> logLine [
	"The board shows the way."

	^ nil
]

{ #category : '*Skirmish-View' }
SkMoved >> playOn: aBattleView [

	aBattleView showStep: self
]
