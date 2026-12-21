Extension { #name : 'SkSpellCast' }

{ #category : '*Skirmish-View' }
SkSpellCast >> isShownOn: aBoardMap [
	"Seen when my caster is, or the cell it aims at: a side knows who hits it, if not from where."

	^ (super isShownOn: aBoardMap) or: [ aBoardMap showsCell: cell ]
]

{ #category : '*Skirmish-View' }
SkSpellCast >> playOn: aBattleView [

	aBattleView showSpellCast: self
]
