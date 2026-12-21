"
I test the map: its rows, heights, water, neighbours, steps, distances and facings.
"
Class {
	#name : 'SkTerrainTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkTerrainTest >> testCellsBetweenAreTheSameBothWays [

	| terrain |
	terrain := SkTerrain rows: #( '00000' '00000' '00000' '00000' ).
	terrain cellsDo: [ :a |
		terrain cellsDo: [ :b | self assert: (terrain cellsBetween: a and: b) asArray equals: (terrain cellsBetween: b and: a) asArray ] ]
]

{ #category : 'tests' }
SkTerrainTest >> testCellsBetweenAreThoseTheLineCrossesInside [
	"Along a row, every cell between. Along a diagonal, only the diagonal cells: the line touches the others at a corner. Off both, the cells on each side of an edge the line crosses."

	| terrain |
	terrain := SkTerrain rows: #( '00000' '00000' '00000' ).
	self assert: (terrain cellsBetween: 1 @ 1 and: 4 @ 1) asArray equals: {
			(2 @ 1).
			(3 @ 1) }.
	self assert: (terrain cellsBetween: 1 @ 1 and: 3 @ 3) asArray equals: { (2 @ 2) }.
	self assert: (terrain cellsBetween: 1 @ 1 and: 3 @ 2) asArray equals: {
			(2 @ 1).
			(2 @ 2) }.
	self assertEmpty: (terrain cellsBetween: 1 @ 1 and: 2 @ 1).
	self assertEmpty: (terrain cellsBetween: 1 @ 1 and: 1 @ 1)
]

{ #category : 'tests' }
SkTerrainTest >> testCellsComeInReadingOrder [

	| cells |
	cells := OrderedCollection new.
	(SkTerrain rows: #( '0~0' '120' )) cellsDo: [ :each | cells add: each ].
	self assert: cells asArray equals: {
			(1 @ 1).
			(2 @ 1).
			(3 @ 1).
			(1 @ 2).
			(2 @ 2).
			(3 @ 2) }
]

{ #category : 'tests' }
SkTerrainTest >> testDistanceCountsCellsAlongTheGrid [

	| terrain |
	terrain := SkTerrain width: 5 height: 5.
	self assert: (terrain distanceFrom: 1 @ 1 to: 4 @ 3) equals: 5.
	self assert: (terrain distanceFrom: 4 @ 3 to: 1 @ 1) equals: 5.
	self assert: (terrain distanceFrom: 2 @ 2 to: 2 @ 2) equals: 0
]

{ #category : 'tests' }
SkTerrainTest >> testFacingFollowsTheLongerAxis [

	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 5 @ 3 ifSame: [ nil ]) equals: #east.
	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 1 @ 2 ifSame: [ nil ]) equals: #west.
	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 3 @ 5 ifSame: [ nil ]) equals: #south.
	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 2 @ 1 ifSame: [ nil ]) equals: #north.
	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 3 @ 3 ifSame: [ nil ]) equals: #east.
	self assert: (SkTerrain facingFrom: 2 @ 2 toward: 2 @ 2 ifSame: [ #kept ]) equals: #kept
]

{ #category : 'tests' }
SkTerrainTest >> testNeighboursAreTheFourCellsInsideTheMapNorthEastSouthWest [

	| terrain |
	terrain := SkTerrain width: 3 height: 3.
	self assert: (terrain neighboursOf: 2 @ 2) equals: {
			(2 @ 1).
			(3 @ 2).
			(2 @ 3).
			(1 @ 2) }.
	self assert: (terrain neighboursOf: 1 @ 1) equals: {
			(2 @ 1).
			(1 @ 2) }
]

{ #category : 'tests' }
SkTerrainTest >> testRowsGiveSizeHeightsAndWater [

	| terrain |
	terrain := SkTerrain rows: #( '012' '~30' ).
	self assert: terrain width equals: 3.
	self assert: terrain height equals: 2.
	self assert: (terrain heightAt: 3 @ 1) equals: 2.
	self assert: (terrain heightAt: 2 @ 2) equals: 3.
	self assert: (terrain isWaterAt: 1 @ 2).
	self deny: (terrain isWaterAt: 1 @ 1)
]

{ #category : 'tests' }
SkTerrainTest >> testRowsOfDifferentWidthsAreRefused [

	self
		should: [ SkTerrain rows: #( '000' '00' ) ]
		raise: Error
		whoseDescriptionIncludes: 'same width'
		description: 'Rows must have the same width'
]

{ #category : 'tests' }
SkTerrainTest >> testStepClimbsOrDropsOneLevelAtMost [

	| terrain |
	terrain := SkTerrain rows: #( '0120' ).
	self assert: (terrain canStepFrom: 1 @ 1 to: 2 @ 1).
	self assert: (terrain canStepFrom: 2 @ 1 to: 3 @ 1).
	self assert: (terrain canStepFrom: 3 @ 1 to: 2 @ 1).
	self deny: (terrain canStepFrom: 3 @ 1 to: 4 @ 1).
	self deny: (terrain canStepFrom: 4 @ 1 to: 3 @ 1)
]

{ #category : 'tests' }
SkTerrainTest >> testStepGoesToANeighbourThatIsNotWater [

	| terrain |
	terrain := SkTerrain rows: #( '0~' '00' ).
	self deny: (terrain canStepFrom: 1 @ 1 to: 2 @ 1).
	self deny: (terrain canStepFrom: 1 @ 1 to: 2 @ 2).
	self deny: (terrain canStepFrom: 1 @ 1 to: 1 @ 1).
	self assert: (terrain canStepFrom: 1 @ 1 to: 1 @ 2)
]

{ #category : 'tests' }
SkTerrainTest >> testUnknownCellCharacterIsRefused [

	self
		should: [ SkTerrain rows: #( '0x0' ) ]
		raise: Error
		whoseDescriptionIncludes: 'not x'
		description: 'A cell is a digit or ~'
]

{ #category : 'tests' }
SkTerrainTest >> testWalkableCellsAreLandInsideTheMap [

	| terrain |
	terrain := SkTerrain rows: #( '0~' ).
	self assert: (terrain isWalkable: 1 @ 1).
	self deny: (terrain isWalkable: 2 @ 1).
	self deny: (terrain isWalkable: 0 @ 1).
	self deny: (terrain isWalkable: 1 @ 2)
]
