"
My team wins when its fighter named fighterName, or any of its fighters when that is nil, stands on one of my cells, however it got there. place is what a person calls them, such as 'the gate'.
"
Class {
	#name : 'SkReachAim',
	#superclass : 'SkAim',
	#instVars : [
		'fighterName',
		'cells',
		'place'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkReachAim class >> team: aTeam fighter: aNameOrNil cells: someCells place: aString [
	"aTeam wins when its fighter named aNameOrNil, or any of its fighters when it is nil, stands on one of someCells, which aString names, as 'the gate'."

	^ self new
		  setTeam: aTeam;
		  setFighterName: aNameOrNil cells: someCells place: aString;
		  yourself
]

{ #category : 'testing' }
SkReachAim >> asks: aFighter [

	^ aFighter team = team and: [ fighterName isNil or: [ aFighter name = fighterName ] ]
]

{ #category : 'accessing' }
SkReachAim >> cells [

	^ cells
]

{ #category : 'checking' }
SkReachAim >> checkIn: aBattle [

	super checkIn: aBattle.
	self check: (aBattle fighters anySatisfy: [ :each | self asks: each ]) else: 'no fighter of the team has that name'.
	self check: cells isNotEmpty else: 'it has no cell to reach'.
	self check: (cells allSatisfy: [ :each | aBattle terrain isWalkable: each ]) else: 'nobody can stand on one of its cells'
]

{ #category : 'testing' }
SkReachAim >> isAbout: aFighter [

	^ aFighter name = fighterName
]

{ #category : 'testing' }
SkReachAim >> isMetIn: aBattle [

	^ aBattle fighters anySatisfy: [ :each | each isAlive and: [ (self asks: each) and: [ cells includes: each position ] ] ]
]

{ #category : 'printing' }
SkReachAim >> orderForMyTeam [

	^ 'bring {1} to {2}' format: {
			  (fighterName ifNil: [ 'a fighter' ]).
			  place }
]

{ #category : 'printing' }
SkReachAim >> orderForOthers [

	^ 'keep {1} away from {2}' format: {
			  (fighterName ifNil: [ 'every enemy' ]).
			  place }
]

{ #category : 'printing' }
SkReachAim >> outcome [

	^ '{1} reached {2}' format: {
			  (fighterName ifNil: [ 'a fighter' ]).
			  place }
]

{ #category : 'reading' }
SkReachAim >> progressIn: aBattle [
	"How near the nearest of the fighters I ask is to the nearest of my cells, along the grid, against the size of the map."

	| terrain span nearest |
	terrain := aBattle terrain.
	span := terrain width + terrain height.
	nearest := span.
	aBattle livingFighters do: [ :each |
		(self asks: each) ifTrue: [ cells do: [ :cell | nearest := nearest min: (terrain distanceFrom: each position to: cell) ] ] ].
	^ 1 - (nearest / span)
]

{ #category : 'initialization' }
SkReachAim >> setFighterName: aNameOrNil cells: someCells place: aString [

	fighterName := aNameOrNil.
	cells := someCells collect: [ :each | each copy ] as: Array.
	cells do: [ :each | each beReadOnlyObject ].
	cells beReadOnlyObject.
	place := aString
]
