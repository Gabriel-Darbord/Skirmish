"
I am the colours a biome gives the board: the top of low and high cells, water, the two sides of a column, and what lies behind the map. The engine only names a biome; I am how the view draws it.
"
Class {
	#name : 'SkBiomePalette',
	#superclass : 'Object',
	#instVars : [
		'low',
		'high',
		'water',
		'leftSide',
		'rightSide',
		'background'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'private' }
SkBiomePalette class >> low: lowHex high: highHex water: waterHex sides: leftHex and: rightHex background: backgroundHex [

	^ self new
		  setLow: (Color fromHexString: lowHex)
		  high: (Color fromHexString: highHex)
		  water: (Color fromHexString: waterHex)
		  leftSide: (Color fromHexString: leftHex)
		  rightSide: (Color fromHexString: rightHex)
		  background: (Color fromHexString: backgroundHex)
]

{ #category : 'biomes' }
SkBiomePalette class >> marsh [
	"Olive grass, dark teal water, mud sides."

	^ self
		  low: '7d8a4a'
		  high: '8f8f6e'
		  water: '3f6a66'
		  sides: '5a4630'
		  and: '3f3122'
		  background: '1e2320'
]

{ #category : 'biomes' }
SkBiomePalette class >> meadow [
	"Green grass on brown earth, grey stone up high, blue water."

	^ self
		  low: '7fae56'
		  high: 'a8a294'
		  water: '5aa5c4'
		  sides: '8a5a36'
		  and: '643f25'
		  background: '22252e'
]

{ #category : 'instance creation' }
SkBiomePalette class >> of: aBiome [
	"The palette of the biome named aBiome; a meadow's for a biome I do not know."

	^ (self palettes at: aBiome ifAbsent: [ self palettes at: #meadow ]) value
]

{ #category : 'private' }
SkBiomePalette class >> palettes [

	^ Dictionary newFrom: {
			  (#meadow -> [ self meadow ]).
			  (#ruins -> [ self ruins ]).
			  (#volcano -> [ self volcano ]).
			  (#marsh -> [ self marsh ]) }
]

{ #category : 'biomes' }
SkBiomePalette class >> ruins [
	"Sand, pale stone up high, stone sides."

	^ self
		  low: 'd8c79a'
		  high: 'cfc9bb'
		  water: '5aa5c4'
		  sides: 'a8a294'
		  and: '7d776b'
		  background: '2a2622'
]

{ #category : 'biomes' }
SkBiomePalette class >> volcano [
	"Ash and basalt, dark water."

	^ self
		  low: '6a6064'
		  high: '4a4448'
		  water: '3e6f86'
		  sides: '332e31'
		  and: '241f22'
		  background: '1d1416'
]

{ #category : 'accessing' }
SkBiomePalette >> background [

	^ background
]

{ #category : 'accessing' }
SkBiomePalette >> colorOfKind: aKind [
	"The colour of the top of a cell of aKind, as SkBoardMap>>copyCell: names them: #water, #stone up high, any other low."

	aKind = #water ifTrue: [ ^ water ].
	aKind = #stone ifTrue: [ ^ high ].
	^ low
]

{ #category : 'accessing' }
SkBiomePalette >> leftSide [

	^ leftSide
]

{ #category : 'accessing' }
SkBiomePalette >> rightSide [

	^ rightSide
]

{ #category : 'initialization' }
SkBiomePalette >> setLow: lowColor high: highColor water: waterColor leftSide: leftColor rightSide: rightColor background: backgroundColor [

	low := lowColor.
	high := highColor.
	water := waterColor.
	leftSide := leftColor.
	rightSide := rightColor.
	background := backgroundColor
]
