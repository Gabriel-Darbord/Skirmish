Class {
	#name : 'SkBoardElementTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'tests' }
SkBoardElementTest >> boardReporting: aBlock [

	^ SkBoardElement new
		  map: (SkBoardMap battle: battle);
		  whenCellClickedDo: aBlock;
		  yourself
]

{ #category : 'tests' }
SkBoardElementTest >> centreOf: points [

	^ (points inject: 0 @ 0 into: [ :sum :each | sum + each ]) / points size
]

{ #category : 'tests' }
SkBoardElementTest >> testABeaconIsARingInTheColourOfItsHolder [

	| map board |
	map := SkBoardMap battle: self duelInFog.
	board := SkBoardElement new
		         map: map;
		         yourself.
	self assert: (self ringsOn: board) equals: { SkBoardElement freeBeaconColor }.
	map hold: 3 @ 1 by: #blue.
	board redrawKeepingSelection.
	self assert: (self ringsOn: board) equals: { (map colorOfTeam: #blue) }
]

{ #category : 'tests' }
SkBoardElementTest >> testAFigureStandsOnTheMiddleOfItsCell [
	"The foot of a figure's picture (SkArt class>>figureFoot) is drawn on the middle of the top face of its cell, not the bottom of the picture."

	| board entity bounds foot |
	board := self boardReporting: [ :cell |  ].
	entity := board map entityNamed: 'Ann'.
	bounds := board spriteBoundsOf: entity.
	foot := bounds origin + (SkArt figureFoot * (entity height / entity sprite height)).
	self assert: (foot distanceTo: (self centreOf: (board topOfCell: entity position))) < 1
]

{ #category : 'tests' }
SkBoardElementTest >> testAimingAtAUnitsBodyAimsAtItsCell [
	"Right below the top of Bob's body, IsoMapElement finds no cell drawn: the hover would show nothing while a click there acts on Bob."

	| element bob top |
	element := self boardReporting: [ :cell |  ].
	bob := element map entityNamed: 'Bob'.
	top := (element silhouetteOfEntity: bob) detectMin: [ :each | each y ].
	self assert: (element cellAt: top + (0 @ 3)) equals: bob position.
	self assert: (element cellAt: (self centreOf: (element topOfCell: 1 @ 2))) equals: 1 @ 2
]

{ #category : 'tests' }
SkBoardElementTest >> testClickNeverSelectsNorWalks [
	"IsoMapElement would select Ann, then walk her to the cell clicked. Only the battle may move her."

	| element ann |
	element := self boardReporting: [ :cell |  ].
	ann := element map entityNamed: 'Ann'.
	element clickAt: (self centreOf: (element silhouetteOfEntity: ann)).
	element clickAt: (self centreOf: (element topOfCell: 0 @ 1)).
	self assert: element selectedEntity isNil.
	self assert: ann position equals: 0 @ 0
]

{ #category : 'tests' }
SkBoardElementTest >> testClickOnACellReportsItsBattleCell [

	| element clicked |
	clicked := #none.
	element := self boardReporting: [ :cell | clicked := cell ].
	element clickAt: (self centreOf: (element topOfCell: 1 @ 2)).
	self assert: clicked equals: 2 @ 3
]

{ #category : 'tests' }
SkBoardElementTest >> testClickOnAUnitReportsItsCell [

	| element clicked ann |
	clicked := #none.
	element := self boardReporting: [ :cell | clicked := cell ].
	ann := element map entityNamed: 'Ann'.
	element clickAt: (self centreOf: (element silhouetteOfEntity: ann)).
	self assert: clicked equals: 1 @ 1
]

{ #category : 'tests' }
SkBoardElementTest >> testClickOutsideTheBoardReportsNothing [

	| element clicked |
	clicked := #none.
	element := self boardReporting: [ :cell | clicked := cell ].
	element clickAt: -100 @ -100.
	self assert: clicked equals: #none
]

{ #category : 'tests' }
SkBoardElementTest >> testEachGroundIsDrawnAndTheTintsLieAboveAFlatOne [
	"A map with a bush and a lava pool draws two pieces more than the same map without. The hover tint of the lava's cell lies right above the picture of the lava, not under it."

	| fighters bare grounded below |
	fighters := [
		            {
			            ((SkFighter named: 'Ann' team: #red)
				             position: 2 @ 1;
				             yourself).
			            ((SkFighter named: 'Bob' team: #blue)
				             position: 1 @ 2;
				             yourself) } ].
	bare := SkBoardElement new.
	bare map: (SkBoardMap battle: (SkBattle terrain: (SkTerrain rows: #( '000' '000' )) fighters: fighters value)).
	grounded := SkBoardElement new.
	grounded map:
		(SkBoardMap battle: (SkBattle terrain: (SkTerrain rows: #( '000' '000' ) grounds: #( 'b..' '..l' )) fighters: fighters value)).
	self assert: grounded childrenCount equals: bare childrenCount + 2.
	grounded hoverCell: 2 @ 1.
	below := grounded children at: (grounded children indexOf: grounded hoverMarker) - 1.
	self assert: below children first children size equals: (SkArt art: #mark named: 'lava' ifNone: [ self fail ]) shapes size
]

{ #category : 'tests' }
SkBoardElementTest >> testFogVeilsTheCellsTheViewerDoesNotSee [
	"Red sees 5 of the 14 cells: the 9 others are veiled, and Bob on one of them is not drawn. Without a viewer, nothing is veiled."

	| map board |
	map := SkBoardMap battle: self duelInFog.
	board := SkBoardElement new
		         map: map;
		         yourself.
	self assert: (self veilsOn: board) equals: 0.
	map viewer: #red.
	board redrawKeepingSelection.
	self assert: (self veilsOn: board) equals: 9.
	self assert: (self badgesDrawnOn: board) equals: { (map entityNamed: 'Ann') badgeText }
]

{ #category : 'tests' }
SkBoardElementTest >> testQuickClicksOnTheBoardAllCount [
	"A person who places fighters clicks one, then its cell, faster than two clicks apart."

	| element clicked |
	clicked := OrderedCollection new.
	element := self boardReporting: [ :cell | clicked add: cell ].
	space root addChild: element.
	space settle.
	{
		(0 @ 1).
		(1 @ 2) } do: [ :each |
		element eventSimulator clickAt: (element localPointToGlobal: (self centreOf: (element topOfCell: each))) ].
	self assert: clicked asArray equals: {
			(1 @ 2).
			(2 @ 3) }
]

{ #category : 'tests' }
SkBoardElementTest >> testSelectionTintsTheLegalMoves [

	| element ann |
	element := self boardReporting: [ :cell |  ].
	ann := element map entityNamed: 'Ann'.
	element showSelection: ann.
	self assert: element reachableCells asSet equals: ((element map pathsFor: ann) keys asSet copyWithout: ann position)
]

{ #category : 'tests' }
SkBoardElementTest >> testTheBadgesOfFightersSideBySideDoNotCover [

	| fighters board badges |
	fighters := {
		            (1 @ 1).
		            (2 @ 1).
		            (1 @ 2).
		            (2 @ 2).
		            (3 @ 1) } withIndexCollect: [ :cell :index |
			            (SkFighter named: 'Fighter' , index asString team: (index = 5
						              ifTrue: [ #blue ]
						              ifFalse: [ #red ]))
				            position: cell;
				            addSpell: self strike;
				            yourself ].
	board := SkBoardElement new
		         map: (SkBoardMap battle: (SkBattle terrain: (SkTerrain rows: #( '0000' '0000' '0000' )) fighters: fighters));
		         yourself.
	badges := (1 to: 5) collect: [ :index | board boundsOfBadge: (self badgeOf: 'Fighter' , index asString on: board) ].
	badges combinations: 2 atATimeDo: [ :pair | self deny: (pair first intersects: pair second) ]
]

{ #category : 'tests' }
SkBoardElementTest >> testTheCellsToReachAreDiamondsInTheColourOfTheirTeam [

	| fight board goals |
	fight := SkBattle
		         terrain: (SkTerrain rows: #( '0000' '0000' ))
		         fighters: {
				         ((SkFighter named: 'Ann' team: #red)
					          position: 1 @ 1;
					          yourself).
				         ((SkFighter named: 'Bob' team: #blue)
					          position: 1 @ 2;
					          yourself) }
		         aims: { (SkReachAim
				          team: #red
				          fighter: 'Ann'
				          cells: {
						          (4 @ 1).
						          (4 @ 2) }
				          place: 'the gate') }.
	board := SkBoardElement new
		         map: (SkBoardMap battle: fight);
		         yourself.
	goals := board children select: [ :each | each border width = 3 and: [ each border paint color = (board map colorOfTeam: #red) ] ].
	self assert: goals size equals: 2
]
