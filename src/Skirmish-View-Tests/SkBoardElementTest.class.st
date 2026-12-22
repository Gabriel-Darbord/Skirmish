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

{ #category : 'helpers' }
SkBoardElementTest >> boardWhereAnnKnows: aSpell [
	"A board where Ann, of 6 AP and 3 MP at 0@0 of the grid, is to play, with aSpell chosen. Bob is at 2@0."

	battle := self duelWithAnnSpells: { aSpell }.
	^ self boardWithAnnChoosing: aSpell name
]

{ #category : 'helpers' }
SkBoardElementTest >> boardWithAnnChoosing: aNameOrNil [

	| board |
	board := self boardReporting: [ :cell |  ].
	board map chooseSpell: aNameOrNil.
	board showSelection: (board map entityNamed: 'Ann').
	^ board
]

{ #category : 'tests' }
SkBoardElementTest >> centreOf: points [

	^ (points inject: 0 @ 0 into: [ :sum :each | sum + each ]) / points size
]

{ #category : 'helpers' }
SkBoardElementTest >> labelsAimedOn: aBoard [
	"What aBoard says of the hovered cell."

	^ aBoard aimMarkers flatCollect: [ :each | self labelsIn: each ] as: Array
]

{ #category : 'tests' }
SkBoardElementTest >> testABadgeCanBeSeenThrough [

	| element badge |
	element := self boardReporting: [ :cell |  ].
	badge := self badgeOf: 'Ann' on: element.
	self assert: badge background paint color alpha < 0.5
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
SkBoardElementTest >> testAWedgeShowsWhereAFighterLooks [
	"Turned, a fighter has its wedge on another side of its cell, and still one."

	| element ann sideOfWedge size |
	element := self boardReporting: [ :cell |  ].
	ann := element map entityNamed: 'Ann'.
	sideOfWedge := [
		               | wedge middle |
		               wedge := element facingWedges at: ann.
		               middle := element boundsOfPiece: wedge.
		               #( #north #east #south #west ) detectMin: [ :each |
				               | side |
				               side := element sideOf: ann position toward: each.
				               side first + side last / 2 distanceTo: middle center ] ].
	self assert: sideOfWedge value equals: #east.
	size := element childrenCount.
	element map face: 'Ann' to: #south.
	element showFacingOf: 'Ann'.
	self assert: sideOfWedge value equals: #south.
	self assert: element childrenCount equals: size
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
SkBoardElementTest >> testFromAboveACellTellsItsHeight [
	"The hill of height 2 at 3@2 is a cliff for its three neighbours on the ground; the fourth is water."

	| element texts |
	SkBoardSettings default toggleViewFromAbove.
	element := self boardReporting: [ :cell |  ].
	texts := element children select: [ :each | each isKindOf: BlTextElement ] thenCollect: [ :each | each text asString ].
	self assert: texts asArray equals: #( '2' ).
	self
		assert:
		(element children count: [ :each | each background paint ifNil: [ false ] ifNotNil: [ :paint | paint color = (Color black alpha: 0.6) ] ])
		equals: 3
]

{ #category : 'tests' }
SkBoardElementTest >> testFromAboveAFigureStaysInItsSquare [

	| element square figure |
	SkBoardSettings default toggleViewFromAbove.
	element := self boardReporting: [ :cell |  ].
	square := element topOfCell: 0 @ 0.
	figure := element spriteBoundsOf: (element map entityNamed: 'Ann').
	self
		assert: ((square first corner: square third) expandBy: 6)
		equals: (((square first corner: square third) expandBy: 6) quickMerge: figure)
]

{ #category : 'tests' }
SkBoardElementTest >> testFromAboveEachCellIsASquareWhereAClickActs [

	| element clicked map |
	SkBoardSettings default toggleViewFromAbove.
	element := self boardReporting: [ :cell | clicked := cell ].
	map := element map.
	map cellsDo: [ :cell |
			| corners |
			corners := element topOfCell: cell.
			self assert: (corners collect: [ :each | each - corners first ]) equals: {
					(0 @ 0).
					(48 @ 0).
					(48 @ 48).
					(0 @ 48) }.
			element clickAt: (self centreOf: corners).
			self assert: clicked equals: (map battleCellOf: cell) ]
]

{ #category : 'tests' }
SkBoardElementTest >> testHoveringAFighterShowsWhereItCouldWalk [
	"Bob has 3 MP on his next turn. With a spell chosen, a fighter is a target: its walks would hide where the spell goes."

	| board bob |
	board := self boardWithAnnChoosing: nil.
	bob := board map entityNamed: 'Bob'.
	board hoverCell: bob position.
	self assert: board aimMarkers size equals: (board map reachOf: bob) size.
	self denyEmpty: board aimMarkers.
	board := self boardWithAnnChoosing: 'Strike'.
	board hoverCell: bob position.
	self assertEmpty: board aimMarkers
]

{ #category : 'tests' }
SkBoardElementTest >> testHoveringAPushShowsWhereItsTargetEnds [
	"An arrow, a ghost of Bob on the cell where he ends, and what he loses above it. They are above the badges, which stay the last children: IsoMapElement counts on it."

	| board bob ghost |
	board := self boardWhereAnnKnows: (self bolt withPush: 1).
	bob := board map entityNamed: 'Bob'.
	board hoverCell: 2 @ 0.
	self assert: board aimMarkers size equals: 3.
	self assert: (self labelsAimedOn: board) equals: #( '-2' ).
	ghost := board aimMarkers second.
	self assert: ghost constraints position equals: (board boundsOf: bob at: 3 @ 0) origin.
	self assert: bob position equals: 2 @ 0.
	self assert: (board children last children first text asString beginsWith: 'Bob').
	board aimMarkers do: [ :each | self assert: each elevation > board children last elevation ]
]

{ #category : 'tests' }
SkBoardElementTest >> testHoveringAWalkShowsItsWayAndItsCost [
	"A mark on each of the three cells Ann would step on, and the MP it takes. Nothing where she cannot go, nor once the pointer left."

	| board |
	board := self boardWithAnnChoosing: nil.
	board hoverCell: 0 @ 2.
	self assert: board aimMarkers size equals: 3.
	self assert: (self labelsAimedOn: board) equals: #( '2 MP' ).
	board hoverCell: 1 @ 1.
	self assertEmpty: board aimMarkers.
	board hoverCell: 0 @ 1.
	self assert: board aimMarkers size equals: 2.
	board hoverCell: nil.
	self assertEmpty: board aimMarkers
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
	badges := (1 to: 5) collect: [ :index | board boundsOfPiece: (self badgeOf: 'Fighter' , index asString on: board) ].
	badges combinations: 2 atATimeDo: [ :pair | self deny: (pair first intersects: pair second) ]
]

{ #category : 'tests' }
SkBoardElementTest >> testTheCellsASpellReachesWhereItMayNotBeCastArePaler [
	"Bolt reaches 3 cells: the hill at 3@2 hides the cell behind it. A walk has no such cells."

	| board |
	board := self boardWithAnnChoosing: nil.
	self assertEmpty: board rangeMarkers.
	board := self boardWithAnnChoosing: 'Bolt'.
	self denyEmpty: board rangeMarkers.
	self assert: board rangeMarkers size + board reachableCells size equals: (board map rangeOf: board selectedEntity) size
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

{ #category : 'tests' }
SkBoardElementTest >> testTheHoveredCellIsToldOnce [

	| board told |
	told := OrderedCollection new.
	board := self boardReporting: [ :cell |  ].
	board whenCellHoveredDo: [ :cellOrNil | told add: cellOrNil ].
	board
		hoverCell: 1 @ 2;
		hoverCell: 1 @ 2;
		hoverCell: nil.
	self assert: told asArray equals: {
			(2 @ 3).
			nil }
]

{ #category : 'tests' }
SkBoardElementTest >> testTheRightButtonIsNoClickOnACell [

	| element clicked other |
	clicked := OrderedCollection new.
	other := OrderedCollection new.
	element := self boardReporting: [ :cell | clicked add: cell ].
	element whenSecondaryClickDo: [ :cellOrNil | other add: cellOrNil ].
	space root addChild: element.
	space settle.
	element eventSimulator
		clickButton: BlMouseButton secondary
		at: (element localPointToGlobal: (self centreOf: (element topOfCell: 1 @ 2))).
	self assertEmpty: clicked.
	self assert: other asArray equals: { (2 @ 3) }
]
