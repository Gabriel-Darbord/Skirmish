Class {
	#name : 'SkBoardMapTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'tests' }
SkBoardMapTest >> testAFacingTurnsWithTheBoard [
	"North is the side of the first row. After a quarter turn clockwise, that side is on the east of the grid."

	| map |
	map := SkBoardMap battle: battle.
	map face: 'Ann' to: #north.
	self assert: (map facingOf: 'Ann') equals: #north.
	map rotation: 1.
	self assert: (map facingOf: 'Ann') equals: #east.
	map rotation: 3.
	self assert: (map facingOf: 'Ann') equals: #west
]

{ #category : 'tests' }
SkBoardMapTest >> testAFighterOfNoKitIsDrawnPlain [

	| map sprite |
	map := SkBoardMap battle: battle.
	sprite := (map entityNamed: 'Ann') sprite.
	self assert: sprite shapes identicalTo: (SkArt figureOf: 'pawn') shapes.
	self assert: sprite teamColor equals: (SkBoardMap namedTeamColors at: #red)
]

{ #category : 'tests' }
SkBoardMapTest >> testAQuarterTurnIsClockwise [
	"The corner at the top of the board, the west of the first row, goes to its right."

	| map |
	map := SkBoardMap battle: battle.
	map rotation: 1.
	self assert: (map boardCellOf: 1 @ 1) equals: 2 @ 0.
	self assert: (map boardCellOf: 4 @ 1) equals: 2 @ 3
]

{ #category : 'tests' }
SkBoardMapTest >> testARotatedMapShowsTheSameBattle [
	"Each quarter turn shows every cell and every fighter of the battle somewhere else, with the same heights; four of them, where it was."

	| map terrain |
	terrain := battle terrain.
	map := SkBoardMap battle: battle.
	#( 1 2 3 0 ) do: [ :rotation |
			map rotation: rotation.
			self assert: map extent equals: (rotation even
					 ifTrue: [ 4 @ 3 ]
					 ifFalse: [ 3 @ 4 ]).
			terrain cellsDo: [ :cell |
					| shown |
					shown := map boardCellOf: cell.
					self assert: (map includesCell: shown).
					self assert: (map battleCellOf: shown) equals: cell.
					self assert: (map at: shown) = #water equals: (terrain isWaterAt: cell).
					(terrain isWaterAt: cell) ifFalse: [ self assert: (map heightAt: shown) equals: (terrain heightAt: cell) + 1 ] ].
			battle fighters do: [ :each | self assert: (map entityNamed: each name) position equals: (map boardCellOf: each position) ] ].
	self assert: (map entityNamed: 'Bob') position equals: 2 @ 0
]

{ #category : 'tests' }
SkBoardMapTest >> testActionOfAClickIsTheChosenOne [

	| map ann |
	map := SkBoardMap battle: battle.
	ann := battle fighterNamed: 'Ann'.
	self assert: (map actionOf: ann at: 1 @ 2) equals: (SkMove fighter: 'Ann' to: 1 @ 2).
	map chooseSpell: 'Bolt'.
	self assert: (map actionOf: ann at: 1 @ 2) equals: (SkCast fighter: 'Ann' spell: 'Bolt' at: 1 @ 2)
]

{ #category : 'tests' }
SkBoardMapTest >> testBeaconsAndPointsAreShownAsTheBattleHasThem [

	| map holder |
	map := SkBoardMap battle: self duelInFog.
	holder := [ :cell | map beaconAt: cell ifFound: [ :team | team ] ifNone: [ #none ] ].
	self assert: map hasBeacons.
	self assert: (holder value: 2 @ 0) isNil.
	self assert: (holder value: 0 @ 0) equals: #none.
	self assert: map pointsLine equals: 'Beacons: red 0, blue 0 (10 to win)'.
	map
		hold: 3 @ 1 by: #blue;
		score: 2 for: #blue.
	self assert: (holder value: 2 @ 0) equals: #blue.
	self assert: (map pointsOf: #blue) equals: 2.
	self assert: map pointsLine equals: 'Beacons: red 0, blue 2 (10 to win)'.
	self deny: (SkBoardMap battle: battle) hasBeacons
]

{ #category : 'tests' }
SkBoardMapTest >> testBlastIsEveryCellTheChosenAreaSpellWouldHit [
	"Fireball at Bob hits his cell and the cells next to it, the hill below him included. A spell without an area, or a move, has no blast to show."

	| map ann |
	battle := self duelWithAnnSpells: {
			          self fireball.
			          self strike }.
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	self assertEmpty: (map blastOf: ann at: 2 @ 0).
	map chooseSpell: 'Fireball'.
	self assert: (map blastOf: ann at: 2 @ 0) asArray equals: {
			(1 @ 0).
			(2 @ 0).
			(3 @ 0).
			(2 @ 1) }.
	map chooseSpell: 'Strike'.
	self assertEmpty: (map blastOf: ann at: 2 @ 0)
]

{ #category : 'tests' }
SkBoardMapTest >> testCellsAreCountedFromZero [

	| map |
	map := SkBoardMap battle: battle.
	self assert: (map boardCellOf: 1 @ 1) equals: 0 @ 0.
	self assert: (map battleCellOf: 3 @ 2) equals: 4 @ 3.
	self assert: map extent equals: 4 @ 3
]

{ #category : 'tests' }
SkBoardMapTest >> testChoosingNoSpellGoesBackToTheMoves [

	| map ann |
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	map
		chooseSpell: 'Bolt';
		chooseSpell: nil.
	self assert: map chosenSpell isNil.
	self assertCollection: (map pathsFor: ann) keys hasSameElements: {
			(0 @ 0).
			(0 @ 1).
			(0 @ 2).
			(1 @ 0).
			(1 @ 2) }
]

{ #category : 'tests' }
SkBoardMapTest >> testEachFighterIsAnEntity [

	| map ann bob |
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	bob := map entityNamed: 'Bob'.
	self assert: map entities size equals: 2.
	self assert: ann position equals: 0 @ 0.
	self assert: bob position equals: 2 @ 0.
	self assert: ann badgeText equals: 'Ann 12'.
	self assert: ann color equals: (SkBoardMap namedTeamColors at: #red).
	self assert: bob color equals: (SkBoardMap namedTeamColors at: #blue)
]

{ #category : 'tests' }
SkBoardMapTest >> testEachFighterIsDrawnAsTheFigureOfItsKind [

	| match map dane fen |
	match := SkMatch red: SkTeam hunters blue: SkTeam vanguard on: SkArenaMap field.
	map := SkBoardMap battle: match newBattle.
	dane := map entityNamed: 'Dane'.
	self assert: dane hasSprite.
	self assert: dane sprite shapes identicalTo: (SkArt figureOf: 'Warrior') shapes.
	self assert: dane sprite teamColor equals: (SkBoardMap namedTeamColors at: #blue).
	fen := map entityNamed: 'Fen'.
	self assert: fen sprite shapes identicalTo: (SkArt figureOf: 'Ranger') shapes.
	self assert: fen sprite teamColor equals: (SkBoardMap namedTeamColors at: #red)
]

{ #category : 'tests' }
SkBoardMapTest >> testInFogTheViewerSeesOnlyWhatItsTeamSees [
	"Red sees 2 cells around Ann: Bob, 5 cells away, is not drawn for red, nor picked. Blue sees Bob, not Ann. Without a viewer, or without fog, all is drawn."

	| map names |
	map := SkBoardMap battle: self duelInFog.
	names := [ (map entitiesInDrawOrder collect: [ :each | each name ] as: Array) sort ].
	self assert: names value equals: #( 'Ann' 'Bob' ).
	map viewer: #red.
	self assert: map isFogged.
	self assert: names value equals: #( 'Ann' ).
	self assert: (map showsCell: 3 @ 1).
	self deny: (map showsCell: 4 @ 1).
	self assert: (map entityOccupying: 5 @ 0) isNil.
	self assertEmpty: (map entitiesAt: 5 @ 0).
	self assert: (map showsFighterNamed: 'Ann').
	self deny: (map showsFighterNamed: 'Bob').
	map viewer: #blue.
	self assert: names value equals: #( 'Bob' ).
	map := SkBoardMap battle: battle.
	map viewer: #red.
	self deny: map isFogged.
	self assert: names value equals: #( 'Ann' 'Bob' )
]

{ #category : 'tests' }
SkBoardMapTest >> testNoPathWhenItIsNotTheFightersTurn [

	| map bob |
	map := SkBoardMap battle: battle.
	bob := map entityNamed: 'Bob'.
	self assert: (map pathsFor: bob) keys asArray equals: { bob position }
]

{ #category : 'tests' }
SkBoardMapTest >> testNotesAreKeptByCellUntilCleared [

	| map |
	map := SkBoardMap battle: battle.
	map
		note: 'a' at: 2 @ 2;
		note: 'b' at: 2 @ 2;
		note: 'c' at: 4 @ 3;
		note: 'off' at: 0 @ 1;
		note: 'off' at: 5 @ 1.
	self assert: map notedCells asArray equals: {
			(1 @ 1).
			(3 @ 2) }.
	self assert: (map notesAt: 1 @ 1) asArray equals: #( 'a' 'b' ).
	self assertEmpty: (map notesAt: 0 @ 0).
	map clearNotes.
	self assertEmpty: map notedCells
]

{ #category : 'tests' }
SkBoardMapTest >> testPathsAreTheLegalMoves [
	"The board offers a cell exactly when the battle would accept a move there. With 3 MP, Ann cannot go round the water to 3@3, nor climb the hill at 3@2."

	| map ann paths |
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	paths := map pathsFor: ann.
	map cellsDo: [ :cell |
			cell = ann position ifFalse: [
				self assert: (paths includesKey: cell) equals: (battle isLegal: (SkMove fighter: 'Ann' to: (map battleCellOf: cell))) ] ].
	self assertCollection: paths keys hasSameElements: {
			(0 @ 0).
			(0 @ 1).
			(0 @ 2).
			(1 @ 0).
			(1 @ 2) }
]

{ #category : 'tests' }
SkBoardMapTest >> testPathsForAChosenSpellAreItsLegalCasts [
	"With Bolt chosen, the board offers a cell exactly when the battle would accept Bolt cast there, empty or not. The path holds only the two cells: nothing walks along it."

	| map ann paths |
	map := SkBoardMap battle: battle.
	map chooseSpell: 'Bolt'.
	ann := map entityNamed: 'Ann'.
	paths := map pathsFor: ann.
	map cellsDo: [ :cell |
			cell = ann position ifFalse: [
					self
						assert: (paths includesKey: cell)
						equals: (battle isLegal: (SkCast fighter: 'Ann' spell: 'Bolt' at: (map battleCellOf: cell))) ] ].
	self assert: (paths includesKey: (map entityNamed: 'Bob') position).
	self deny: (paths includesKey: 3 @ 2).
	paths keysAndValuesDo: [ :cell :path |
			cell = ann position ifFalse: [
					self assert: path equals: {
							ann position.
							cell } ] ]
]

{ #category : 'tests' }
SkBoardMapTest >> testPathsGoFromTheFighterOneStepAtATime [

	| map ann |
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	(map pathsFor: ann) keysAndValuesDo: [ :cell :path |
			self assert: path first equals: ann position.
			self assert: path last equals: cell.
			path allButFirst
				with: path allButLast
				do: [ :next :previous | self assert: (next x - previous x) abs + (next y - previous y) abs equals: 1 ] ]
]

{ #category : 'tests' }
SkBoardMapTest >> testRemoveEntityNamed [

	| map |
	map := SkBoardMap battle: battle.
	map removeEntityNamed: 'Bob'.
	self assert: (map entities collect: [ :each | each name ] as: Array) equals: #( 'Ann' )
]

{ #category : 'tests' }
SkBoardMapTest >> testShowHpChangesTheBadge [

	| map |
	map := SkBoardMap battle: battle.
	map showHp: 3 of: 'Bob'.
	self assert: (map entityNamed: 'Bob') badgeText equals: 'Bob 3'
]

{ #category : 'tests' }
SkBoardMapTest >> testTeamsNamedAfterAColourAreDrawnInIt [
	"Blue is met first, yet drawn blue, as the menu calls it. A team with another name takes the next other colour."

	| colors |
	colors := SkBoardMap colorsOfTeams: #( #blue #red ).
	self assert: (colors at: #blue) equals: (SkBoardMap namedTeamColors at: #blue).
	self assert: (colors at: #red) equals: (SkBoardMap namedTeamColors at: #red).
	colors := SkBoardMap colorsOfTeams: #( #ogres #blue ).
	self assert: (colors at: #ogres) equals: SkBoardMap otherTeamColors first.
	self assert: (colors at: #blue) equals: (SkBoardMap namedTeamColors at: #blue)
]

{ #category : 'tests' }
SkBoardMapTest >> testTerrainIsCopied [

	| map |
	map := SkBoardMap battle: battle.
	self assert: (map at: 1 @ 1) equals: #water.
	self assert: (map heightAt: 1 @ 1) equals: 0.
	self assert: (map at: 0 @ 0) equals: #grass.
	self assert: (map heightAt: 0 @ 0) equals: 1.
	self assert: (map at: 2 @ 1) equals: #stone.
	self assert: (map heightAt: 2 @ 1) equals: 3.
	self deny: (map isWalkable: 1 @ 1)
]

{ #category : 'tests' }
SkBoardMapTest >> testTheBoardTakesTheColoursOfItsBiome [

	| terrain board palette |
	terrain := (SkTerrain rows: #( '002' '000' ))
		           biome: #ruins;
		           yourself.
	board := SkBoardElement new.
	board map: (SkBoardMap battle: (SkBattle terrain: terrain fighters: {
					  ((SkFighter named: 'Ann' team: #red)
						   position: 1 @ 1;
						   yourself).
					  ((SkFighter named: 'Bob' team: #blue)
						   position: 1 @ 2;
						   yourself) })).
	palette := SkBiomePalette of: #ruins.
	self assert: board background paint color equals: palette background.
	self assert: (board colorOfTerrain: (board map at: 2 @ 0) at: 0 @ 0) equals: (palette colorOfKind: #stone).
	self assert: (board colorOfTerrain: (board map at: 0 @ 0) at: 0 @ 0) equals: (palette colorOfKind: #grass).
	self deny: (SkBiomePalette of: #volcano) background equals: palette background.
	self assert: (SkBiomePalette of: #moon) background equals: (SkBiomePalette of: #meadow) background
]

{ #category : 'tests' }
SkBoardMapTest >> testTheGroundsOfTheMapAreShown [

	| map |
	map := SkBoardMap battle: (SkBattle terrain: (SkTerrain rows: #( '000' '000' ) grounds: #( 'b..' '..l' )) fighters: {
				        ((SkFighter named: 'Ann' team: #red)
					         position: 2 @ 1;
					         yourself).
				        ((SkFighter named: 'Bob' team: #blue)
					         position: 1 @ 2;
					         yourself) }).
	self assert: (self groundOf: 0 @ 0 on: map) equals: SkGround bush.
	self assert: (self groundOf: 2 @ 1 on: map) equals: SkGround lava.
	self assert: (self groundOf: 1 @ 0 on: map) isNil.
	self assert: map biome equals: #meadow
]

{ #category : 'tests' }
SkBoardMapTest >> testTheTintsTellNothingOfTheEnemiesTheViewerDoesNotSee [
	"Bob stands 2 cells from Ann, out of red's sight of 1. For red, Ann may move to his cell: the battle as red sees it has nobody there. That battle is kept until the battle changes."

	| map ann seen |
	battle := self duelInFogWithBobAt: 3 @ 1 sight: 1.
	map := SkBoardMap battle: battle.
	ann := map entityNamed: 'Ann'.
	self deny: ((map pathsFor: ann) includesKey: 2 @ 0).
	map viewer: #red.
	self assert: ((map pathsFor: ann) includesKey: 2 @ 0).
	self assert: (map accepts: ann at: 2 @ 0).
	seen := map seenBattle.
	self assert: (seen livingFighters collect: [ :each | each name ] as: Array) equals: #( 'Ann' ).
	self assert: map seenBattle identicalTo: seen.
	battle apply: (SkMove fighter: 'Ann' to: 1 @ 2).
	self deny: map seenBattle identicalTo: seen.
	self assert: (map seenBattle fighterNamed: 'Ann') position equals: 1 @ 2
]

{ #category : 'tests' }
SkBoardMapTest >> testWhoArrivesIsMarkedOnItsCell [

	| map cell |
	map := SkBoardMap battle: SkMission theMillHill newBattle.
	self assert: map arrivalLines asArray equals: #( 'Round 3: Rusk, Dob arriving' ).
	map rotation: 1.
	cell := map boardCellOf: 13 @ 3.
	self assert: (map arrivalAt: cell ifFound: [ :each | each fighter name ] ifNone: [ nil ]) equals: 'Rusk'.
	self assert: (map arrivalAt: cell + (1 @ 0) ifFound: [ :each | each fighter name ] ifNone: [ nil ]) equals: nil
]
