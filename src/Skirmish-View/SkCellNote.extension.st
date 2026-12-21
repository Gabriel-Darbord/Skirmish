Extension { #name : 'SkCellNote' }

{ #category : '*Skirmish-View' }
SkCellNote >> logOn: aPanel [
	"I stay out of the log: an AI that weighs thirty cells would bury the fight. The board shows me."

	
]

{ #category : '*Skirmish-View' }
SkCellNote >> playOn: aBattleView [

	aBattleView showNote: self
]
