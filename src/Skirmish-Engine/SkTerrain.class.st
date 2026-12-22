"
I am the map of a battle, a TacGrid: its size, the height of each cell, which cells are water, and the ground a map lays on a cell, if any.

Cells are points from 1@1 to width@height; x grows east and y grows south. A fighter can step to one of the 4 neighbouring cells when it is not water, its ground can be walked on, and its height differs by 1 at most: more is a cliff. Distances count cells along the grid.

	SkTerrain rows: #('0012' '0~~1').
	SkTerrain rows: #('0012' '0~~1') grounds: #('b...' '...l').

Each character of a row is a cell: a digit is its height, ~ is water. In the rows of grounds, a dot is no ground, and a letter a ground (SkGround class>>mapLetters).
"
Class {
	#name : 'SkTerrain',
	#superclass : 'TacGrid',
	#instVars : [
		'water',
		'grounds',
		'biome',
		'beacons',
		'sight'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkTerrain class >> rows: aCollectionOfStrings [
	"One string per row, from north to south. Each character is a cell: a digit is its height, ~ is water."

	| terrain |
	terrain := self width: aCollectionOfStrings first size height: aCollectionOfStrings size.
	aCollectionOfStrings withIndexDo: [ :row :y |
			row size = terrain width ifFalse: [ self error: 'Every row must have the same width' ].
			row withIndexDo: [ :character :x | terrain at: x @ y read: character ] ].
	^ terrain
]

{ #category : 'instance creation' }
SkTerrain class >> rows: someRows grounds: someGroundRows [
	"The terrain of someRows, with the grounds of someGroundRows, which have the same size: a dot is no ground, a letter a ground (SkGround class>>mapLetters)."

	| terrain |
	terrain := self rows: someRows.
	someGroundRows size = terrain height ifFalse: [ self error: 'The grounds need a row for each row of the map' ].
	someGroundRows withIndexDo: [ :row :y |
			row size = terrain width ifFalse: [ self error: 'Every row of grounds must be as wide as the map' ].
			row withIndexDo: [ :character :x | terrain at: x @ y readGround: character ] ].
	^ terrain
]

{ #category : 'building' }
SkTerrain >> at: aCell putGround: aGround [

	grounds at: (self indexOf: aCell) put: aGround
]

{ #category : 'private' }
SkTerrain >> at: aCell read: aCharacter [

	aCharacter = $~ ifTrue: [ ^ self beWaterAt: aCell ].
	aCharacter isDigit ifFalse: [ self error: 'A cell is a digit or ~, not ' , aCharacter asString ].
	self at: aCell putHeight: aCharacter digitValue
]

{ #category : 'private' }
SkTerrain >> at: aCell readGround: aCharacter [

	aCharacter = $. ifTrue: [ ^ self ].
	self at: aCell putGround: (SkGround named: (SkGround mapLetters
				  at: aCharacter
				  ifAbsent: [ self error: 'A ground is a dot or one of the letters of SkGround class>>mapLetters, not ' , aCharacter asString ]))
]

{ #category : 'building' }
SkTerrain >> beReadOnly [
	"A battle's terrain never changes."

	super beReadOnly.
	water beReadOnlyObject.
	grounds beReadOnlyObject.
	beacons beReadOnlyObject.
	beacons do: [ :each | each beReadOnlyObject ]
]

{ #category : 'building' }
SkTerrain >> beWaterAt: aCell [

	water at: (self indexOf: aCell) put: true
]

{ #category : 'accessing' }
SkTerrain >> beacons [
	"The cells of my beacons, in the order the map gives them."

	^ beacons
]

{ #category : 'initialization' }
SkTerrain >> beacons: someCells sight: aNumberOrNil [
	"Give me the beacons of a map, and its sight when it has fog. The cells are my own: the map's stay its own."

	beacons := someCells collect: [ :each | each copy ] as: Array.
	sight := aNumberOrNil
]

{ #category : 'accessing' }
SkTerrain >> biome [
	"The name of the map's biome. Only the view reads it, to choose colours."

	^ biome
]

{ #category : 'building' }
SkTerrain >> biome: aSymbol [

	biome := aSymbol
]

{ #category : 'testing' }
SkTerrain >> canStepFrom: aCell to: anotherCell [
	"One step goes to a neighbouring walkable cell, climbing or dropping 1 height level at most."

	^ (self distanceFrom: aCell to: anotherCell) = 1 and: [
		  (self isWalkable: anotherCell) and: [ (self climbFrom: aCell to: anotherCell) abs <= 1 ] ]
]

{ #category : 'sight' }
SkTerrain >> cellsSeenFrom: someCells blockedBy: aBlock [
	"The cells a team standing on someCells sees: all of mine without fog. With fog, those within my sight of one of someCells whose line from it crosses no cell higher than both ends, nor one for which aBlock answers true, such as a ground that blocks sight."

	| all |
	sight ifNil: [
			all := Set new.
			self cellsDo: [ :each | all add: each ].
			^ all ].
	^ self
		  cellsSeenFrom: someCells
		  within: sight
		  unless: [ :crossed :from :to |
		  (self heightAt: crossed) > ((self heightAt: from) max: (self heightAt: to)) or: [ aBlock value: crossed ] ]
]

{ #category : 'accessing' }
SkTerrain >> climbFrom: aCell to: anotherCell [
	"How many height levels anotherCell is above aCell; below 0 when it is lower."

	^ (self heightAt: anotherCell) - (self heightAt: aCell)
]

{ #category : 'accessing' }
SkTerrain >> groundAt: aCell [
	"The ground the map lays on aCell, or nil."

	^ grounds at: (self indexOf: aCell)
]

{ #category : 'testing' }
SkTerrain >> hasFog [

	^ sight isNotNil
]

{ #category : 'testing' }
SkTerrain >> isHarmful: aCell [
	"Whether the ground of aCell harms whoever enters it."

	^ (self groundAt: aCell) ifNil: [ false ] ifNotNil: [ :ground | ground isHarmful ]
]

{ #category : 'testing' }
SkTerrain >> isWalkable: aCell [
	"A fighter can stand on a cell of the map that is not water, unless its ground is a wall."

	^ (self includes: aCell) and: [
		  (self isWaterAt: aCell) not and: [ (self groundAt: aCell) ifNil: [ true ] ifNotNil: [ :ground | ground isWalkable ] ] ]
]

{ #category : 'testing' }
SkTerrain >> isWaterAt: aCell [

	^ water at: (self indexOf: aCell)
]

{ #category : 'initialization' }
SkTerrain >> setWidth: aWidth height: aHeight [

	super setWidth: aWidth height: aHeight.
	water := Array new: aWidth * aHeight withAll: false.
	grounds := Array new: aWidth * aHeight.
	biome := #meadow.
	beacons := #(  )
]

{ #category : 'accessing' }
SkTerrain >> sight [
	"How many cells a fighter sees in my fog, along the grid; nil when I have no fog."

	^ sight
]
