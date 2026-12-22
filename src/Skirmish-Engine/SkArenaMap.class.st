"
I am a map of the arena: a biome, rows of terrain and of grounds (see SkTerrain class>>rows:grounds:), and three start cells for each side, red on the left, blue on the right. A map may have any size, and its sides need not mirror each other: a match between two teams is played on both sides. The biome is only a name, for the view to choose colours. Heights with few ways up make a map worth fighting for: leave no cell where a walker, pushed there, would be shut in. Maps are class-side methods with the pragma <skirmishMap>, which SkArenaMap all finds; a player can add one the same way. A map whose method fails, or that no battle could start on, is still listed, with what is wrong, but nobody can fight on it.
"
Class {
	#name : 'SkArenaMap',
	#superclass : 'Object',
	#instVars : [
		'name',
		'rows',
		'redStarts',
		'blueStarts',
		'failure',
		'biome',
		'grounds',
		'beacons',
		'sight'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'accessing' }
SkArenaMap class >> all [
	"Every map declared by a <skirmishMap> pragma on a unary method of my class side, sorted by name (see fromMethods:)."

	^ self fromMethods: ((Pragma allNamed: #skirmishMap in: self class)
			   select: [ :each | each methodSelector numArgs = 0 ]
			   thenCollect: [ :each | each method ])
]

{ #category : 'accessing' }
SkArenaMap class >> biomes [
	"The biomes a map may have. The view gives each its colours."

	^ #( #meadow #ruins #volcano #marsh )
]

{ #category : 'maps' }
SkArenaMap class >> caldera [
	"A lava pool under the cliffs of a crater. The way along the rim is short, and one push away from the lava; the way around, below, is safe and longer."

	<skirmishMap>
	^ self
		  named: 'Caldera'
		  biome: #volcano
		  rows: #( '000000000' '012222210' '002000200' '001000100' '002000200' '012222210' '000000000' )
		  grounds: #( '....k....' '.........' '...lll...' '...lll...' '...lll...' '.........' '....k....' )
]

{ #category : 'maps' }
SkArenaMap class >> crossroads [
	"An open meadow with three beacons down its middle: hold two of them, or fight for the third. The middle one stands on a ledge, with a way up from the north and one from the south."

	<skirmishMap>
	^ self
		  named: 'Crossroads'
		  biome: #meadow
		  rows: #( '000000000' '000000000' '000010000' '000222000' '000010000' '000000000' '000000000' )
		  grounds: #( '...b.b...' '.........' '.........' '.........' '.........' '.........' '...b.b...' )
		  beacons: {
				  (5 @ 1).
				  (5 @ 4).
				  (5 @ 7) }
		  sight: nil
]

{ #category : 'maps' }
SkArenaMap class >> fen [
	"A marsh: a fighter sees 3 cells in fog, and not through the reeds. One beacon stands on a mound in the middle, steep to the north and the south."

	<skirmishMap>
	^ self
		  named: 'Fen'
		  biome: #marsh
		  rows: #( '000000000' '00~000~00' '000000000' '000121000' '000000000' '00~000~00' '000000000' )
		  grounds: #( '.r.....r.' '...r.r...' '.r.....r.' '...r.r...' '.r.....r.' '...r.r...' '.r.....r.' )
		  beacons: { (5 @ 4) }
		  sight: 3
]

{ #category : 'maps' }
SkArenaMap class >> field [
	"An open field with a flat hill in its middle: cliffs to the east and the west, a way up from the north and one from the south."

	<skirmishMap>
	^ self
		  named: 'Field'
		  rows: #( '000000000' '000010000' '000222000' '000222000' '000222000' '000010000' '000000000' )
		  redStarts: {
				  (1 @ 2).
				  (1 @ 4).
				  (1 @ 6) }
		  blueStarts: {
				  (9 @ 2).
				  (9 @ 4).
				  (9 @ 6) }
]

{ #category : 'maps' }
SkArenaMap class >> ford [
	"A river across the middle, with two fords, and a bluff on each bank that looks down on both."

	<skirmishMap>
	^ self
		  named: 'Ford'
		  rows: #( '0000~0000' '0000~0000' '000000000' '0012~2100' '000000000' '0000~0000' '0000~0000' )
		  redStarts: {
				  (1 @ 2).
				  (1 @ 4).
				  (1 @ 6) }
		  blueStarts: {
				  (9 @ 2).
				  (9 @ 4).
				  (9 @ 6) }
]

{ #category : 'private' }
SkArenaMap class >> fromMethod: aMethod [
	"The map aMethod answers, or one that says why it gives none."

	| map |
	map := TacDeclaration
		       valueOf: aMethod
		       ifFailed: [ :reason | ^ self named: aMethod printString failure: aMethod printString , ' ' , reason ].
	(map isKindOf: self) ifFalse: [ ^ self named: aMethod printString failure: aMethod printString , ' answers no map' ].
	^ map
]

{ #category : 'private' }
SkArenaMap class >> fromMethods: someMethods [
	"The maps someMethods answer, sorted by name. A method that fails, takes too long or answers no map gives a map nobody can fight on, named after the method. Nobody can fight on two maps of the same name either: a name chooses a map."

	| maps |
	maps := someMethods collect: [ :each | self fromMethod: each ] as: Array.
	^ (TacDeclaration
		   withUniqueNames: maps
		   else: [ :each | self named: each name failure: ('Two maps are named {1}' format: { each name }) ]) sort: [ :a :b |
		  a name <= b name ]
]

{ #category : 'maps' }
SkArenaMap class >> glade [
	"A meadow with bushes to hide behind, under an escarpment with a spring: two ways up, and a cliff between them."

	<skirmishMap>
	^ self
		  named: 'Glade'
		  biome: #meadow
		  rows: #( '002333200' '002222200' '000101000' '000000000' '000000000' '000000000' '000000000' )
		  grounds: #( '.........' '....s....' '.b.....b.' '....k....' '.b.....b.' '...k.k...' '..b...b..' )
]

{ #category : 'maps' }
SkArenaMap class >> gorge [
	"A large map: a way along the top of each cliff, and one below, through the water in the middle, past a beacon."

	<skirmishMap>
	^ self
		  named: 'Gorge'
		  biome: #ruins
		  rows:
			  #( '0001233321000' '0001222221000' '0000000000000' '000~~000~~000' '0000000000000' '000~~000~~000' '0000000000000'
			     '0001222221000' '0001233321000' )
		  grounds:
			  #( '.............' '......k......' '.............' '.............' '...b.....b...' '.............' '.............'
			     '......k......' '.............' )
		  redStarts: {
				  (1 @ 3).
				  (1 @ 5).
				  (1 @ 7) }
		  blueStarts: {
				  (13 @ 3).
				  (13 @ 5).
				  (13 @ 7) }
		  beacons: { (7 @ 5) }
		  sight: 5
]

{ #category : 'maps' }
SkArenaMap class >> mire [
	"A marsh: pools of water among the reeds, and a bog across the middle lane."

	<skirmishMap>
	^ self
		  named: 'Mire'
		  biome: #marsh
		  rows: #( '000000000' '0000~0000' '000~~~000' '000000000' '000~~~000' '0000~0000' '000000000' )
		  grounds: #( '..r...r..' '.g.....g.' '..r...r..' '...ggg...' '..r...r..' '.g.....g.' '..r...r..' )
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName biome: aBiome rows: someRows grounds: someGroundRows [
	"A map with the start cells of most maps (see starts), that a battle can start on, or an error that says why not."

	^ self
		  named: aName
		  biome: aBiome
		  rows: someRows
		  grounds: someGroundRows
		  redStarts: self starts first
		  blueStarts: self starts last
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName biome: aBiome rows: someRows grounds: someGroundRows beacons: someCells sight: aNumberOrNil [
	"A map with the start cells of most maps (see starts), beacons, and the sight of its fog, or nil for the usual one (see usualSight), that a battle can start on, or an error that says why not."

	^ self
		  named: aName
		  biome: aBiome
		  rows: someRows
		  grounds: someGroundRows
		  redStarts: self starts first
		  blueStarts: self starts last
		  beacons: someCells
		  sight: aNumberOrNil
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName biome: aBiome rows: someRows grounds: someGroundRows redStarts: redCells blueStarts: blueCells [
	"A map that a battle can start on, or an error that says why not."

	^ self new
		  setName: aName
		  biome: aBiome
		  rows: someRows
		  grounds: someGroundRows
		  redStarts: redCells
		  blueStarts: blueCells;
		  check;
		  yourself
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName biome: aBiome rows: someRows grounds: someGroundRows redStarts: redCells blueStarts: blueCells beacons: someCells sight: aNumberOrNil [
	"As named:biome:rows:grounds:beacons:sight:, for a map of any size or shape, with start cells of its own."

	^ self new
		  setName: aName
		  biome: aBiome
		  rows: someRows
		  grounds: someGroundRows
		  redStarts: redCells
		  blueStarts: blueCells;
		  setBeacons: someCells sight: aNumberOrNil;
		  check;
		  yourself
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName failure: aReason [
	"A map whose method failed: nobody can fight on it, and it says why."

	^ self new setName: aName failure: aReason
]

{ #category : 'instance creation' }
SkArenaMap class >> named: aName rows: someRows redStarts: redCells blueStarts: blueCells [
	"A meadow without grounds that a battle can start on, or an error that says why not."

	^ self
		  named: aName
		  biome: #meadow
		  rows: someRows
		  grounds: (someRows collect: [ :each | String new: each size withAll: $. ])
		  redStarts: redCells
		  blueStarts: blueCells
]

{ #category : 'maps' }
SkArenaMap class >> ridge [
	"A large map: a mountain ridge between the sides. A stair on each side leads to the pass and its beacon; the ways around the ends are long and low. From the pass, one climbs along the ridge, with a deep fall on either side. The rocks beside the stairs are for who can leap."

	<skirmishMap>
	^ self
		  named: 'Ridge'
		  biome: #ruins
		  rows:
		  #( '00000000000' '00000400000' '00000400000' '00200400200' '00012321000' '00200400200' '00000400000' '00000400000'
		     '00000000000' )
		  grounds:
		  #( '...b...b...' '...........' '...........' '...........' '...........' '...........' '...........' '...........'
		     '...b...b...' )
		  redStarts: {
				  (1 @ 3).
				  (1 @ 5).
				  (1 @ 7) }
		  blueStarts: {
				  (11 @ 3).
				  (11 @ 5).
				  (11 @ 7) }
		  beacons: { (6 @ 5) }
		  sight: 5
]

{ #category : 'private' }
SkArenaMap class >> starts [
	"The start cells of every map: three on each side, mirrored."

	^ {
		  {
			  (1 @ 2).
			  (1 @ 4).
			  (1 @ 6) }.
		  {
			  (9 @ 2).
			  (9 @ 4).
			  (9 @ 6) } }
]

{ #category : 'maps' }
SkArenaMap class >> temple [
	"The ruins of a temple on a high base, with a stair on each side: pillars break the lines of sight, and a shrine in the middle gives might."

	<skirmishMap>
	^ self
		  named: 'Temple'
		  biome: #ruins
		  rows: #( '000010000' '002222200' '002222200' '012232210' '002222200' '002222200' '000010000' )
		  grounds: #( '.........' '..p...p..' '.........' '....h....' '.........' '..p...p..' '.........' )
]

{ #category : 'maps' }
SkArenaMap class >> terrace [
	"An uneven map: blue starts on the height, behind its parapet; red starts below, nearer to the beacon."

	<skirmishMap>
	^ self
		  named: 'Terrace'
		  biome: #meadow
		  rows:
		  #( '00000001111' '00000012222' '00000002222' '00000002222' '00000012222' '00000002222' '00000002222' '00000012222'
		     '00000001111' )
		  grounds:
		  #( '...b.......' '...........' '.......p...' '...k.......' '...........' '...k.......' '.......p...' '...........'
		     '...b.......' )
		  redStarts: {
				  (1 @ 3).
				  (1 @ 5).
				  (1 @ 7) }
		  blueStarts: {
				  (11 @ 3).
				  (11 @ 5).
				  (11 @ 7) }
		  beacons: { (5 @ 5) }
		  sight: 5
]

{ #category : 'accessing' }
SkArenaMap class >> usualSight [
	"How far a fighter sees in fog, on a map that does not say."

	^ 4
]

{ #category : 'accessing' }
SkArenaMap >> beacons [
	"The cells of my beacons."

	^ beacons
]

{ #category : 'accessing' }
SkArenaMap >> biome [
	"#meadow, #ruins, #volcano or #marsh: only the view reads it."

	^ biome
]

{ #category : 'checking' }
SkArenaMap >> canBeFoughtOn [

	^ failure isEmpty
]

{ #category : 'checking' }
SkArenaMap >> check [
	"Fail unless a battle can start on me: a name, a biome, rows that make a terrain with its grounds, and for each side a start cell for each character of a team, on cells where one can stand unharmed, all different. My beacons too are on such cells, but not on start cells, and my sight, if I have one, is a number of cells."

	| terrain starts |
	(name isString and: [ name isNotEmpty ]) ifFalse: [ ^ self error: 'A map''s name is a string that is not empty' ].
	(self class biomes includes: biome) ifFalse: [
			^ self error: ('{1} has no biome of the arena: {2}' format: {
						   name.
						   biome printString }) ].
	terrain := self terrain.
	#( #red #blue ) do: [ :side |
			(self startsOf: side) size = SkTeam fightersPerTeam ifFalse: [
					^ self error: ('{1} has {2} start cells for {3}, not {4}' format: {
								   name.
								   (self startsOf: side) size.
								   side.
								   SkTeam fightersPerTeam }) ] ].
	starts := redStarts , blueStarts.
	self check: starts on: terrain as: 'a start cell'.
	self check: beacons on: terrain as: 'a beacon'.
	(starts , beacons) asSet size = (starts size + beacons size) ifFalse: [
		^ self error: ('{1} has two start cells or beacons on the same cell' format: { name }) ].
	(sight isNil or: [ sight isInteger and: [ sight > 0 ] ]) ifFalse: [
		^ self error: ('{1} has a sight that is not a number of cells' format: { name }) ]
]

{ #category : 'checking' }
SkArenaMap >> check: someCells on: aTerrain as: aString [
	"Fail unless one can stand unharmed on each of someCells, my start cells or my beacons, which aString names."

	someCells do: [ :each |
			((aTerrain includes: each) and: [ aTerrain isWalkable: each ]) ifFalse: [
					^ self error: ('{1} has {2} where nobody can stand: {3}' format: {
								   name.
								   aString.
								   each printString }) ].
			(aTerrain isHarmful: each) ifTrue: [
					^ self error: ('{1} has {2} on a harmful ground: {3}' format: {
								   name.
								   aString.
								   each printString }) ] ]
]

{ #category : 'accessing' }
SkArenaMap >> name [

	^ name
]

{ #category : 'printing' }
SkArenaMap >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'checking' }
SkArenaMap >> problems [
	"What keeps anyone from fighting on me, for a person to read. Empty when nothing does."

	failure ifEmpty: [ ^ #(  ) ].
	^ { failure }
]

{ #category : 'initialization' }
SkArenaMap >> setBeacons: someCells sight: aNumberOrNil [

	beacons := someCells asArray.
	sight := aNumberOrNil
]

{ #category : 'initialization' }
SkArenaMap >> setName: aName biome: aBiome rows: someRows grounds: someGroundRows redStarts: redCells blueStarts: blueCells [

	name := aName.
	biome := aBiome.
	rows := someRows asArray.
	grounds := someGroundRows asArray.
	redStarts := redCells asArray.
	blueStarts := blueCells asArray.
	beacons := #(  ).
	failure := ''
]

{ #category : 'initialization' }
SkArenaMap >> setName: aName failure: aReason [

	name := aName.
	biome := #meadow.
	rows := #(  ).
	grounds := #(  ).
	redStarts := #(  ).
	blueStarts := #(  ).
	beacons := #(  ).
	failure := aReason
]

{ #category : 'initialization' }
SkArenaMap >> setName: aName rows: someRows redStarts: redCells blueStarts: blueCells [

	name := aName.
	rows := someRows asArray.
	redStarts := redCells asArray.
	blueStarts := blueCells asArray.
	failure := ''
]

{ #category : 'accessing' }
SkArenaMap >> sight [
	"How far a fighter sees on me when a match has fog: mine, or the usual sight."

	^ sight ifNil: [ self class usualSight ]
]

{ #category : 'accessing' }
SkArenaMap >> startsOf: aSide [
	"The start cells of #red or #blue."

	aSide = #red ifTrue: [ ^ redStarts ].
	aSide = #blue ifTrue: [ ^ blueStarts ].
	^ self error: 'A side is #red or #blue'
]

{ #category : 'accessing' }
SkArenaMap >> summary [
	"My size, my biome and my beacons, in short: '9 by 7 cells, marsh, 1 beacon'. Only for a map that can be fought on."

	^ '{1} by {2} cells, {3}{4}' format: {
			  rows first size.
			  rows size.
			  biome.
			  (beacons isEmpty
				   ifTrue: [ '' ]
				   ifFalse: [
						   ', ' , beacons size printString , (beacons size = 1
							    ifTrue: [ ' beacon' ]
							    ifFalse: [ ' beacons' ]) ]) }
]

{ #category : 'accessing' }
SkArenaMap >> terrain [
	"A new terrain each time, without fog: a battle makes its own read-only."

	^ self terrainWithFog: false
]

{ #category : 'accessing' }
SkArenaMap >> terrainWithFog: aBoolean [
	"A new terrain each time: a battle makes its own read-only. With fog, a fighter sees as far as my sight."

	^ (SkTerrain rows: rows grounds: grounds)
		  biome: biome;
		  beacons: beacons sight: (aBoolean ifTrue: [ self sight ]);
		  yourself
]

{ #category : 'accessing' }
SkArenaMap >> zoneOf: aSide [
	"The cells where the fighters of aSide may start, in reading order: its start cells, and the cells next to them where a fighter can stand unharmed. A beacon, and a cell that is as near to a start cell of the other side, are left out."

	| terrain starts others cells isNextTo |
	terrain := self terrain.
	starts := self startsOf: aSide.
	others := self startsOf: (SkMatch sideAgainst: aSide).
	isNextTo := [ :cell :someStarts | someStarts anySatisfy: [ :each | (terrain distanceFrom: each to: cell) <= 1 ] ].
	cells := OrderedCollection new.
	terrain cellsDo: [ :cell |
			((starts includes: cell) or: [
					 (isNextTo value: cell value: starts) and: [
							 (isNextTo value: cell value: others) not and: [
								 (terrain isWalkable: cell) and: [ (terrain isHarmful: cell) not and: [ (beacons includes: cell) not ] ] ] ] ]) ifTrue: [
				cells add: cell ] ].
	^ cells asArray
]
