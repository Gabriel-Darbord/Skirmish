"
I show the grid from above: a cell is a square, its corners the top left, the top right, the bottom right and the bottom left ones, where IsoProjection answers the top, the right, the bottom and the left ones of a diamond.
"
Class {
	#name : 'SkTopProjection',
	#superclass : 'IsoProjection',
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'converting' }
SkTopProjection >> gridToScreen: aGridPoint [
	"Integer grid points are the top left corners of cells."

	^ origin + (aGridPoint x * tileWidth @ (aGridPoint y * tileHeight))
]

{ #category : 'initialization' }
SkTopProjection >> initialize [

	super initialize.
	tileWidth := 48.
	tileHeight := 48
]

{ #category : 'converting' }
SkTopProjection >> screenToGrid: aScreenPoint [

	^ aScreenPoint - origin / (tileWidth @ tileHeight)
]
