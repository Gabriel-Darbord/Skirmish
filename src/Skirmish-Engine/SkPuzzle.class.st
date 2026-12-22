"
I am a puzzle: a position to win in one round, by hand. The player's fighters all play before the enemies, who do nothing, and the enemies win when the round ends. The numbers are those of the arena's kits and spells; only HP may be lower.

I know one solution, the actions of the player's fighters in order. SkPuzzleSolver finds one, for whoever makes a puzzle.

	SkPuzzle all.
	(SkPuzzle named: 'Over the edge') isSolvedBy: SkTacticianAI
"
Class {
	#name : 'SkPuzzle',
	#superclass : 'SkScenario',
	#instVars : [
		'solution'
	],
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'puzzles' }
SkPuzzle class >> againstTheRock [

	<puzzle: 3>
	^ (self
		   named: 'Against the rock'
		   rows: #( '0000000' '0000000' '0000000' '0000000' )
		   grounds: #( '.......' '...k...' '.......' '.......' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Tully'
						    kit: SkKit sapper
						    spells: #( 'Bomb' 'Snare' 'Blast' )
						    initiative: 1
						    at: 2 @ 3).
					   (self
						    enemy: 'Grim'
						    kit: SkKit guardian
						    hp: 12
						    at: 4 @ 3
						    facing: #west) } ])
		  briefing: 'A push that something stops hurts more: 1 for each cell left to go.';
		  solution: {
				  (SkMove fighter: 'Tully' to: 4 @ 4).
				  (SkCast fighter: 'Tully' spell: 'Blast' at: 4 @ 3).
				  (SkCast fighter: 'Tully' spell: 'Blast' at: 4 @ 3) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> backToTheWall [

	<puzzle: 11>
	^ (self
		   named: 'Back to the wall'
		   rows: #( '0000000' '0000000' '0000000' )
		   grounds: #( '.....k.' '.....k.' '.....k.' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Holm'
						    kit: SkKit guardian
						    spells: #( 'Bash' 'Ward' 'Haul' )
						    initiative: 3
						    at: 1 @ 1).
					   (self
						    player: 'Pia'
						    kit: SkKit rogue
						    spells: #( 'Stab' 'Venom' 'Cripple' )
						    initiative: 2
						    at: 3 @ 3).
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Crush' 'Second Wind' )
						    initiative: 1
						    at: 1 @ 3).
					   (self
						    enemy: 'Vesk'
						    kit: SkKit guardian
						    hp: 29
						    at: 5 @ 2
						    facing: #west) } ])
		  briefing: 'Vesk stands where nobody can get behind him.';
		  solution: {
				  (SkMove fighter: 'Holm' to: 2 @ 2).
				  (SkCast fighter: 'Holm' spell: 'Haul' at: 5 @ 2).
				  (SkCast fighter: 'Holm' spell: 'Bash' at: 3 @ 2).
				  (SkMove fighter: 'Pia' to: 5 @ 2).
				  (SkCast fighter: 'Pia' spell: 'Stab' at: 4 @ 2).
				  (SkCast fighter: 'Pia' spell: 'Stab' at: 4 @ 2).
				  (SkMove fighter: 'Odo' to: 3 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 4 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 4 @ 2) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> bringThemTogether [

	<puzzle: 8>
	^ (self
		   named: 'Bring them together'
		   rows: #( '0000000' '0000000' '0000000' '0000000' '0000000' )
		   grounds: #( '..k.k..' '.......' '.......' '.......' '..k.k..' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Holm'
						    kit: SkKit guardian
						    spells: #( 'Bash' 'Ward' 'Haul' )
						    initiative: 2
						    at: 2 @ 2).
					   (self
						    player: 'Isla'
						    kit: SkKit mage
						    spells: #( 'Bolt' 'Fireball' 'Gust' )
						    initiative: 1
						    at: 1 @ 4).
					   (self
						    enemy: 'Grim'
						    kit: SkKit rogue
						    hp: 4
						    at: 4 @ 1
						    facing: #south).
					   (self
						    enemy: 'Hob'
						    kit: SkKit rogue
						    hp: 4
						    at: 4 @ 5
						    facing: #north).
					   (self
						    enemy: 'Rusk'
						    kit: SkKit rogue
						    hp: 4
						    at: 5 @ 3
						    facing: #west) } ])
		  briefing: 'Three enemies, and one Fireball.';
		  solution: {
				  (SkMove fighter: 'Holm' to: 4 @ 2).
				  (SkCast fighter: 'Holm' spell: 'Bash' at: 4 @ 1).
				  (SkCast fighter: 'Holm' spell: 'Haul' at: 4 @ 5).
				  (SkCast fighter: 'Isla' spell: 'Fireball' at: 4 @ 3) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> clearTheLine [

	<puzzle: 9>
	^ (self
		   named: 'Clear the line'
		   rows: #( '000000000' '000000000' '000000000' )
		   grounds: #( 'kkkk.kkkk' '.........' '.....kkkk' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 2
						    at: 3 @ 3).
					   (self
						    player: 'Wyn'
						    kit: SkKit ranger
						    spells: #( 'Arrow' 'Snipe' 'Repel' )
						    initiative: 1
						    at: 1 @ 2).
					   (self
						    enemy: 'Grim'
						    kit: SkKit guardian
						    hp: 24
						    at: 5 @ 2
						    facing: #west).
					   (self
						    enemy: 'Vesk'
						    kit: SkKit mage
						    hp: 5
						    at: 9 @ 2
						    facing: #west) } ])
		  aims: {
				  (SkHoldOutAim team: #blue round: 1).
				  (SkFallAim team: #red fighter: 'Vesk') };
		  briefing: 'Only Vesk matters. Wyn could shoot him, if Grim were not in the way.';
		  solution: {
				  (SkMove fighter: 'Odo' to: 5 @ 3).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 5 @ 2).
				  (SkMove fighter: 'Wyn' to: 2 @ 2).
				  (SkCast fighter: 'Wyn' spell: 'Snipe' at: 9 @ 2) };
		  yourself
]

{ #category : 'finding' }
SkPuzzle class >> declaration [

	^ #puzzle:
]

{ #category : 'building' }
SkPuzzle class >> enemy: aName kit: aKit hp: aNumber at: aCell facing: aDirection [
	"An enemy with aNumber HP left."

	| fighter |
	fighter := aKit fighterNamed: aName team: #blue at: aCell.
	fighter
		loseHp: fighter hp - aNumber;
		facing: aDirection.
	^ fighter
]

{ #category : 'puzzles' }
SkPuzzle class >> fromBehind [

	<puzzle: 2>
	^ (self
		   named: 'From behind'
		   rows: #( '000000' '000000' '000000' )
		   grounds: #( '......' '......' '..k...' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Pia'
						    kit: SkKit rogue
						    spells: #( 'Stab' 'Ambush' 'Shadowstep' )
						    initiative: 1
						    at: 3 @ 1).
					   (self
						    enemy: 'Grim'
						    kit: SkKit warrior
						    hp: 16
						    at: 4 @ 2
						    facing: #west) } ])
		  briefing: 'Grim looks west. Some spells hurt more from the side a fighter turns its back to.';
		  solution: {
				  (SkMove fighter: 'Pia' to: 5 @ 2).
				  (SkCast fighter: 'Pia' spell: 'Stab' at: 4 @ 2).
				  (SkCast fighter: 'Pia' spell: 'Stab' at: 4 @ 2) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> leapOfFaith [

	<puzzle: 4>
	^ (self
		   named: 'Leap of faith'
		   rows: #( '000~0000' '000~0000' '000~0000' '000~0000' )
		   grounds: #( '.....l..' '.....l..' '......l.' '........' )
		   biome: #volcano
		   fighters: [
				   {
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Charge' )
						    initiative: 1
						    at: 1 @ 3).
					   (self
						    enemy: 'Grim'
						    kit: SkKit ranger
						    hp: 12
						    at: 6 @ 3
						    facing: #west) } ])
		  briefing: 'Charge jumps over water, but it is not cheap. Where Odo lands decides the rest.';
		  solution: {
				  (SkMove fighter: 'Odo' to: 3 @ 4).
				  (SkCast fighter: 'Odo' spell: 'Charge' at: 6 @ 4).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 6 @ 3) };
		  yourself
]

{ #category : 'instance creation' }
SkPuzzle class >> named: aString rows: someRows grounds: someGroundRows biome: aBiome fighters: aBlock [
	"A puzzle on that map, with the fighters aBlock answers. The enemies do nothing, and win when the round ends."

	^ (self
		   named: aString
		   terrain: [
				   (SkTerrain rows: someRows grounds: someGroundRows)
					   biome: aBiome;
					   yourself ]
		   cast: [ aBlock value collect: [ :each | each -> SkIdleAI ] ])
		  aims: { (SkHoldOutAim team: #blue round: 1) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> overTheEdge [

	<puzzle: 1>
	^ (self
		   named: 'Over the edge'
		   rows: #( '0000000' '0000000' '0000000' )
		   grounds: #( '.......' '....ll.' '.......' )
		   biome: #volcano
		   fighters: [
				   {
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 1
						    at: 2 @ 1).
					   (self
						    enemy: 'Grim'
						    kit: SkKit warrior
						    hp: 12
						    at: 4 @ 2
						    facing: #west) } ])
		  briefing: 'Odo cannot strike hard enough. Look at what lies behind Grim.';
		  solution: {
				  (SkMove fighter: 'Odo' to: 3 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 4 @ 2) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> overTheLine [

	<puzzle: 10>
	^ (self
		   named: 'Over the line'
		   rows: #( '000000000' '000000000' '000000000' )
		   grounds: #( '....k....' '.........' '....k....' )
		   biome: #meadow
		   fighters: [
				   {
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 3
						    at: 1 @ 1).
					   (self
						    player: 'Ivy'
						    kit: SkKit druid
						    spells: #( 'Thorns' 'Bramble' 'Quicken' )
						    initiative: 2
						    at: 2 @ 3).
					   (self
						    player: 'Nessa'
						    kit: SkKit cleric
						    spells: #( 'Mend' 'Smite' 'Rescue' )
						    initiative: 1
						    at: 2 @ 2).
					   (self
						    enemy: 'Grim'
						    kit: SkKit guardian
						    hp: 24
						    at: 6 @ 1
						    facing: #west) } ])
		  aims: {
				  (SkHoldOutAim team: #blue round: 1).
				  (SkReachAim
					   team: #red
					   fighter: 'Nessa'
					   cells: { (9 @ 2) }
					   place: 'the gate') };
		  briefing: 'Nessa carries the lamp. The gate is 7 steps away, and she walks 3.';
		  solution: {
				  (SkMove fighter: 'Odo' to: 1 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 2 @ 2).
				  (SkCast fighter: 'Ivy' spell: 'Quicken' at: 4 @ 2).
				  (SkMove fighter: 'Nessa' to: 9 @ 2) };
		  yourself
]

{ #category : 'building' }
SkPuzzle class >> player: aName kit: aKit spells: someSpellNames initiative: aNumber at: aCell [
	"A fighter of the player: aKit with three of its spells and no attribute. It plays before the enemies, those of the higher initiative first."

	^ (aKit
		   fighterNamed: aName
		   team: #red
		   at: aCell
		   build: (SkBuild spells: someSpellNames attributes: #(  )))
		  initiative: 20 + aNumber;
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> reelItIn [

	<puzzle: 6>
	^ (self
		   named: 'Reel it in'
		   rows: #( '00000000' '00000000' '00000000' )
		   grounds: #( '....ll..' '....ll..' '....ll..' )
		   biome: #volcano
		   fighters: [
				   {
					   (self
						    player: 'Wyn'
						    kit: SkKit ranger
						    spells: #( 'Arrow' 'Hook' 'Repel' )
						    initiative: 2
						    at: 1 @ 2).
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 1
						    at: 2 @ 3).
					   (self
						    enemy: 'Grim'
						    kit: SkKit guardian
						    hp: 30
						    at: 7 @ 2
						    facing: #west) } ])
		  briefing: 'Odo cannot cross the lava. Someone else can.';
		  solution: {
				  (SkMove fighter: 'Wyn' to: 3 @ 2).
				  (SkCast fighter: 'Wyn' spell: 'Arrow' at: 7 @ 2).
				  (SkCast fighter: 'Wyn' spell: 'Hook' at: 7 @ 2).
				  (SkMove fighter: 'Odo' to: 5 @ 3).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 5 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 5 @ 2).
				  (SkEndTurn fighter: 'Odo') };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> setTheTable [

	<puzzle: 7>
	^ (self
		   named: 'Set the table'
		   rows: #( '0000000' '0000000' '0000000' )
		   grounds: #( '.......' '.......' '.......' )
		   biome: #marsh
		   fighters: [
				   {
					   (self
						    player: 'Tully'
						    kit: SkKit sapper
						    spells: #( 'Bomb' 'Snare' 'Acid' )
						    initiative: 2
						    at: 3 @ 1).
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 1
						    at: 1 @ 2).
					   (self
						    enemy: 'Grim'
						    kit: SkKit guardian
						    hp: 16
						    at: 4 @ 2
						    facing: #west) } ])
		  briefing: 'A trap hurts whoever enters it, and stops them there. Nobody said they must walk in.';
		  solution: {
				  (SkMove fighter: 'Tully' to: 4 @ 1).
				  (SkCast fighter: 'Tully' spell: 'Snare' at: 5 @ 2).
				  (SkCast fighter: 'Tully' spell: 'Snare' at: 6 @ 2).
				  (SkMove fighter: 'Odo' to: 3 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 4 @ 2).
				  (SkMove fighter: 'Odo' to: 4 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 5 @ 2) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> theLedge [

	<puzzle: 13>
	^ (self
		   named: 'The ledge'
		   rows: #( '00000000' '00040000' '00240000' '00000000' '00000000' )
		   grounds: #( '........' '...p....' '.p......' '...p....' '........' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Isla'
						    kit: SkKit mage
						    spells: #( 'Bolt' 'Gust' 'Blink' )
						    initiative: 2
						    at: 6 @ 5).
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Crush' 'Shove' )
						    initiative: 1
						    at: 7 @ 2).
					   (self
						    enemy: 'Rusk'
						    kit: SkKit guardian
						    hp: 17
						    at: 4 @ 3
						    facing: #east) } ])
		  briefing: 'Nobody walks up a cliff, but Blink climbs two levels.';
		  solution: {
				  (SkMove fighter: 'Isla' to: 3 @ 5).
				  (SkCast fighter: 'Isla' spell: 'Blink' at: 3 @ 3).
				  (SkCast fighter: 'Isla' spell: 'Gust' at: 4 @ 3).
				  (SkEndTurn fighter: 'Isla').
				  (SkMove fighter: 'Odo' to: 5 @ 2).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 5 @ 3).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 5 @ 3) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> theLongWayDown [

	<puzzle: 12>
	^ (self
		   named: 'The long way down'
		   rows: #( '3333000' '3333000' '3333000' '1111000' '0000000' )
		   grounds: #( '.......' '.......' '.......' '.......' '.......' )
		   biome: #ruins
		   fighters: [
				   {
					   (self
						    player: 'Odo'
						    kit: SkKit warrior
						    spells: #( 'Strike' 'Shove' 'Crush' )
						    initiative: 1
						    at: 4 @ 1).
					   (self
						    enemy: 'Grim'
						    kit: SkKit warrior
						    hp: 11
						    at: 4 @ 3
						    facing: #north) } ])
		  briefing: 'Whoever is pushed off a cliff falls. One level down is a step; each level more costs 2 HP.';
		  solution: {
				  (SkMove fighter: 'Odo' to: 3 @ 3).
				  (SkCast fighter: 'Odo' spell: 'Strike' at: 4 @ 3).
				  (SkCast fighter: 'Odo' spell: 'Shove' at: 4 @ 3) };
		  yourself
]

{ #category : 'puzzles' }
SkPuzzle class >> threeGusts [

	<puzzle: 5>
	^ (self
		   named: 'Three gusts'
		   rows: #( '0000000' '0000000' '0000000' '0000000' '0000000' )
		   grounds: #( '.....l.' '......l' '.......' '.l...l.' '...l...' )
		   biome: #volcano
		   fighters: [
				   {
					   (self
						    player: 'Isla'
						    kit: SkKit mage
						    spells: #( 'Bolt' 'Gust' 'Blink' )
						    initiative: 1
						    at: 2 @ 2).
					   (self
						    enemy: 'Grim'
						    kit: SkKit rogue
						    hp: 6
						    at: 5 @ 1
						    facing: #west).
					   (self
						    enemy: 'Hob'
						    kit: SkKit rogue
						    hp: 6
						    at: 6 @ 2
						    facing: #west).
					   (self
						    enemy: 'Rusk'
						    kit: SkKit rogue
						    hp: 6
						    at: 4 @ 4
						    facing: #north) } ])
		  briefing: 'Three enemies stand by the lava. A gust pushes along a row or a column.';
		  solution: {
				  (SkMove fighter: 'Isla' to: 3 @ 2).
				  (SkCast fighter: 'Isla' spell: 'Gust' at: 6 @ 2).
				  (SkMove fighter: 'Isla' to: 4 @ 1).
				  (SkCast fighter: 'Isla' spell: 'Gust' at: 5 @ 1).
				  (SkCast fighter: 'Isla' spell: 'Gust' at: 4 @ 4) };
		  yourself
]

{ #category : 'testing' }
SkPuzzle >> isSolvedBy: anAIClass [
	"Whether my fighters win when anAIClass plays each of them."

	^ (self run: (self startingAIs collect: [ :each | TacAIController ai: anAIClass ])) isComplete
]

{ #category : 'initialization' }
SkPuzzle >> setName: aString terrain: aTerrainBlock cast: aCastBlock [

	super setName: aString terrain: aTerrainBlock cast: aCastBlock.
	solution := #(  )
]

{ #category : 'accessing' }
SkPuzzle >> solution [
	"The actions of one way to win, in order. The end of a fighter's turn goes without saying when the next one acts."

	^ solution
]

{ #category : 'initialization' }
SkPuzzle >> solution: someActions [

	solution := someActions asArray
]

{ #category : 'battles' }
SkPuzzle >> solutionReplay [
	"My battle played as my solution says, to its end (see TacReplay)."

	^ self replayWithAIs: self startingAIs of: self turnsOfSolution
]

{ #category : 'private' }
SkPuzzle >> turnsOfSolution [
	"My solution as a record: for each turn, the fighter's name and the messages of its turn."

	| turns |
	turns := OrderedCollection new.
	solution do: [ :each |
			(turns isNotEmpty and: [ turns last key = each fighterName ]) ifFalse: [ turns add: each fighterName -> OrderedCollection new ].
			turns last value add: each ].
	turns allButLastDo: [ :each | each value add: (SkEndTurn fighter: each key) ].
	^ turns
		  collect: [ :each | each key -> (each value collect: [ :action | Message selector: #apply: argument: action ] as: Array) ]
		  as: Array
]
