"
I am the IsoTiles map of a battle: its terrain, and an entity for each living fighter, named after it, in its team's colour, with its HP in a badge.

The engine counts cells from 1@1, IsoTiles from 0@0. A person may also turn the board: my `rotation` is how many quarter turns it shows. `boardCellOf:` and `battleCellOf:` convert; nothing else should.

I hold the action the person chose: a move, or the spell named by `chosenSpell`. `actionOf:at:` makes it for a clicked cell. When IsoMapElement asks `pathsFor:` where a unit may go, I ask the battle whether that action is legal at each cell, and the board tints those cells. The rules stay in the engine.

I also hold who holds each beacon and the points of each team, the cells a team must reach, where each fighter looks, and who is still to come.

On a map with fog, my `viewer` is the team whose sight I show, or nil to show all. I work out the cells it sees from where its fighters stand on me, so that they follow the playback, not the battle. I leave out of my entities to draw the enemies it does not see, and I judge the person's actions on the battle as it sees it (`seenBattle`), so that the tints tell nothing of them.

I am built once from the battle. After that, SkBattleView changes me as it plays back the battle's events.
"
Class {
	#name : 'SkBoardMap',
	#superclass : 'IsoMap',
	#instVars : [
		'battle',
		'chosenSpell',
		'grounds',
		'statuses',
		'notes',
		'teams',
		'teamColors',
		'beaconHolders',
		'points',
		'viewer',
		'seenCells',
		'seenBattle',
		'hps',
		'rotation',
		'arrivals',
		'facings'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkBoardMap class >> battle: aBattle [

	^ self new setBattle: aBattle
]

{ #category : 'colors' }
SkBoardMap class >> colorsOfTeams: someTeams [
	"Answer a colour for each team: its own when it is named red or blue, else the next of the other colours."

	| others |
	others := ReadStream on: self otherTeamColors.
	^ Dictionary newFrom: (someTeams collect: [ :each | each -> (self namedTeamColors at: each ifAbsent: [ others next ]) ])
]

{ #category : 'colors' }
SkBoardMap class >> namedTeamColors [
	"The colours of the teams named after one, as the menu names them: Play red, Play blue."

	^ Dictionary newFrom: {
			  (#red -> (Color r: 0.85 g: 0.3 b: 0.3)).
			  (#blue -> (Color r: 0.3 g: 0.5 b: 0.95)) }
]

{ #category : 'colors' }
SkBoardMap class >> otherTeamColors [
	"The colours of the other teams, in the order they are met."

	^ {
		  (Color r: 0.35 g: 0.7 b: 0.35).
		  (Color r: 0.85 g: 0.7 b: 0.25) }
]

{ #category : 'actions' }
SkBoardMap >> accepts: anEntity at: aCell [
	"Whether the battle as my viewer sees it accepts now the chosen action of the fighter of anEntity at aCell, a cell of my grid."

	| seen |
	seen := self seenBattle.
	^ seen isLegal: (self actionOf: (seen fighterNamed: anEntity name) at: (self battleCellOf: aCell))
]

{ #category : 'actions' }
SkBoardMap >> actionOf: aFighter at: aCell [
	"Answer what a click on the battle cell aCell asks for aFighter: a cast of the chosen spell there, or a move there."

	^ chosenSpell
		  ifNil: [ SkMove fighter: aFighter name to: aCell ]
		  ifNotNil: [ :spell | SkCast fighter: aFighter name spell: spell at: aCell ]
]

{ #category : 'adding' }
SkBoardMap >> addFighter: aFighter at: aCell facing: aDirection hp: aNumber [
	"Add an entity for aFighter on the battle cell aCell, in its team's colour, with its HP and the kinds of its statuses. The playback says where it stands, since the battle may be ahead."

	statuses at: aFighter name put: (aFighter statuses collect: [ :status | status kind ]).
	facings at: aFighter name put: aDirection.
	self addEntity: ((self entityFor: aFighter color: (teamColors at: aFighter team))
			 position: (self boardCellOf: aCell);
			 yourself).
	self showHp: aNumber of: aFighter name
]

{ #category : 'arrivals' }
SkBoardMap >> arrivalAt: aCell ifFound: foundBlock ifNone: noneBlock [
	"Evaluate foundBlock with the next SkArrival on aCell, a cell of my grid."

	| cell |
	cell := self battleCellOf: aCell.
	^ (self arrivals select: [ :each | each cell = cell ])
		  ifEmpty: noneBlock
		  ifNotEmpty: [ :found | foundBlock value: (found detectMin: [ :each | each round ]) ]
]

{ #category : 'arrivals' }
SkBoardMap >> arrivalLines [
	"Who comes, a line for each round."

	^ (self arrivals collect: [ :each | each round ] as: Set) asSortedCollection collect: [ :round |
			  'Round {1}: {2} arriving' format: {
					  round.
					  (', ' join: (self arrivals select: [ :each | each round = round ] thenCollect: [ :each | each fighter name ])) } ]
]

{ #category : 'arrivals' }
SkBoardMap >> arrivals [
	"Who is still to come, as far as my viewer knows: in fog, only its own."

	self isFogged ifFalse: [ ^ arrivals ].
	^ arrivals select: [ :each | each team = viewer ]
]

{ #category : 'arrivals' }
SkBoardMap >> arrive: anArrived [
	"The fighter of anArrived joins the others, with all its HP."

	| fighter |
	fighter := anArrived fighter.
	arrivals := arrivals reject: [ :each | each fighter name = fighter name ].
	self
		addFighter: fighter
		at: anArrived cell
		facing: anArrived facing
		hp: fighter maxHp.
	statuses at: fighter name put: #(  )
]

{ #category : 'badges' }
SkBoardMap >> badgeOf: aName hp: aNumber [

	^ '{1} {2}' format: {
			  aName.
			  aNumber }
]

{ #category : 'accessing' }
SkBoardMap >> battle [

	^ battle
]

{ #category : 'converting' }
SkBoardMap >> battleCellOf: aCell [
	"Answer the battle cell that the cell aCell of my grid shows."

	| x y width height |
	x := aCell x.
	y := aCell y.
	rotation = 0 ifTrue: [ ^ x + 1 @ (y + 1) ].
	width := battle terrain width.
	height := battle terrain height.
	rotation = 1 ifTrue: [ ^ y + 1 @ (height - x) ].
	rotation = 2 ifTrue: [ ^ width - x @ (height - y) ].
	^ width - y @ (x + 1)
]

{ #category : 'beacons' }
SkBoardMap >> beaconAt: aCell ifFound: foundBlock ifNone: noneBlock [
	"Evaluate foundBlock with the team that holds the beacon on aCell, a cell of my grid, or nil when it is free. Evaluate noneBlock when no beacon is there."

	^ beaconHolders at: (self battleCellOf: aCell) ifPresent: foundBlock ifAbsent: noneBlock
]

{ #category : 'accessing' }
SkBoardMap >> biome [

	^ battle terrain biome
]

{ #category : 'actions' }
SkBoardMap >> blastOf: anEntity at: aCell [
	"The cells of my grid that the chosen spell of the fighter of anEntity would hit, cast at aCell. None when moving, or when the spell has no area: the tint of the target cell already shows what it hits."

	| seen spell |
	chosenSpell ifNil: [ ^ #(  ) ].
	seen := self seenBattle.
	spell := (seen fighterNamed: anEntity name) spellNamed: chosenSpell ifNone: [ ^ #(  ) ].
	spell area = 0 ifTrue: [ ^ #(  ) ].
	^ (seen cellsHitBy: spell at: (self battleCellOf: aCell)) collect: [ :each | self boardCellOf: each ]
]

{ #category : 'sight' }
SkBoardMap >> blocksSightAt: aCell [
	"Whether the ground I show on the battle cell aCell blocks sight."

	^ grounds at: aCell ifPresent: [ :ground | ground blocksSight ] ifAbsent: [ false ]
]

{ #category : 'converting' }
SkBoardMap >> boardCellOf: aCell [
	"Answer the cell of my grid that shows the battle cell aCell."

	| x y width height |
	x := aCell x.
	y := aCell y.
	rotation = 0 ifTrue: [ ^ x - 1 @ (y - 1) ].
	width := battle terrain width.
	height := battle terrain height.
	rotation = 1 ifTrue: [ ^ height - y @ (x - 1) ].
	rotation = 2 ifTrue: [ ^ width - x @ (height - y) ].
	^ y - 1 @ (width - x)
]

{ #category : 'actions' }
SkBoardMap >> chooseSpell: aNameOrNil [
	"Choose what a click does and what the board tints: cast the spell named aNameOrNil, or move when it is nil."

	chosenSpell := aNameOrNil
]

{ #category : 'actions' }
SkBoardMap >> chosenSpell [
	"The name of the spell the person chose, or nil when they chose to move."

	^ chosenSpell
]

{ #category : 'grounds' }
SkBoardMap >> clearGroundAt: aCell [
	"A laid ground is gone from the battle cell aCell. It was laid where the map had none."

	grounds removeKey: aCell ifAbsent: [ ].
	seenCells := nil
]

{ #category : 'notes' }
SkBoardMap >> clearNotes [
	"A new turn starts: the notes of the last one are gone."

	notes removeAll
]

{ #category : 'colors' }
SkBoardMap >> colorOfTeam: aTeam [

	^ teamColors at: aTeam
]

{ #category : 'initialization' }
SkBoardMap >> copyCell: aCell [
	"Give aCell the kind and height of its battle cell. Ground at height 0 is one level high, so that it shows above the water."

	| cell ground |
	ground := battle terrain.
	cell := self battleCellOf: aCell.
	(ground isWaterAt: cell) ifTrue: [
			self at: aCell put: #water.
			^ self heightAt: aCell put: 0 ].
	self heightAt: aCell put: (ground heightAt: cell) + 1.
	self at: aCell put: ((ground heightAt: cell) >= 2
			 ifTrue: [ #stone ]
			 ifFalse: [ #grass ])
]

{ #category : 'initialization' }
SkBoardMap >> copyTerrain [
	"My grid is that of the battle, turned as my rotation says: a quarter turn swaps its width and its height."

	| ground |
	ground := battle terrain.
	self extent: (rotation even
			 ifTrue: [ ground width @ ground height ]
			 ifFalse: [ ground height @ ground width ]).
	self cellsDo: [ :cell | self copyCell: cell ]
]

{ #category : 'statuses' }
SkBoardMap >> end: aKind of: aName [

	statuses at: aName put: ((self statusesOf: aName) copyWithout: aKind)
]

{ #category : 'accessing' }
SkBoardMap >> entitiesAt: aGridPoint [
	"Only the entities my viewer sees are drawn."

	^ (super entitiesAt: aGridPoint) select: [ :each | self shows: each ]
]

{ #category : 'accessing' }
SkBoardMap >> entitiesByFrontCell [
	"Only the entities my viewer sees are drawn."

	^ super entitiesByFrontCell collect: [ :group | group select: [ :each | self shows: each ] ]
]

{ #category : 'accessing' }
SkBoardMap >> entitiesInDrawOrder [
	"Only the entities my viewer sees are drawn."

	^ super entitiesInDrawOrder select: [ :each | self shows: each ]
]

{ #category : 'accessing' }
SkBoardMap >> entitiesInTurnOrder [
	"My entities, seen or not, in the order their fighters play."

	^ battle turnOrder flatCollect: [ :each |
		  entities detect: [ :entity | entity name = each name ] ifFound: [ :entity | { entity } ] ifNone: [ #(  ) ] ]
]

{ #category : 'initialization' }
SkBoardMap >> entityFor: aFighter color: aColor [
	"An entity drawn as the figure of the fighter's class, in its team's colour (see SkArt)."

	^ IsoEntity new
		  name: aFighter name;
		  position: (self boardCellOf: aFighter position);
		  height: SkBoardElement figureHeight;
		  color: aColor;
		  sprite: (SkArt figureOf: aFighter kind team: aColor);
		  badgeText: (self badgeOf: aFighter name hp: aFighter hp);
		  yourself
]

{ #category : 'accessing' }
SkBoardMap >> entityNamed: aName [

	^ entities detect: [ :each | each name = aName ]
]

{ #category : 'accessing' }
SkBoardMap >> entityOccupying: aCell [
	"Only the entities my viewer sees are drawn, and picked."

	^ (super entityOccupying: aCell) ifNotNil: [ :entity | (self shows: entity) ifTrue: [ entity ] ]
]

{ #category : 'facing' }
SkBoardMap >> face: aName to: aDirection [
	"The fighter named aName looks toward aDirection, as the battle says it: #north, #east, #south or #west."

	facings at: aName put: aDirection
]

{ #category : 'facing' }
SkBoardMap >> facingOf: aName [
	"Where the fighter named aName looks on my grid, turned as I am."

	| directions |
	directions := #( #north #east #south #west ).
	^ directions atWrap: (directions indexOf: (facings at: aName)) + rotation
]

{ #category : 'actions' }
SkBoardMap >> forecastOf: anEntity at: aCell [
	"What the chosen action of the fighter of anEntity at aCell, a cell of my grid, would do, as far as my viewer can tell."

	| seen |
	seen := self seenBattle.
	^ SkForecast of: (seen foresee: (self actionOf: (seen fighterNamed: anEntity name) at: (self battleCellOf: aCell)))
]

{ #category : 'statuses' }
SkBoardMap >> give: aKind to: aName [

	| kinds |
	kinds := (self statusesOf: aName) copyWithout: aKind.
	statuses at: aName put: (SkStatus kinds select: [ :each | each = aKind or: [ kinds includes: each ] ])
]

{ #category : 'beacons' }
SkBoardMap >> goalAt: aCell ifFound: foundBlock ifNone: noneBlock [
	"Evaluate foundBlock with the team that an aim asks to reach aCell, a cell of my grid."

	| cell |
	cell := self battleCellOf: aCell.
	^ battle aims detect: [ :each | each cells includes: cell ] ifFound: [ :aim | foundBlock value: aim team ] ifNone: noneBlock
]

{ #category : 'grounds' }
SkBoardMap >> groundAt: aCell ifFound: foundBlock ifNone: noneBlock [
	"The ground shown on aCell, a cell of my grid."

	^ grounds at: (self battleCellOf: aCell) ifPresent: foundBlock ifAbsent: noneBlock
]

{ #category : 'beacons' }
SkBoardMap >> hasBeacons [

	^ beaconHolders isNotEmpty
]

{ #category : 'beacons' }
SkBoardMap >> hold: aCell by: aTeam [
	"aTeam took the beacon on the battle cell aCell."

	beaconHolders at: aCell put: aTeam
]

{ #category : 'badges' }
SkBoardMap >> hpFractionOf: aName [
	"The part of its HP the fighter named aName has left, or nil when my viewer does not see it."

	(self showsFighterNamed: aName) ifFalse: [ ^ nil ].
	^ (self hpOf: aName) / (battle fighterNamed: aName) maxHp
]

{ #category : 'badges' }
SkBoardMap >> hpOf: aName [
	"The HP I show for the fighter named aName: those the playback got to."

	^ hps at: aName
]

{ #category : 'initialization' }
SkBoardMap >> initialize [

	super initialize.
	rotation := 0
]

{ #category : 'sight' }
SkBoardMap >> isFogged [
	"Whether I hide what my viewer does not see: only on a map with fog, for a team."

	^ viewer isNotNil and: [ battle terrain hasFog ]
]

{ #category : 'grounds' }
SkBoardMap >> lay: aGround at: aCell [
	"Show aGround on the battle cell aCell. It may block sight."

	grounds at: aCell put: aGround.
	seenCells := nil
]

{ #category : 'notes' }
SkBoardMap >> note: aString at: aCell [
	"Show the note aString of an AI on the battle cell aCell. A cell I do not show is left out."

	(self includesCell: (self boardCellOf: aCell)) ifFalse: [ ^ self ].
	(notes at: aCell ifAbsentPut: [ OrderedCollection new ]) add: aString
]

{ #category : 'notes' }
SkBoardMap >> notedCells [
	"The cells of my grid that hold notes, in the order they were first noted."

	^ notes keys collect: [ :each | self boardCellOf: each ]
]

{ #category : 'notes' }
SkBoardMap >> notesAt: aCell [
	"The texts noted on aCell, a cell of my grid, in the order they were noted."

	^ notes at: (self battleCellOf: aCell) ifAbsent: [ #(  ) ]
]

{ #category : 'movement' }
SkBoardMap >> pathOf: aFighter from: aCell to: anotherCell [
	"The cells from aCell to anotherCell, on my grid, for the chosen action: the walk of a move, or the two cells of a cast."

	chosenSpell ifNotNil: [
			^ {
				  aCell.
				  anotherCell } ].
	^ self seenBattle
		  pathFor: aFighter
		  to: (self battleCellOf: anotherCell)
		  ifFound: [ :walk | { aCell } , (walk collect: [ :each | self boardCellOf: each ]) ]
		  ifNone: [
				  {
					  aCell.
					  anotherCell } ]
]

{ #category : 'movement' }
SkBoardMap >> pathsFor: anEntity [
	"Answer the cells where the battle as my viewer sees it accepts the chosen action of the fighter of anEntity now, as IsoMapElement asks to tint them. Each cell comes with a path from the fighter's cell, as IsoMap>>pathsFor: answers: its walk for a move, or only its cell then the target for a cast, since nothing walks along it. Its own cell is always there, as IsoMap>>pathsFor: says; SkBoardElement tints it only when the battle accepts the action there."

	| fighter paths |
	fighter := self seenBattle fighterNamed: anEntity name.
	paths := Dictionary new.
	paths at: anEntity position put: { anEntity position }.
	(self targetsOf: fighter) do: [ :cell | paths at: cell put: (self pathOf: fighter from: anEntity position to: cell) ].
	^ paths
]

{ #category : 'beacons' }
SkBoardMap >> pointsLine [
	"The points of each team, and how many win."

	^ 'Beacons: {1} ({2} to win)' format: {
			  ((battle teams collect: [ :each |
					    '{1} {2}' format: {
							    each.
							    (points at: each) } ]) joinUsing: ', ').
			  battle class pointsToWin }
]

{ #category : 'beacons' }
SkBoardMap >> pointsOf: aTeam [

	^ points at: aTeam
]

{ #category : 'actions' }
SkBoardMap >> rangeOf: anEntity [
	"The cells of my grid within the range of the chosen spell of the fighter of anEntity, those where the battle refuses the cast included. None when moving."

	| seen fighter |
	chosenSpell ifNil: [ ^ #(  ) ].
	seen := self seenBattle.
	fighter := seen fighterNamed: anEntity name.
	^ (seen cellsInRangeOf: (fighter spellNamed: chosenSpell ifNone: [ ^ #(  ) ]) from: fighter) collect: [ :each |
		  self boardCellOf: each ]
]

{ #category : 'movement' }
SkBoardMap >> reachOf: anEntity [
	"The cells of my grid that the fighter of anEntity could walk to on its next turn, or now on its own (see SkBattle>>reachOf:). None while the playback has not brought it where it stands in the battle."

	| fighter |
	fighter := self seenBattle fighterNamed: anEntity name ifNone: [ ^ #(  ) ].
	(self boardCellOf: fighter position) = anEntity position ifFalse: [ ^ #(  ) ].
	^ (self seenBattle reachOf: fighter) collect: [ :each | self boardCellOf: each ]
]

{ #category : 'adding' }
SkBoardMap >> removeEntityNamed: aName [

	^ entities remove: (self entityNamed: aName)
]

{ #category : 'accessing' }
SkBoardMap >> rotation [
	"How many quarter turns, clockwise, my grid shows the battle with: 0 to 3. A cliff hides what is right behind it, so a person turns the board to see there."

	^ rotation
]

{ #category : 'accessing' }
SkBoardMap >> rotation: aNumber [
	"Turn my grid to aNumber quarter turns, 0 to 3, and my entities with it."

	| cells |
	aNumber = rotation ifTrue: [ ^ self ].
	cells := entities collect: [ :each | self battleCellOf: each position ].
	rotation := aNumber.
	self copyTerrain.
	entities with: cells do: [ :each :cell | each position: (self boardCellOf: cell) ]
]

{ #category : 'beacons' }
SkBoardMap >> score: aNumber for: aTeam [
	"aTeam has aNumber points in all."

	points at: aTeam put: aNumber
]

{ #category : 'sight' }
SkBoardMap >> seenBattle [
	"The battle as my viewer sees it: the battle itself, without fog. It judges the person's actions, so that the tints tell nothing of the enemies the viewer does not see. Kept until the battle changes."

	self isFogged ifFalse: [ ^ battle ].
	(seenBattle isNotNil and: [ seenBattle key = battle log size ]) ifFalse: [
		seenBattle := battle log size -> (battle copySeenBy: viewer) ].
	^ seenBattle value
]

{ #category : 'sight' }
SkBoardMap >> seenCells [
	"The battle cells my viewer sees, from where its fighters stand on me. Kept until one of them moves, or a ground comes or goes."

	| from |
	from := (entities select: [ :each | (teams at: each name) = viewer ] thenCollect: [ :each | self battleCellOf: each position ])
		        asArray.
	(seenCells isNotNil and: [ seenCells key = from ]) ifFalse: [
		seenCells := from -> (battle terrain cellsSeenFrom: from blockedBy: [ :cell | self blocksSightAt: cell ]) ].
	^ seenCells value
]

{ #category : 'initialization' }
SkBoardMap >> setBattle: aBattle [
	"Copy the terrain of aBattle with its grounds, its beacons, the points and who is still to come, and add an entity for each living fighter. No AI noted anything yet. I show all until a viewer is set."

	battle := aBattle.
	self copyTerrain.
	grounds := Dictionary new.
	aBattle terrain cellsDo: [ :cell | (aBattle groundAt: cell) ifNotNil: [ :ground | grounds at: cell put: ground ] ].
	beaconHolders := OrderedDictionary new.
	aBattle beacons do: [ :cell | beaconHolders at: cell put: (aBattle holderOfBeaconAt: cell) ].
	points := Dictionary new.
	aBattle teams do: [ :each | points at: each put: (aBattle pointsOf: each) ].
	statuses := Dictionary new.
	hps := Dictionary new.
	facings := Dictionary new.
	arrivals := aBattle arrivals.
	notes := OrderedDictionary new.
	teamColors := self class colorsOfTeams: aBattle teams.
	teams := Dictionary new.
	aBattle allFighters do: [ :each | teams at: each name put: each team ].
	aBattle livingFighters do: [ :each |
			self
				addFighter: each
				at: each position
				facing: each facing
				hp: each hp ]
]

{ #category : 'badges' }
SkBoardMap >> showHp: aNumber of: aName [

	hps at: aName put: aNumber.
	(self entityNamed: aName) badgeText: (self badgeOf: aName hp: aNumber)
]

{ #category : 'sight' }
SkBoardMap >> shownEntities [
	"My entities that my viewer sees."

	^ entities select: [ :each | self shows: each ]
]

{ #category : 'sight' }
SkBoardMap >> shows: anEntity [
	"Whether my viewer sees the fighter of anEntity: one of its own, or one on a cell it sees."

	self isFogged ifFalse: [ ^ true ].
	^ (teams at: anEntity name) = viewer or: [ self showsCell: (self battleCellOf: anEntity position) ]
]

{ #category : 'sight' }
SkBoardMap >> showsCell: aCell [
	"Whether my viewer sees the battle cell aCell."

	self isFogged ifFalse: [ ^ true ].
	^ self seenCells includes: aCell
]

{ #category : 'sight' }
SkBoardMap >> showsFighterNamed: aName [
	"Whether my viewer sees the fighter named aName now. A dead one is no more on the board."

	^ entities detect: [ :each | each name = aName ] ifFound: [ :entity | self shows: entity ] ifNone: [ self isFogged not ]
]

{ #category : 'sight' }
SkBoardMap >> showsThoughtsOf: aName [
	"Whether my viewer reads what the AI of the fighter named aName says and notes. In fog, only its own side's: the others' would tell what they see."

	^ self isFogged not or: [ (teams at: aName) = viewer ]
]

{ #category : 'statuses' }
SkBoardMap >> statusesOf: aName [
	"The kinds of the statuses shown for the fighter named aName, in the order of SkStatus class>>kinds."

	^ statuses at: aName ifAbsent: [ #(  ) ]
]

{ #category : 'actions' }
SkBoardMap >> targetsOf: aFighter [
	"The cells of my grid where the battle as my viewer sees it accepts the chosen action of aFighter now. For a move, the battle knows which cells are near enough to check."

	| seen targets |
	seen := self seenBattle.
	chosenSpell ifNil: [ ^ (seen destinationsOf: aFighter) collect: [ :each | self boardCellOf: each ] ].
	targets := OrderedCollection new.
	self cellsDo: [ :cell | (seen isLegal: (self actionOf: aFighter at: (self battleCellOf: cell))) ifTrue: [ targets add: cell ] ].
	^ targets
]

{ #category : 'sight' }
SkBoardMap >> viewer [
	"The team whose sight I show, or nil when I show all."

	^ viewer
]

{ #category : 'sight' }
SkBoardMap >> viewer: aTeamOrNil [
	"Show what the team aTeamOrNil sees, or all when it is nil."

	viewer := aTeamOrNil.
	seenCells := nil.
	seenBattle := nil
]
