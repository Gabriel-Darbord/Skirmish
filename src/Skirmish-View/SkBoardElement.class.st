"
I draw a SkBoardMap. A click does not select or walk a unit, as it does in IsoMapElement: I tell my cell action which battle cell was clicked, the cell of the unit when a unit was, and the battle decides what the click does. A right click goes to my secondary action, and each change of the cell under the pointer to my hover action.

SkBattleView outlines a fighter with `showSelection:`, which also tints the cells where its map says the battle accepts the chosen action: white for a move, blue for a spell, and pale blue where the spell reaches but cannot be cast. Unlike IsoMapElement, I tint the fighter's own cell when a spell may be cast there. SkBattleView moves a fighter with `slide:to:then:`.

Over a tinted cell, I show what a click there would do (`showAim`), as my map foresees it: the cells a walk goes through, the blast of a spell in orange, a ghost where each fighter moved would land, with an arrow, and over each fighter touched, the HP it loses or gains and what else happens to it. Over any other fighter, while no spell is chosen, I tint the cells it could walk to, in its team's colour. `aimMarkers` holds all this but the blast, which is in `blastMarkers`.

A cliff hides what is behind it: `rotateBy:` turns the board, `toggleViewFromAbove` shows it from above, on square cells, and a line on the sides of a column marks each level. What stays from one fight to the next is in my `settings`.

A wedge at the feet of each fighter shows where it looks. A cell where a fighter arrives holds a frame in its team's colour, with the round.

Cells that a team must reach hold a diamond in its colour. Badges that would cover each other are lifted (`spreadBadges`).

What an AI noted on a cell I outline in amber on the cell, and show in an amber tag hanging from its front corner, above the fighters and below the badges. `noteTags` holds the tags.
"
Class {
	#name : 'SkBoardElement',
	#superclass : 'IsoMapElement',
	#instVars : [
		'cellAction',
		'blastMarkers',
		'noteTags',
		'glowMarkers',
		'rangeMarkers',
		'aimMarkers',
		'secondaryAction',
		'hoverAction',
		'rotation',
		'settings',
		'facingWedges'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'colors' }
SkBoardElement class >> blastColor [
	"The tint of the cells a blast would hit."

	^ Color r: 1.0 g: 0.55 b: 0.15
]

{ #category : 'colors' }
SkBoardElement class >> castColor [
	"The cells where the chosen spell may be cast, and, paler, those it reaches where it may not."

	^ Color r: 0.3 g: 0.6 b: 1.0
]

{ #category : 'colors' }
SkBoardElement class >> colorOfSpell: aSpell [
	"The colour of what aSpell does: damage first, then healing, then the rest."

	aSpell damage > 0 ifTrue: [ ^ self damageColor ].
	aSpell heal > 0 ifTrue: [ ^ self healColor ].
	^ self effectColor
]

{ #category : 'colors' }
SkBoardElement class >> damageColor [
	"The glow of a spell that deals damage, and the numbers of the HP lost."

	^ Color r: 1.0 g: 0.42 b: 0.25
]

{ #category : 'colors' }
SkBoardElement class >> effectColor [
	"The glow of a spell that neither deals damage nor heals, and the names of the statuses given."

	^ Color r: 0.72 g: 0.5 b: 1.0
]

{ #category : 'accessing' }
SkBoardElement class >> figureHeight [
	"How high a figure or an upright decoration stands, in pixels: SkBoardMap gives its entities this height."

	^ 44
]

{ #category : 'colors' }
SkBoardElement class >> fogColor [
	"The veil over the cells the viewer does not see."

	^ Color black alpha: 0.45
]

{ #category : 'colors' }
SkBoardElement class >> freeBeaconColor [
	"The ring of a beacon nobody holds."

	^ Color r: 0.82 g: 0.82 b: 0.78
]

{ #category : 'colors' }
SkBoardElement class >> healColor [
	"The glow of a spell that heals, and the numbers of the HP given back."

	^ Color r: 0.35 g: 0.9 b: 0.45
]

{ #category : 'colors' }
SkBoardElement class >> noteColor [
	"The colour of what an AI notes on the board: no tint of the game's own uses it."

	^ Color r: 1.0 g: 0.8 b: 0.25
]

{ #category : 'colors' }
SkBoardElement class >> walkColor [
	"The cells a walk would go through."

	^ Color r: 0.3 g: 1.0 b: 0.6
]

{ #category : 'aiming' }
SkBoardElement >> addAim: anElement at: anIndex [
	"Add a marker of the hovered cell, which lets the pointer through to me."

	anElement preventMeAndChildrenMouseEvents.
	aimMarkers add: anElement.
	self addChild: anElement at: anIndex
]

{ #category : 'building' }
SkBoardElement >> addBadgeFor: anEntity [
	"A small box one can see through, over its head, or at its feet from above: its name and its HP, or its HP alone, then an icon for each of its statuses. It is outlined in its badge colour."

	| badge text kinds width size icon middle |
	text := settings showsNames
		        ifTrue: [ anEntity badgeText ]
		        ifFalse: [ (map hpOf: anEntity name) printString ].
	kinds := map statusesOf: anEntity name.
	icon := 14.
	width := text size * 6 + 10.
	size := width + (kinds size * (icon + 2)) @ 17.
	badge := BlElement new
		         layout: BlFrameLayout new;
		         geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		         background: (Color black alpha: 0.4);
		         border: (BlBorder paint: anEntity badgeColor width: 1);
		         extent: size;
		         yourself.
	badge addChild: ((BlTextElement new text: (text asRopedText
					   foreground: Color white;
					   fontSize: 11;
					   yourself))
			 constraintsDo: [ :c |
					 c frame horizontal alignCenter.
					 c frame vertical alignCenter.
					 c margin: (BlInsets right: size x - width) ];
			 yourself).
	kinds withIndexDo: [ :kind :index |
			badge addChild: (((SkArt iconOf: kind) asElementOfHeight: icon)
					 constraintsDo: [ :c |
							 c frame horizontal alignLeft.
							 c frame vertical alignCenter.
							 c margin: (BlInsets left: width - 4 + (index - 1 * (icon + 2))) ];
					 yourself) ].
	middle := self isFromAbove
		          ifTrue: [ (self footOf: anEntity position) + (0 @ 2) ]
		          ifFalse: [ (self middleOf: anEntity position) - (0 @ (anEntity height + 14)) ].
	badge position: middle - (size x / 2 @ 0).
	entityBadges at: anEntity put: (self addPiece: badge)
]

{ #category : 'building' }
SkBoardElement >> addCliffFrom: aCell to: aDirection [
	"The shadow of the cliff between aCell and its neighbour to the north or to the west, both drawn already, along the foot of the cliff."

	| other steps |
	other := aCell - (aDirection = #north
		          ifTrue: [ 0 @ 1 ]
		          ifFalse: [ 1 @ 0 ]).
	(map includesCell: other) ifFalse: [ ^ self ].
	((map at: aCell) = #water or: [ (map at: other) = #water ]) ifTrue: [ ^ self ].
	steps := (map heightAt: aCell) - (map heightAt: other).
	steps abs < 2 ifTrue: [ ^ self ].
	self addPiece: (steps < 0
			 ifTrue: [ self newShadowOf: aCell along: aDirection ]
			 ifFalse: [
					 self newShadowOf: other along: (aDirection = #north
							  ifTrue: [ #south ]
							  ifFalse: [ #east ]) ])
]

{ #category : 'building' }
SkBoardElement >> addColumn: aCell [
	"As IsoMapElement>>addColumn:, with the sides in the colours of my map's biome and a seam at each level; then the ground of the cell, if it has one (see addGroundOf:)."

	| corners up palette |
	self isFromAbove ifTrue: [ ^ self addSquare: aCell ].
	palette := self palette.
	corners := projection cornersOfCell: aCell.
	up := self lift: (map heightAt: aCell).
	cellSequence add: aCell.
	firstPieces at: aCell put: (self
			 addPolygon: {
					 ((corners at: 4) + up).
					 ((corners at: 3) + up).
					 (corners at: 3).
					 (corners at: 4) }
			 color: palette leftSide).
	self
		addPolygon: {
				((corners at: 3) + up).
				((corners at: 2) + up).
				(corners at: 2).
				(corners at: 3) }
		color: palette rightSide.
	self addSeamsOf: aCell.
	topFaces at: aCell put: (self addPolygon: (self topOfCell: aCell) color: (self colorOfTerrain: (map at: aCell) at: aCell)).
	self addGroundOf: aCell
]

{ #category : 'building' }
SkBoardElement >> addEntity: anEntity [
	"Also a wedge on the ground, which slides with it. From above, the wedge lies over the figure, which would hide it."

	| wedge |
	wedge := self newFacingOf: anEntity.
	self isFromAbove ifFalse: [ self addPiece: wedge ].
	super addEntity: anEntity.
	self isFromAbove ifTrue: [ self addPiece: wedge ].
	entityPieces at: anEntity put: (self isFromAbove
			 ifTrue: [ (entityPieces at: anEntity) , { wedge } ]
			 ifFalse: [ { wedge } , (entityPieces at: anEntity) ]).
	facingWedges at: anEntity put: wedge
]

{ #category : 'building' }
SkBoardElement >> addGroundOf: aCell [
	"Draw the ground of aCell, the fog on it, its beacon, whose goal it is, who arrives there, and the outline of the notes on it. A flat ground lies on the top face and takes its place under the tints of the cell. The fog darkens the column of a cell the viewer of my map does not see; the tints lie above it, so a person sees where to go. The beacon ring, the goal and the outline lie on what lies there. An upright ground stands on the middle of the cell, above them, under whoever stands there."

	| standing |
	standing := OrderedCollection new.
	map
		groundAt: aCell
		ifFound: [ :ground |
				SkArt
					groundOf: ground name
					ifUpright: [ :art | standing add: (self uprightPieceOf: art at: aCell) ]
					ifFlat: [ :art | topFaces at: aCell put: (self addPiece: (self flatPieceOf: art at: aCell)) ] ]
		ifNone: [ ].
	(map showsCell: (map battleCellOf: aCell)) ifFalse: [ topFaces at: aCell put: (self addPiece: (self newFogOf: aCell)) ].
	map beaconAt: aCell ifFound: [ :team | self addPiece: (self newBeaconOf: aCell heldBy: team) ] ifNone: [ ].
	map goalAt: aCell ifFound: [ :team | self addPiece: (self newGoalOf: aCell for: team) ] ifNone: [ ].
	map arrivalAt: aCell ifFound: [ :arrival | (self newArrivalOf: arrival at: aCell) do: [ :each | self addPiece: each ] ] ifNone: [ ].
	(map notesAt: aCell) ifNotEmpty: [ self addPiece: (self newNoteOutlineOf: aCell) ].
	standing do: [ :each | self addPiece: each ]
]

{ #category : 'building' }
SkBoardElement >> addSeamsOf: aCell [
	"A thin line around the sides of the column of aCell at each level, so that a person counts how high a cliff is."

	| corners |
	corners := projection cornersOfCell: aCell.
	1 to: (map heightAt: aCell) - 1 do: [ :level |
			| line |
			line := { 4. 3. 2 } collect: [ :each | (corners at: each) + (self lift: level) ].
			self addPolygon: line , (line reversed collect: [ :each | each + (0 @ 1) ]) color: (Color black alpha: 0.3) ]
]

{ #category : 'building' }
SkBoardElement >> addSquare: aCell [
	"aCell seen from above: the higher, the lighter, with its height in a corner and the shadows of the cliffs beside it."

	| level color face |
	level := (map heightAt: aCell) - 1 max: 0.
	color := self colorOfTerrain: (map at: aCell) at: aCell.
	face := self addPolygon: (self topOfCell: aCell) color: (color adjustBrightness: level * 0.05).
	cellSequence add: aCell.
	firstPieces at: aCell put: face.
	topFaces at: aCell put: face.
	self addGroundOf: aCell.
	self addCliffFrom: aCell to: #north.
	self addCliffFrom: aCell to: #west.
	level > 0 ifTrue: [ self addPiece: (self newHeight: level of: aCell) ]
]

{ #category : 'accessing' }
SkBoardElement >> aimMarkers [
	"What I draw about the hovered cell, but for the blast: a walk's cells, arrows, ghosts, labels, or the cells a fighter could walk to."

	^ aimMarkers
]

{ #category : 'aiming' }
SkBoardElement >> anchorOf: anEntity after: aChange [
	"The point over which to tell what happens to anEntity: at its feet where it stands, since the badges of others are often above its head; above the cell where it walks; or above the head of its ghost."

	aChange trail ifEmpty: [ ^ (self middleOf: anEntity position) + (0 @ 14) ].
	aChange isWalk ifTrue: [ ^ (self middleOf: (map boardCellOf: aChange trail last)) - (0 @ 10) ].
	^ (self boundsOf: anEntity at: (map boardCellOf: aChange trail last)) topCenter
]

{ #category : 'effects' }
SkBoardElement >> animate: aBlock over: someSteps then: finishBlock [
	"Evaluate aBlock with the time, from 0 to 1, over someSteps of my step, then finishBlock."

	self addAnimation: (BlNumberTransition new
			 from: 0;
			 to: 1;
			 duration: stepDuration * someSteps;
			 onStepDo: [ :t :element | aBlock value: t ];
			 onFinishedDo: finishBlock;
			 yourself)
]

{ #category : 'accessing' }
SkBoardElement >> blastMarkers [

	^ blastMarkers
]

{ #category : 'aiming' }
SkBoardElement >> boundsOf: anEntity at: aCell [
	"Where the figure of anEntity would be drawn on aCell."

	^ self spriteBoundsOf: (anEntity copy
			   position: aCell;
			   yourself)
]

{ #category : 'building' }
SkBoardElement >> boundsOfPiece: aPiece [
	"Where aPiece, a badge or a wedge, is in my coordinates. A piece just added is not laid out yet: its constraints tell."

	^ aPiece constraints position extent: aPiece constraints horizontal resizer size @ aPiece constraints vertical resizer size
]

{ #category : 'picking' }
SkBoardElement >> cellAt: aPoint [
	"The cell a person aims at with aPoint: the cell of the fighter drawn there, else the cell drawn there, as IsoMapElement answers it. IsoMapElement hovers what I answer, and I click it, so the hover and the blast it shows are where a click acts."

	^ (self entityAt: aPoint) ifNil: [ super cellAt: aPoint ] ifNotNil: [ :entity | entity position ]
]

{ #category : 'aiming' }
SkBoardElement >> clearAim [

	self clearBlast.
	aimMarkers do: [ :each | each removeFromParent ].
	aimMarkers := OrderedCollection new
]

{ #category : 'private' }
SkBoardElement >> clearBlast [

	blastMarkers do: [ :each | each removeFromParent ].
	blastMarkers := OrderedCollection new
]

{ #category : 'effects' }
SkBoardElement >> clearGlow [

	glowMarkers do: [ :each | each removeFromParent ].
	glowMarkers := OrderedCollection new
]

{ #category : 'movement' }
SkBoardElement >> clearReach [

	super clearReach.
	rangeMarkers do: [ :each | each removeFromParent ].
	rangeMarkers := OrderedCollection new.
	self clearAim
]

{ #category : 'event handling' }
SkBoardElement >> clickAt: aPoint [
	"Tell my cell action which battle cell is aimed at with aPoint (see cellAt:). Clicking outside the board does nothing."

	(self cellAt: aPoint) ifNotNil: [ :cell | cellAction value: (map battleCellOf: cell) ]
]

{ #category : 'event handling' }
SkBoardElement >> clicked: anEvent [

	anEvent button = BlMouseButton secondary ifFalse: [ ^ self clickAt: anEvent localPosition ].
	secondaryAction value: ((self cellAt: anEvent localPosition) ifNotNil: [ :cell | map battleCellOf: cell ])
]

{ #category : 'colors' }
SkBoardElement >> colorOfTerrain: aSymbol at: aCell [
	"The colour of the top of a cell in my map's biome, slightly checkered so cells stay readable."

	| base |
	base := self palette colorOfKind: aSymbol.
	^ (aCell x + aCell y) even
		  ifTrue: [ base ]
		  ifFalse: [ base adjustBrightness: 0.03 ]
]

{ #category : 'accessing' }
SkBoardElement >> facingWedges [
	"The wedge that shows where each entity looks, by entity."

	^ facingWedges
]

{ #category : 'effects' }
SkBoardElement >> fade: anEntity then: aBlock [
	"Fade anEntity out over two steps, with its badge, then evaluate aBlock. Without animation, or when I do not draw it, evaluate it at once."

	| pieces |
	(self isAnimated and: [ self isDrawing: anEntity ]) ifFalse: [ ^ aBlock value ].
	pieces := self movingPiecesOf: anEntity.
	self animate: [ :t | pieces do: [ :each | each opacity: 1 - t ] ] over: 2 then: aBlock
]

{ #category : 'showing' }
SkBoardElement >> fitIn: aViewport [
	"Zoom aViewport so that I fill most of it, in its middle. I may have another shape than the one I was last laid out with: my constraints tell."

	| size zoom |
	size := (self boundsOfPiece: self) extent.
	aViewport resetView.
	zoom := (aViewport extent x / size x min: aViewport extent y / size y) * 0.9.
	aViewport zoomBy: zoom at: 0 @ 0.
	aViewport panBy: aViewport extent - (size * aViewport zoom) / 2
]

{ #category : 'building' }
SkBoardElement >> fitToMap [
	"From above, a cell is a square and a column has no height."

	self isFromAbove ifFalse: [
			projection := IsoProjection new.
			levelHeight := 14.
			^ super fitToMap ].
	projection := SkTopProjection new
		              origin: 24 @ 30;
		              yourself.
	levelHeight := 0.
	self extent: map extent * (projection tileWidth @ projection tileHeight) + (48 @ 60)
]

{ #category : 'building' }
SkBoardElement >> flatPieceOf: anArt at: aCell [
	"anArt fitted to the top face of aCell: its canvas is the bounding box of the diamond, whose corners are top, right, bottom and left. From above, the diamond is turned and stretched into the square."

	| corners side |
	corners := self topOfCell: aCell.
	self isFromAbove ifFalse: [
			^ (anArt asElementOfHeight: corners third y - corners first y)
				  position: corners fourth x @ corners first y;
				  yourself ].
	side := projection tileWidth.
	^ BlElement new
		  extent: side asPoint;
		  position: corners first;
		  clipChildren: false;
		  addChild: (anArt asElement transformDo: [ :t |
						   t
							   topLeftOrigin;
							   scaleBy: side asPoint * 2 sqrt / anArt extent;
							   rotateBy: -45;
							   translateBy: side / -2 @ (side / 2) ]);
		  yourself
]

{ #category : 'effects' }
SkBoardElement >> floatAnchorOf: anEntity [
	"Where a number floats up from, in my coordinates: the top middle of the badge of anEntity."

	^ entityBadges
		  at: anEntity
		  ifPresent: [ :badge | badge constraints position + (badge constraints horizontal resizer size / 2 @ 0) ]
		  ifAbsent: [ (self spriteBoundsOf: anEntity) topCenter ]
]

{ #category : 'geometry' }
SkBoardElement >> footOf: aCell [
	"Where what stands on aCell stands: its middle, or lower from above, so that a figure stays inside its square."

	^ (self middleOf: aCell) + (0 @ (self isFromAbove
		    ifTrue: [ 14 ]
		    ifFalse: [ 0 ]))
]

{ #category : 'effects' }
SkBoardElement >> glow: someCells color: aColor then: aBlock [
	"Make someCells, cells of my grid, glow in aColor for two steps, above their tints, then evaluate aBlock. Without animation, evaluate it at once."

	self isAnimated ifFalse: [ ^ aBlock value ].
	glowMarkers := someCells
		               collect: [ :cell |
				               | marker |
				               marker := (self polygonElement: (self topOfCell: cell))
					                         background: (aColor alpha: 0.6);
					                         border: (BlBorder paint: aColor width: 2);
					                         opacity: 0;
					                         yourself.
				               self addChild: marker at: (self indexAboveTintsOf: cell).
				               marker ]
		               as: OrderedCollection.
	self animate: [ :t | glowMarkers do: [ :each | each opacity: 1 - (t * 2 - 1) abs ] ] over: 2 then: [
			self clearGlow.
			aBlock value ]
]

{ #category : 'accessing' }
SkBoardElement >> glowMarkers [

	^ glowMarkers
]

{ #category : 'selection' }
SkBoardElement >> hoverCell: aCellOrNil [
	"Also show what a click there would do, or where the fighter there could walk (see showAim), and tell my hover action."

	aCellOrNil = hoveredCell ifTrue: [ ^ self ].
	super hoverCell: aCellOrNil.
	self showAim.
	hoverAction value: (aCellOrNil ifNotNil: [ :cell | map battleCellOf: cell ])
]

{ #category : 'private' }
SkBoardElement >> indexAboveTintsOf: aCell [
	"The index of my child right above the top face of aCell and the tints already on it: the hover, the reach, and the range."

	| index |
	index := (self children indexOf: (topFaces at: aCell)) + 1.
	[ index <= self childrenCount and: [ self isTint: (self children at: index) ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : 'initialization' }
SkBoardElement >> initialize [
	"IsoMapElement takes any button for a click: I tell the right one apart. The second of two quick clicks comes as a double click only (see TacControl>>initialize): it is a click on a cell like any other."

	super initialize.
	rotation := 0.
	settings := SkBoardSettings default.
	cellAction := [ :cell |  ].
	secondaryAction := [ :cellOrNil |  ].
	hoverAction := [ :cellOrNil |  ].
	self resetMarkers.
	self removeEventHandlersSuchThat: [ :each | each eventsToHandle includes: BlClickEvent ].
	self addEventHandlerOn: BlClickEvent do: [ :event | self clicked: event ].
	self addEventHandlerOn: BlDoubleClickEvent do: [ :event | self clicked: event ]
]

{ #category : 'effects' }
SkBoardElement >> isAnimated [
	"Whether my slides and effects take time: only shown in a space, with a step."

	^ stepDuration isZero not and: [ self isAttachedToSceneGraph ]
]

{ #category : 'testing' }
SkBoardElement >> isDrawing: anEntity [
	"Whether I drew anEntity when I was last built: only then can it slide."

	^ entityPieces includesKey: anEntity
]

{ #category : 'accessing' }
SkBoardElement >> isFromAbove [

	^ settings isFromAbove
]

{ #category : 'testing' }
SkBoardElement >> isTint: aChild [

	^ aChild == hoverMarker or: [ (reachMarkers includes: aChild) or: [ rangeMarkers includes: aChild ] ]
]

{ #category : 'accessing' }
SkBoardElement >> map: aBoardMap [
	"Also take the background of the map's biome, and turn the map as I was turned."

	self background: (SkBiomePalette of: aBoardMap biome) background.
	aBoardMap rotation: rotation.
	super map: aBoardMap
]

{ #category : 'private' }
SkBoardElement >> middleOf: aCell [
	"The middle of the top face of aCell."

	| corners |
	corners := self topOfCell: aCell.
	^ (corners at: 2) + (corners at: 4) / 2
]

{ #category : 'private' }
SkBoardElement >> newArrivalOf: anArrival at: aCell [
	"Where and when a fighter comes: a frame inside aCell in its team's colour, with the round."

	| corners middle color text |
	corners := self topOfCell: aCell.
	middle := self middleOf: aCell.
	color := map colorOfTeam: anArrival team.
	text := TacText label: 'R' , anArrival round printString color: Color white.
	text position: middle - ((TacText widthOf: 'R' , anArrival round printString) / 2 @ (TacText lineHeight / 2)).
	^ {
		  ((self polygonElement: (corners collect: [ :each | each + (middle - each * 0.12) ]))
			   background: (color alpha: 0.4);
			   border: (BlBorder paint: color width: 2);
			   yourself).
		  text }
]

{ #category : 'aiming' }
SkBoardElement >> newArrowFrom: aCell to: anotherCell [
	"An arrow over the ground from the middle of aCell to that of anotherCell."

	| from to along across neck |
	from := self middleOf: aCell.
	to := self middleOf: anotherCell.
	along := to - from / (from distanceTo: to).
	across := along y negated @ along x.
	neck := to - (along * 14).
	^ (self polygonElement: {
				   (from + (across * 3)).
				   (neck + (across * 3)).
				   (neck + (across * 9)).
				   to.
				   (neck - (across * 9)).
				   (neck - (across * 3)).
				   (from - (across * 3)) })
		  background: Color white;
		  border: (BlBorder paint: (Color black alpha: 0.7) width: 1);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newBeaconOf: aCell heldBy: aTeamOrNil [
	"A ring on the top face of aCell, in the colour of the team that holds its beacon, pale on a dark disc when it is free, to show on sand and stone. It is wide, so that it shows around a fighter standing there."

	| corners middle extent color |
	corners := self topOfCell: aCell.
	middle := (corners at: 2) + (corners at: 4) / 2.
	extent := (corners at: 2) x - (corners at: 4) x @ ((corners at: 3) y - (corners at: 1) y) * 0.7.
	color := aTeamOrNil ifNil: [ self class freeBeaconColor ] ifNotNil: [ :team | map colorOfTeam: team ].
	^ BlElement new
		  geometry: BlEllipseGeometry new;
		  extent: extent;
		  position: middle - (extent / 2);
		  background: (aTeamOrNil ifNil: [ Color black alpha: 0.5 ] ifNotNil: [ color alpha: 0.3 ]);
		  border: (BlBorder paint: color width: 3);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newBlastMarker: points [

	^ (self polygonElement: points)
		  background: (self class blastColor alpha: 0.45);
		  border: (BlBorder paint: self class blastColor width: 1);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newFacingOf: anEntity [
	"A wedge in the colour of its team, on the side of its cell it looks toward, wide enough to show from behind the figure."

	| side middle edge half |
	side := self sideOf: anEntity position toward: (map facingOf: anEntity name).
	middle := self middleOf: anEntity position.
	edge := side first + side last / 2 - middle.
	half := side last - side first * 0.36.
	^ (self polygonElement: {
				   (middle + (edge * 0.5) - half).
				   (middle + edge).
				   (middle + (edge * 0.5) + half) })
		  background: anEntity color;
		  border: (BlBorder paint: (Color white alpha: 0.8) width: 1);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newFogOf: aCell [
	"A dark veil over what shows of the column of aCell: its top face and its two sides."

	| top ground |
	top := self topOfCell: aCell.
	ground := projection cornersOfCell: aCell.
	^ (self polygonElement: {
				   (top at: 1).
				   (top at: 2).
				   (ground at: 2).
				   (ground at: 3).
				   (ground at: 4).
				   (top at: 4) })
		  background: self class fogColor;
		  yourself
]

{ #category : 'aiming' }
SkBoardElement >> newGhostOf: anEntity at: aCell [
	"The figure of anEntity, seen through, where it would be on aCell."

	^ (anEntity sprite asElementOfHeight: anEntity height)
		  position: (self boundsOf: anEntity at: aCell) origin;
		  opacity: 0.65;
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newGoalOf: aCell for: aTeam [
	"A diamond inside the top face of aCell, in the colour of the team that must reach it: a beacon is a ring."

	| corners middle color |
	corners := self topOfCell: aCell.
	middle := (corners at: 2) + (corners at: 4) / 2.
	color := map colorOfTeam: aTeam.
	^ (self polygonElement: (corners collect: [ :each | each + (middle - each * 0.22) ]))
		  background: (color alpha: 0.35);
		  border: (BlBorder paint: color width: 3);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newHeight: aNumber of: aCell [
	"The number of levels of aCell, small, in its top left corner."

	^ (BlTextElement new text: (aNumber printString asRopedText
				    foreground: (Color white alpha: 0.75);
				    fontSize: 11;
				    yourself))
		  position: (self topOfCell: aCell) first + (4 @ 1);
		  yourself
]

{ #category : 'aiming' }
SkBoardElement >> newLabel: aString color: aColor at: aPoint [
	"aString in a dark pill whose bottom middle is a little above aPoint, inside me."

	| extent |
	extent := (TacText widthOf: aString) + 12 @ (TacText lineHeight + 4).
	^ BlElement new
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		  background: (Color
				   r: 0.07
				   g: 0.07
				   b: 0.09
				   alpha: 0.9);
		  border: (BlBorder paint: aColor width: 1);
		  extent: extent;
		  position: (aPoint - (extent x / 2 @ (extent y + 2)) max: 0 @ 0);
		  addChild: ((TacText label: aString color: aColor)
				   position: 6 @ 2;
				   yourself);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newNoteOutlineOf: aCell [
	"An amber outline just inside the top face of aCell, so that the outlines of neighbour cells stay apart."

	| corners middle |
	corners := self topOfCell: aCell.
	middle := (corners at: 2) + (corners at: 4) / 2.
	^ (self polygonElement: (corners collect: [ :each | each + (middle - each * 0.12) ]))
		  border: (BlBorder paint: self class noteColor width: 2);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newNoteTagOf: aCell [
	"A small amber tag with the notes of aCell, hanging from the front corner of the cell, so that it hides neither the outline nor a fighter standing there."

	| bottom text width |
	bottom := (self topOfCell: aCell) third.
	text := self noteTextOf: aCell.
	width := text size * 6 + 10.
	^ BlElement new
		  geometry: (BlRoundedRectangleGeometry cornerRadius: 4);
		  background: self class noteColor;
		  extent: width @ 15;
		  position: bottom - (width / 2 @ 4);
		  addChild: ((BlTextElement new text: (text asRopedText
						     foreground: (Color r: 0.12 g: 0.09 b: 0.02);
						     fontSize: 10;
						     yourself))
				   position: 5 @ 1;
				   yourself);
		  yourself
]

{ #category : 'private' }
SkBoardElement >> newShadowOf: aCell along: aDirection [

	| side middle inner |
	side := self sideOf: aCell toward: aDirection.
	middle := self middleOf: aCell.
	inner := side collect: [ :each | each + (middle - each * 0.25) ].
	^ (self polygonElement: side , inner reversed)
		  background: (Color black alpha: 0.6);
		  yourself
]

{ #category : 'aiming' }
SkBoardElement >> newStepOf: aCell [
	"What shows that a walk goes through aCell: a diamond a little smaller than it."

	| middle |
	middle := self middleOf: aCell.
	^ (self polygonElement: ((self topOfCell: aCell) collect: [ :each | each + (middle - each * 0.18) ]))
		  background: (self class walkColor alpha: 0.75);
		  border: (BlBorder paint: (Color black alpha: 0.5) width: 1);
		  yourself
]

{ #category : 'showing' }
SkBoardElement >> newViewport [
	"A frame that shows me, which a person can zoom and pan. Each time it changes size, I fill most of it again."

	| viewport |
	viewport := IsoMapView new
		            mapElement: self;
		            constraintsDo: [ :c |
				            c horizontal matchParent.
				            c vertical matchParent ];
		            yourself.
	viewport addEventHandlerOn: BlElementExtentChangedEvent do: [ :event | self fitIn: viewport ].
	^ viewport
]

{ #category : 'showing' }
SkBoardElement >> newViewportChangedBy: aBlock [
	"As newViewport, with a SkBoardToolbar in its corner. aBlock takes each change it asks for, a block, and evaluates it once nothing slides on me."

	| viewport |
	viewport := self newViewport.
	viewport addChild: (SkBoardToolbar board: self in: viewport changingBy: aBlock).
	^ viewport
]

{ #category : 'accessing' }
SkBoardElement >> noteTags [

	^ noteTags
]

{ #category : 'private' }
SkBoardElement >> noteTextOf: aCell [
	"The first note of aCell, and how many more there are: a tag stays narrow, so that it fits in the board."

	| texts |
	texts := map notesAt: aCell.
	texts size = 1 ifTrue: [ ^ texts first ].
	^ texts first , ' +' , (texts size - 1) printString
]

{ #category : 'private' }
SkBoardElement >> paint: aMarker color: aColor alpha: aNumber [

	aMarker
		background: (aColor alpha: aNumber);
		border: (BlBorder paint: (aColor alpha: (aNumber * 2 min: 1)) width: 1)
]

{ #category : 'building' }
SkBoardElement >> palette [

	^ SkBiomePalette of: map biome
]

{ #category : 'accessing' }
SkBoardElement >> rangeMarkers [
	"The tints of the cells the chosen spell reaches where it may not be cast."

	^ rangeMarkers
]

{ #category : 'accessing' }
SkBoardElement >> reachableCells [
	"IsoTiles leaves out the selected unit's own cell, since a unit cannot move where it stands. A spell may be cast there, so I add it when the map says the battle accepts the chosen action there."

	| cells |
	cells := super reachableCells.
	selectedEntity ifNil: [ ^ cells ].
	^ (map accepts: selectedEntity at: selectedEntity position)
		  ifTrue: [ cells copyWith: selectedEntity position ]
		  ifFalse: [ cells ]
]

{ #category : 'building' }
SkBoardElement >> rebuild [
	"Also keep the badges apart, and tag each noted cell with its notes, above the fighters and below the badges, in painter's order."

	super rebuild.
	self spreadBadges.
	(map notedCells asSortedCollection: [ :a :b | (cellSequence indexOf: a) <= (cellSequence indexOf: b) ]) do: [ :each |
			| tag |
			tag := self newNoteTagOf: each.
			noteTags add: tag.
			self addChild: tag at: self childrenCount - badgeCount + 1 ]
]

{ #category : 'initialization' }
SkBoardElement >> resetMarkers [

	blastMarkers := OrderedCollection new.
	noteTags := OrderedCollection new.
	glowMarkers := OrderedCollection new.
	rangeMarkers := OrderedCollection new.
	aimMarkers := OrderedCollection new.
	facingWedges := IdentityDictionary new
]

{ #category : 'building' }
SkBoardElement >> resetPicking [

	super resetPicking.
	self resetMarkers
]

{ #category : 'showing' }
SkBoardElement >> rotateBy: aNumber [
	"Turn the board aNumber quarter turns clockwise, for a person to see what a cliff hides. The same fighter stays selected. The pointer is over another cell now: nothing is hovered until it moves."

	rotation := rotation + aNumber \\ 4.
	self hoverCell: nil.
	map rotation: rotation.
	self redrawKeepingSelection
]

{ #category : 'aiming' }
SkBoardElement >> showAbove: anElement [
	"Add a marker of the hovered cell above all I draw. My badges stay my last children, as IsoMapElement counts on it: the elevation alone lifts the marker over them."

	anElement elevation: (BlRelativeElevation elevation: 10).
	self addAim: anElement at: self childrenCount - badgeCount + 1
]

{ #category : 'aiming' }
SkBoardElement >> showAim [
	"Show what the hovered cell is about: over a tinted one, what a click there would do; over a fighter, while no spell is chosen, where it could walk."

	self clearAim.
	hoveredCell ifNil: [ ^ self ].
	(selectedEntity isNotNil and: [ self reachableCells includes: hoveredCell ]) ifTrue: [
			self showBlast.
			^ (map forecastOf: selectedEntity at: hoveredCell) changes do: [ :each | self showChange: each ] ].
	map chosenSpell ifNotNil: [ ^ self ].
	(map entityOccupying: hoveredCell) ifNotNil: [ :entity | entity == selectedEntity ifFalse: [ self showWalksOf: entity ] ]
]

{ #category : 'private' }
SkBoardElement >> showBlast [
	"Tint the cells the chosen spell would hit if cast at the hovered cell, and the fighters standing on them, whose bodies hide their cells. A cell's tint sits above its top face and the tints already on it, so what stands in front still covers it; a fighter's sits above the map, as the selection outline does. A fighter the viewer of my map does not see gets none."

	| cells |
	cells := map blastOf: selectedEntity at: hoveredCell.
	blastMarkers := cells
		                collect: [ :cell |
				                | marker |
				                marker := self newBlastMarker: (self topOfCell: cell).
				                self addChild: marker at: (self indexAboveTintsOf: cell).
				                marker ]
		                as: OrderedCollection.
	blastMarkers addAll: (map shownEntities select: [ :each | cells includes: each position ] thenCollect: [ :each |
				 | marker |
				 marker := self newBlastMarker: (self silhouetteOfEntity: each).
				 self addMarker: marker.
				 marker ])
]

{ #category : 'aiming' }
SkBoardElement >> showChange: aChange [
	"Show what an action would do to a fighter: where it goes, and over the place where it ends, what happens to it."

	| entity trail |
	entity := map entityNamed: aChange name.
	trail := aChange trail collect: [ :each | map boardCellOf: each ].
	aChange isWalk ifTrue: [
		trail allButFirst do: [ :cell | self addAim: (self newStepOf: cell) at: (self indexAboveTintsOf: cell) ] ].
	aChange isShift ifTrue: [
			self showAbove: (self newArrowFrom: trail first to: trail last).
			self showAbove: (self newGhostOf: entity at: trail last) ].
	aChange text ifNotEmpty: [ :text |
		self showAbove: (self newLabel: text color: aChange color at: (self anchorOf: entity after: aChange)) ]
]

{ #category : 'showing' }
SkBoardElement >> showFacingOf: aName [
	"The fighter named aName turned: put its wedge where it looks now. Nothing to do for one I do not draw."

	| entity old wedge index |
	entity := facingWedges keys detect: [ :each | each name = aName ] ifNone: [ ^ self ].
	old := facingWedges at: entity.
	wedge := self newFacingOf: entity.
	index := self children indexOf: old.
	self removeChild: old.
	self addChild: wedge at: index.
	facingWedges at: entity put: wedge.
	entityPieces at: entity put: ((entityPieces at: entity) collect: [ :each |
				 each == old
					 ifTrue: [ wedge ]
					 ifFalse: [ each ] ])
]

{ #category : 'movement' }
SkBoardElement >> showReachOf: anEntity [
	"Also paint the tints blue when they are those of a spell, and tint paler the cells it reaches where it may not be cast."

	super showReachOf: anEntity.
	map chosenSpell ifNotNil: [
			reachMarkers do: [ :each | self paint: each color: self class castColor alpha: 0.45 ].
			((map rangeOf: anEntity) copyWithoutAll: self reachableCells) do: [ :cell |
				rangeMarkers add: (self tint: cell color: self class castColor alpha: 0.12) ] ].
	self showAim
]

{ #category : 'aiming' }
SkBoardElement >> showWalksOf: anEntity [
	"Tint the cells anEntity could walk to on its next turn, in its team's colour."

	(map reachOf: anEntity) do: [ :cell | aimMarkers add: (self tint: cell color: anEntity color alpha: 0.4) ]
]

{ #category : 'accessing' }
SkBoardElement >> showsNames [

	^ settings showsNames
]

{ #category : 'geometry' }
SkBoardElement >> sideOf: aCell toward: aDirection [
	"The two corners of the top face of aCell on its side toward aDirection, on the grid."

	| corners index |
	corners := self topOfCell: aCell.
	index := #( #north #east #south #west ) indexOf: aDirection.
	^ {
		  (corners at: index).
		  (corners atWrap: index + 1) }
]

{ #category : 'building' }
SkBoardElement >> spreadBadges [
	"Lift each badge that covers another one, so that all can be read when fighters stand close. The lowest on the screen stays above its fighter, and the ones behind it go up."

	| placed |
	placed := OrderedCollection new.
	(entityBadges values asSortedCollection: [ :a :b | a constraints position y >= b constraints position y ]) do: [ :each |
			[
				placed
					detect: [ :other | (self boundsOfPiece: other) intersects: (self boundsOfPiece: each) ]
					ifFound: [ :other |
							each position: each constraints position x @ ((self boundsOfPiece: other) top - (self boundsOfPiece: each) height - 1).
							true ]
					ifNone: [ false ] ] whileTrue.
			placed add: each ]
]

{ #category : 'building' }
SkBoardElement >> spriteBoundsOf: anEntity [
	"As IsoMapElement, but the middle of the figure's base stands where a fighter stands (see footOf:), not the bottom of its picture: a figure's base is drawn above the bottom of its canvas (see SkArt class>>figureFoot)."

	| scale |
	scale := anEntity height / anEntity sprite height.
	^ (super spriteBoundsOf: anEntity) translateBy: (self footOf: anEntity position) - (self middleOf: anEntity position)
		  + (0 @ (anEntity sprite height - SkArt figureFoot y * scale))
]

{ #category : 'accessing' }
SkBoardElement >> stepDuration [
	"How long a moving fighter stays on each cell. My effects last a few steps."

	^ stepDuration
]

{ #category : 'private' }
SkBoardElement >> tint: aCell color: aColor alpha: aNumber [
	"Tint the top face of aCell, above the tints already on it, under what stands in front of it."

	| marker |
	marker := self polygonElement: (self topOfCell: aCell).
	self paint: marker color: aColor alpha: aNumber.
	self addChild: marker at: (self indexAboveTintsOf: aCell).
	^ marker
]

{ #category : 'showing' }
SkBoardElement >> toggleNames [
	"Show the names of the fighters in their badges, or only their HP."

	settings toggleNames.
	self redrawKeepingSelection
]

{ #category : 'showing' }
SkBoardElement >> toggleViewFromAbove [
	"Show me from above, or as before. The pointer is over another cell now: nothing is hovered until it moves."

	self hoverCell: nil.
	settings toggleViewFromAbove.
	self redrawKeepingSelection
]

{ #category : 'building' }
SkBoardElement >> uprightPieceOf: anArt at: aCell [
	"anArt standing on aCell, as high as a fighter."

	| scale |
	scale := self class figureHeight / anArt height.
	^ (anArt asElementOfHeight: self class figureHeight)
		  position: (self footOf: aCell) - (SkArt decorationFoot * scale);
		  yourself
]

{ #category : 'event handling' }
SkBoardElement >> whenCellClickedDo: aBlock [
	"Evaluate aBlock with the battle cell clicked, each time one is."

	cellAction := aBlock
]

{ #category : 'event handling' }
SkBoardElement >> whenCellHoveredDo: aBlock [
	"Evaluate aBlock each time the pointer comes to another cell, with the battle cell, or nil outside the board. Drawn anew, I evaluate it again."

	hoverAction := aBlock
]

{ #category : 'event handling' }
SkBoardElement >> whenSecondaryClickDo: aBlock [
	"Evaluate aBlock at each right click, with the battle cell clicked, or nil outside the board."

	secondaryAction := aBlock
]
