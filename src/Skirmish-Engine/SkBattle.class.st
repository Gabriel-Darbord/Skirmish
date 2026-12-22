"
I am a battle of Skirmish, a TacBattle with its rules: a terrain, two teams of fighters, whose turn it is, and the log of every event.

apply: is the only way to change me. It checks the action, applies it and answers the events that happened. An illegal action changes nothing and answers a TacRejected with the reason; rejections stay out of my log. The same start and the same actions give the same events.

Outside apply:, I am read-only, and so are my fighters, their spells and positions, my terrain and my events: code that tries to change them gets a ModificationForbidden.

The turn order sorts the fighters by initiative, highest first, and changes only when fighters arrive. When its turn starts, a fighter gets all its AP and MP back. A turn ends with SkEndTurn, or by itself after 20 actions. A team with no fighter alive loses. Fighters may join me later (SkArrival): they come as their round starts, and a team is not beaten while one is still to come. I may also have aims (SkAim), which end me when they are met: a fighter falls, reaches a place, or a round ends. From round 12 on, later on a large map, fighters tire: each loses more HP every round, so no fight lasts for ever.

A spell with an area hits every living fighter in it, in turn order (`fightersHitBy:at:`). I look for a winner once all are hit: a blast that leaves nobody alive is a draw. A spell may push or pull the fighter it hits, or make its caster leap. A cliff, 2 height levels or more, stops a push as a wall does; pushed off one, a fighter falls, and it hurts. A leap climbs 2 levels at most.

Each fighter has a controller, a person's at first. control:with: switches it, during the fight too; it changes no rule. play lets the fighters played by AIs act until a person's turn comes or the battle ends. See my class-side examples for whole fights without a window.
"
Class {
	#name : 'SkBattle',
	#superclass : 'TacBattle',
	#instVars : [
		'terrain',
		'fighters',
		'turnOrder',
		'turnIndex',
		'round',
		'actionsThisTurn',
		'winner',
		'isOver',
		'marks',
		'beaconHolders',
		'points',
		'teams',
		'unseenTeams',
		'aims',
		'arrivals'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'examples' }
SkBattle class >> exampleFight [
	"A whole fight of sample AIs, without a window. Its event log goes to the Transcript, and is answered."

	<example>
	| battle |
	battle := self exampleStart.
	battle play.
	Transcript
		show: battle logString;
		cr.
	^ battle logString
]

{ #category : 'examples' }
SkBattle class >> exampleStart [
	"Two teams of two on a small map with a hill and a pond, each fighter played by a sample AI."

	^ self exampleWith: #(  )
]

{ #category : 'examples' }
SkBattle class >> exampleWith: moreFighters [
	"Two teams of two on a small map with a hill and a pond, and moreFighters. Each fighter plays the sample AI for its first spell: SkHealerAI for a healing spell, SkMageAI for one with an area, else SkBruteAI."

	| strike bolt battle |
	strike := SkSpell
		          named: 'Strike'
		          cost: 3
		          range: 1
		          to: 1
		          damage: 5.
	bolt := SkSpell
		        named: 'Bolt'
		        cost: 4
		        range: 1
		        to: 3
		        damage: 3.
	battle := self terrain: (SkTerrain rows: #( '000000' '001100' '0~1210' '0~0100' '000000' )) fighters: {
			          ((SkFighter named: 'Ann' team: #red)
				           maxHp: 14;
				           initiative: 12;
				           position: 1 @ 1;
				           addSpell: strike;
				           yourself).
			          ((SkFighter named: 'Ben' team: #red)
				           maxHp: 10;
				           initiative: 8;
				           position: 1 @ 5;
				           addSpell: bolt;
				           yourself).
			          ((SkFighter named: 'Cid' team: #blue)
				           maxHp: 14;
				           initiative: 10;
				           position: 6 @ 1;
				           addSpell: strike;
				           yourself).
			          ((SkFighter named: 'Dee' team: #blue)
				           maxHp: 10;
				           initiative: 6;
				           position: 6 @ 5;
				           addSpell: bolt;
				           yourself) } , moreFighters.
	battle fighters do: [ :each | battle control: each name with: (TacAIController ai: (self sampleAIFor: each spells first)) ].
	^ battle
]

{ #category : 'examples' }
SkBattle class >> exampleWithHealer [
	"The battle of exampleStart, with a healer on each side who plays SkHealerAI."

	| mend |
	mend := SkSpell
		        named: 'Mend'
		        cost: 3
		        range: 0
		        to: 3
		        heal: 3.
	^ self exampleWith: {
			  ((SkFighter named: 'Eve' team: #red)
				   maxHp: 8;
				   initiative: 9;
				   position: 1 @ 3;
				   addSpell: mend;
				   yourself).
			  ((SkFighter named: 'Fay' team: #blue)
				   maxHp: 8;
				   initiative: 7;
				   position: 6 @ 3;
				   addSpell: mend;
				   yourself) }
]

{ #category : 'examples' }
SkBattle class >> exampleWithMages [
	"The battle of exampleStart, with a mage on each side who casts Fireball, an area spell, and plays SkMageAI."

	| fireball |
	fireball := (SkSpell
		             named: 'Fireball'
		             cost: 4
		             range: 2
		             to: 4
		             damage: 3) withArea: 1.
	^ self exampleWith: {
			  ((SkFighter named: 'Gil' team: #red)
				   maxHp: 8;
				   initiative: 11;
				   position: 1 @ 2;
				   addSpell: fireball;
				   yourself).
			  ((SkFighter named: 'Hal' team: #blue)
				   maxHp: 8;
				   initiative: 9;
				   position: 6 @ 4;
				   addSpell: fireball;
				   yourself) }
]

{ #category : 'rules' }
SkBattle class >> firstRoundOfExhaustion [
	"From this round on, fighters lose HP as their turns start, on a map of 9 cells or less. A larger map gives them longer: ask the battle."

	^ 12
]

{ #category : 'rules' }
SkBattle class >> maxActionsPerTurn [
	"A turn ends by itself after this many actions."

	^ 20
]

{ #category : 'rules' }
SkBattle class >> pointsToWin [
	"On a map with beacons, the first team with this many points wins."

	^ 10
]

{ #category : 'examples' }
SkBattle class >> sampleAIFor: aSpell [
	"The sample AI for a fighter whose main spell is aSpell."

	aSpell isHealing ifTrue: [ ^ SkHealerAI ].
	aSpell area > 0 ifTrue: [ ^ SkMageAI ].
	^ SkBruteAI
]

{ #category : 'instance creation' }
SkBattle class >> terrain: aTerrain fighters: aCollection [
	"Check the start and start the first turn. A team wins when it is the last one standing."

	^ self terrain: aTerrain fighters: aCollection aims: #(  )
]

{ #category : 'instance creation' }
SkBattle class >> terrain: aTerrain fighters: aCollection aims: someAims [
	"As terrain:fighters:, with other ways to win: someAims, SkAims."

	^ self
		  terrain: aTerrain
		  fighters: aCollection
		  aims: someAims
		  arrivals: #(  )
]

{ #category : 'instance creation' }
SkBattle class >> terrain: aTerrain fighters: aCollection aims: someAims arrivals: someArrivals [
	"As terrain:fighters:aims:, with fighters who join later: someArrivals, SkArrivals."

	^ self new
		  setTerrain: aTerrain
		  fighters: aCollection
		  aims: someAims
		  arrivals: someArrivals
]

{ #category : 'applying' }
SkBattle >> absorb: aNumber by: aFighter [
	"Let aFighter's shield absorb what it can of aNumber damage. Answer how much."

	| shield absorbed |
	shield := aFighter statusOf: #shield ifNone: [ ^ 0 ].
	absorbed := aNumber min: shield amount.
	absorbed = 0 ifTrue: [ ^ 0 ].
	aFighter give: (shield withAmount: shield amount - absorbed).
	self record: (SkAbsorbed fighter: aFighter amount: absorbed left: shield amount - absorbed).
	absorbed = shield amount ifTrue: [ self end: #shield of: aFighter ].
	^ absorbed
]

{ #category : 'applying' }
SkBattle >> actOnTurnStart: aFighter [
	"Exhaustion, then its poison, then its regen, then the ground of its cell act on aFighter, whose turn starts. A fighter who dies of it ends its turn."

	self exhaust: aFighter.
	#( #poison #regen ) do: [ :kind |
			| amount |
			amount := aFighter amountOf: kind.
			(amount > 0 and: [ aFighter isAlive ]) ifTrue: [
					self record: (SkStatusActs fighter: aFighter kind: kind).
					kind = #poison
						ifTrue: [ self damage: aFighter by: amount ]
						ifFalse: [ self heal: aFighter by: amount ] ] ].
	aFighter isAlive ifTrue: [ self touchGroundUnder: aFighter ].
	aFighter isAlive ifTrue: [ ^ self ].
	self checkVictory.
	isOver ifFalse: [ self endTurn ]
]

{ #category : 'AI hooks' }
SkBattle >> actionClassesForAIs [

	^ {
		  SkCast.
		  SkMove.
		  SkEndTurn }
]

{ #category : 'accessing' }
SkBattle >> actionsThisTurn [

	^ actionsThisTurn
]

{ #category : 'private' }
SkBattle >> afterActionOf: aFighter [
	"Look for a winner; end the turn of a fighter who died of its own action; else count the action."

	self checkVictory.
	isOver ifTrue: [ ^ self ].
	aFighter isAlive ifFalse: [ ^ self endTurn ].
	self countAction
]

{ #category : 'accessing' }
SkBattle >> aims [
	"The ways to win besides being the last team standing."

	^ aims
]

{ #category : 'accessing' }
SkBattle >> allFighters [
	"The fighters on the board, dead ones included, then those still to come."

	^ fighters , (arrivals collect: [ :each | each fighter ])
]

{ #category : 'accessing' }
SkBattle >> alliesOf: aFighter [
	"The living fighters of its team, itself included, in turn order."

	^ turnOrder select: [ :each | each isAlive and: [ (each isEnemyOf: aFighter) not ] ]
]

{ #category : 'applying' }
SkBattle >> applyCast: aCast [
	"The spell hits every living fighter in its area, in turn order, and gives its status to each one alive. The caster's might and weakness count as the spell is cast, before any of it gives a status. Then the caster leaps, or the fighter on the target cell is pushed or pulled, and the spell lays its ground. The battle looks for a winner once all is done, so that the order of the hits decides nothing."

	| fighter spell facing cell bonus |
	fighter := self fighterNamed: aCast fighterName.
	spell := self spellOf: aCast.
	cell := aCast cell x @ aCast cell y.
	facing := SkTerrain facingFrom: fighter position toward: cell ifSame: [ fighter facing ].
	bonus := (fighter amountOf: #might) - (fighter amountOf: #weak).
	fighter spend: spell facing: facing.
	self record: (SkSpellCast
			 fighter: fighter
			 spell: spell name
			 at: cell
			 facing: facing).
	(self fightersHitBy: spell at: cell) do: [ :each |
			self
				hit: each
				with: spell
				by: fighter
				bonus: bonus ].
	spell isLeap ifTrue: [ self leap: fighter to: cell ].
	spell push = 0 ifFalse: [
			self
				fighterAt: cell
				ifFound: [ :target | target == fighter ifFalse: [ self move: target with: spell from: fighter position ] ]
				ifNone: [ ] ].
	spell laysGround ifTrue: [
			self
				lay: spell ground
				around: cell
				with: spell
				by: fighter team ].
	self afterActionOf: fighter
]

{ #category : 'applying' }
SkBattle >> applyEndTurn: anEndTurn [

	self endTurn
]

{ #category : 'applying' }
SkBattle >> applyMove: aMove [
	"Walk cell by cell. A ground may hurt the fighter or stop the walk on the cell it enters."

	| fighter |
	fighter := self fighterNamed: aMove fighterName.
	(self pathOf: aMove) do: [ :cell |
			| from facing |
			from := fighter position.
			facing := SkTerrain facingFrom: from toward: cell ifSame: [ fighter facing ].
			fighter stepTo: cell facing: facing.
			self record: (SkMoved
					 fighter: fighter
					 from: from
					 to: cell
					 facing: facing).
			(self enter: fighter at: cell) ifFalse: [ ^ self afterActionOf: fighter ] ].
	self afterActionOf: fighter
]

{ #category : 'accessing' }
SkBattle >> arrivals [
	"The fighters still to come (see SkArrival), in the order they were given."

	^ arrivals
]

{ #category : 'beacons' }
SkBattle >> beacons [
	"The cells of the beacons, in the order the map gives them."

	^ terrain beacons
]

{ #category : 'testing' }
SkBattle >> blocksSightAt: aCell [

	^ ((self groundAt: aCell) ifNil: [ ^ false ]) blocksSight
]

{ #category : 'applying' }
SkBattle >> bring: anArrival to: aCell [
	"The fighter of anArrival joins the battle on aCell, facing its enemies, and takes its place in the turn order."

	| fighter |
	fighter := anArrival fighter.
	fighter placeAt: aCell.
	arrivals := arrivals copyWithout: anArrival.
	fighters := fighters copyWith: fighter.
	turnOrder := self initiativeOrder.
	self faceEnemies: fighter.
	{
		arrivals.
		fighters.
		turnOrder } do: [ :each | each beReadOnlyObject ].
	self record: (SkArrived fighter: fighter cell: aCell)
]

{ #category : 'applying' }
SkBattle >> bringArrivals [
	"A round starts: bring the fighters due in it, and the next ones of a team with nobody left on the board. One that finds no free cell comes a round later."

	self dueArrivals do: [ :each |
			self
				nearestFreeCellTo: each cell
				for: each team
				ifFound: [ :cell | self bring: each to: cell ]
				ifNone: [ ] ]
]

{ #category : 'testing' }
SkBattle >> can: aFighter reach: aCell with: aSpell [
	"Whether aSpell, cast by aFighter from where it stands, reaches aCell: in range, and in sight. AP are not counted."

	^ (aSpell reachesDistance: (terrain distanceFrom: aFighter position to: aCell)) and: [
		  self hasLineOfSightFrom: aFighter position to: aCell ]
]

{ #category : 'testing' }
SkBattle >> canLandOn: aCell [
	"Whether a fighter could be put on aCell: one can stand there, and nobody does."

	^ (self isWalkable: aCell) and: [ (self isTaken: aCell) not ]
]

{ #category : 'testing' }
SkBattle >> canLay: aGround at: aCell [
	"Whether a spell may lay aGround on aCell: one can stand there and no ground covers it. A wall or a trap also needs nobody there."

	^ (terrain includes: aCell) and: [
			  (self isWalkable: aCell) and: [
				  (self groundAt: aCell) isNil and: [ (aGround isWalkable and: [ aGround stopsMoves not ]) or: [ (self isTaken: aCell) not ] ] ] ]
]

{ #category : 'testing' }
SkBattle >> canPushFrom: aCell to: anotherCell [
	"Whether a push or a pull may take a fighter from aCell to its neighbour anotherCell: it can land there, and it is no cliff to climb."

	^ (self canLandOn: anotherCell) and: [ (terrain climbFrom: aCell to: anotherCell) <= 1 ]
]

{ #category : 'spells' }
SkBattle >> cellsHitBy: aSpell at: aCell [
	"The cells of the map a cast of aSpell at aCell would hit, in reading order."

	| cells |
	cells := OrderedCollection new.
	terrain cellsDo: [ :each | (aSpell hits: each around: aCell in: terrain) ifTrue: [ cells add: each ] ].
	^ cells asArray
]

{ #category : 'spells' }
SkBattle >> cellsInRangeOf: aSpell from: aFighter [
	"The cells of the map within the range of aSpell, cast by aFighter from where it stands, in reading order. The battle may refuse a cast at some of them: out of sight, or where nobody can land."

	| cells |
	cells := OrderedCollection new.
	terrain cellsDo: [ :each |
		(aSpell reachesDistance: (terrain distanceFrom: aFighter position to: each)) ifTrue: [ cells add: each ] ].
	^ cells asArray
]

{ #category : 'sight' }
SkBattle >> cellsSeenBy: aTeam [
	"The cells aTeam sees: all of them without fog. In fog, those within the terrain's sight of one of its living fighters whose line from it is clear of higher cells and of grounds that block sight. Fighters do not block it."

	^ terrain
		  cellsSeenFrom: (self livingFighters select: [ :each | each team = aTeam ] thenCollect: [ :each | each position ])
		  blockedBy: [ :cell | self blocksSightAt: cell ]
]

{ #category : 'paths' }
SkBattle >> cellsWithin: maxSteps stepsOf: aCell [
	"The cells that a walk of maxSteps steps or fewer from aCell reaches, aCell left out. Living fighters and walls block the way; a walk may end on a harmful cell, never cross one."

	^ terrain cellsWithin: maxSteps of: aCell stepsFrom: (self walkingStepsFrom: aCell)
]

{ #category : 'applying' }
SkBattle >> changeMpOf: aFighter with: aStatus after: anAmount [
	"aFighter got aStatus on its own turn, in place of one of anAmount, 0 for none. A rooted fighter has no MP; haste and slow change its MP by what they add to the old one."

	(aFighter has: #rooted) ifTrue: [ ^ aFighter gainMp: aFighter mp negated ].
	aStatus kind = #haste ifTrue: [ aFighter gainMp: aStatus amount - anAmount ].
	aStatus kind = #slow ifTrue: [ aFighter gainMp: anAmount - aStatus amount ]
]

{ #category : 'checking' }
SkBattle >> checkCast: aCast [

	| fighter spell |
	fighter := self checkTurnOf: aCast fighterName.
	spell := self spellOf: aCast.
	fighter ap < spell cost ifTrue: [ self refuse: 'not enough AP' ].
	(terrain includes: aCast cell) ifFalse: [ self refuse: 'the cell is outside the map' ].
	(spell reachesDistance: (terrain distanceFrom: fighter position to: aCast cell)) ifFalse: [
		self refuse: 'the cell is out of range' ].
	(self hasLineOfSightFrom: fighter position to: aCast cell) ifFalse: [ self refuse: 'the line of sight is blocked' ].
	spell isLeap ifTrue: [ self checkLandingOf: fighter at: aCast cell ].
	(spell laysGround and: [ spell area = 0 and: [ (self canLay: spell ground at: aCast cell) not ] ]) ifTrue: [
		self refuse: ('a {1} cannot be laid there' format: { spell ground name }) ]
]

{ #category : 'checking' }
SkBattle >> checkEndTurn: anEndTurn [

	self checkTurnOf: anEndTurn fighterName
]

{ #category : 'checking' }
SkBattle >> checkLandingOf: aFighter at: aCell [
	"A leap lands on a free cell, 2 height levels above its start at most. It comes down from any height."

	(self canLandOn: aCell) ifFalse: [ self refuse: 'nobody can land there' ].
	(terrain climbFrom: aFighter position to: aCell) > 2 ifTrue: [ self refuse: 'the cell is too high to leap to' ]
]

{ #category : 'checking' }
SkBattle >> checkMove: aMove [

	| fighter destination |
	fighter := self checkTurnOf: aMove fighterName.
	destination := aMove destination.
	(terrain includes: destination) ifFalse: [ self refuse: 'the cell is outside the map' ].
	destination = fighter position ifTrue: [ self refuse: 'the fighter is already there' ].
	(terrain isWaterAt: destination) ifTrue: [ self refuse: 'the cell is water' ].
	(self isWalkable: destination) ifFalse: [ self refuse: ('a {1} stands there' format: { (self groundAt: destination) name }) ].
	(self isTaken: destination) ifTrue: [ self refuse: 'another fighter stands there' ].
	self pathOf: aMove
]

{ #category : 'initialization' }
SkBattle >> checkStart [
	"Those still to come are checked too: they need a cell of their own only once they come."

	| all |
	all := self allFighters.
	(fighters collect: [ :each | each team ] as: Set) size = 2 ifFalse: [ self error: 'A battle needs two teams' ].
	(all collect: [ :each | each name ] as: Set) size = all size ifFalse: [ self error: 'Two fighters have the same name' ].
	(fighters collect: [ :each | each position ] as: Set) size = fighters size ifFalse: [
		self error: 'Two fighters stand on the same cell' ].
	all do: [ :each |
			each isReadOnlyObject ifTrue: [ self error: ('{1} is already in a battle' format: { each name }) ].
			each isAlive ifFalse: [ self error: ('{1} has no HP' format: { each name }) ].
			(terrain isWalkable: each position) ifFalse: [ self error: ('{1} stands outside the map or on water' format: { each name }) ] ].
	arrivals do: [ :each |
			each round > 1 ifFalse: [ self error: ('{1} arrives in round 2 or later' format: { each fighter name }) ].
			(fighters anySatisfy: [ :one | one team = each team ]) ifFalse: [
				self error: ('{1} arrives for a team that does not fight' format: { each fighter name }) ] ]
]

{ #category : 'checking' }
SkBattle >> checkTurnOf: aName [
	"Answer the fighter named aName if it may act now."

	| fighter |
	isOver ifTrue: [ self refuse: 'the battle is over' ].
	fighter := self fighterNamed: aName ifNone: [ self refuse: ('no fighter is named {1}' format: { aName }) ].
	fighter == self currentFighter ifFalse: [ self refuse: ('it is not {1}''s turn' format: { aName }) ].
	^ fighter
]

{ #category : 'private' }
SkBattle >> checkVictory [
	"End the battle when a single team is left, or nobody, or when an aim is met. A team is left while one of its fighters lives or is still to come. A team whose living fighters this copy leaves out is still there: an AI in fog wins nothing by losing sight of its enemies."

	| left met |
	left := self livingFighters collect: [ :each | each team ] as: Set.
	left addAll: unseenTeams.
	arrivals do: [ :each | left add: each team ].
	left ifEmpty: [ ^ self endWith: (SkBattleEnded drawInRound: round) ].
	met := aims select: [ :each | (left includes: each team) and: [ each isMetIn: self ] ].
	left size = 1 ifTrue: [ met ifEmpty: [ ^ self endWith: (SkBattleEnded winner: left anyOne round: round) ] ].
	self endOnAims: met
]

{ #category : 'AI hooks' }
SkBattle >> copyForAIOf: aName [
	"The copy the AI of the fighter named aName reads: the battle as its team sees it (see copySeenBy:)."

	^ self copySeenBy: (self fighterNamed: aName) team
]

{ #category : 'sight' }
SkBattle >> copySeenBy: aTeam [
	"A copy of me as aTeam sees it: all of me without fog. In fog, the living enemies it does not see are left out, and those still to come."

	| seen |
	terrain hasFog ifFalse: [ ^ self copy ].
	seen := self cellsSeenBy: aTeam.
	^ self shallowCopy postCopyLeavingOut: (self livingFighters
			   select: [ :each | each team ~= aTeam and: [ (seen includes: each position) not ] ]
			   thenCollect: [ :each | each name ]) arrivalsOf: { aTeam }
]

{ #category : 'private' }
SkBattle >> countAction [

	actionsThisTurn := actionsThisTurn + 1.
	actionsThisTurn >= self class maxActionsPerTurn ifTrue: [ self endTurn ]
]

{ #category : 'private' }
SkBattle >> countDownMarks [

	marks copy do: [ :each |
			each rounds <= 1
				ifTrue: [
						marks remove: each.
						self record: (SkGroundGone mark: each) ]
				ifFalse: [ marks at: (marks indexOf: each) put: (each withRounds: each rounds - 1) ] ]
]

{ #category : 'private' }
SkBattle >> countDownStatusesOf: aFighter [
	"A turn of aFighter is over: each of its statuses lasts one turn less, and those with none left end."

	aFighter statuses do: [ :each |
			each turns <= 1
				ifTrue: [ self end: each kind of: aFighter ]
				ifFalse: [ aFighter give: (each withTurns: each turns - 1) ] ]
]

{ #category : 'applying' }
SkBattle >> crash: aFighter by: aNumber [
	"A push of aFighter stopped aNumber cells short: it hurts."

	| crash |
	aNumber = 0 ifTrue: [ ^ self ].
	crash := SkCrashed fighter: aFighter cells: aNumber.
	self record: crash.
	self damage: aFighter by: crash damage
]

{ #category : 'accessing' }
SkBattle >> currentFighter [

	^ turnOrder at: turnIndex
]

{ #category : 'accessing' }
SkBattle >> currentUnit [

	^ self currentFighter
]

{ #category : 'applying' }
SkBattle >> damage: aFighter by: aNumber [
	"aFighter's shield absorbs what it can, then aFighter loses HP. A hit of no damage does nothing."

	| absorbed |
	aNumber = 0 ifTrue: [ ^ self ].
	absorbed := self absorb: aNumber by: aFighter.
	absorbed = aNumber ifTrue: [ ^ self ].
	self wound: aFighter by: aNumber - absorbed
]

{ #category : 'spells' }
SkBattle >> damageOf: aSpell by: aCaster bonus: aNumber on: aTarget [
	"The damage aSpell deals: aNumber more, the caster's might less its weakness, and more from behind its target; never below 0."

	| damage |
	damage := aSpell damage + aNumber.
	(aSpell backstab > 0 and: [ self is: aCaster behind: aTarget ]) ifTrue: [ damage := damage + aSpell backstab ].
	^ damage max: 0
]

{ #category : 'paths' }
SkBattle >> destinationsOf: aFighter [
	"The cells aFighter may move to now, in reading order: row by row from the top, each row from the left. Empty when it may not act now."

	| reached destinations |
	(self mayAct: aFighter) ifFalse: [ ^ OrderedCollection new ].
	reached := self cellsWithin: aFighter mp stepsOf: aFighter position.
	destinations := OrderedCollection new.
	terrain cellsDo: [ :cell | (reached includes: cell) ifTrue: [ destinations add: cell ] ].
	^ destinations
]

{ #category : 'private' }
SkBattle >> dueArrivals [
	"Those of this round or of one before, and the next round's worth of a team with nobody left on the board."

	^ arrivals select: [ :each |
			  each round <= round or: [
					  (self livingFighters noneSatisfy: [ :one | one team = each team ]) and: [
						  arrivals allSatisfy: [ :other | other team ~= each team or: [ other round >= each round ] ] ] ] ]
]

{ #category : 'applying' }
SkBattle >> end: aKind of: aFighter [

	aFighter drop: aKind.
	self record: (SkStatusEnded fighter: aFighter kind: aKind)
]

{ #category : 'private' }
SkBattle >> endOnAims: someAims [
	"someAims are met: end the battle. Their team wins, or it is a draw when both teams have one. Without any, the battle goes on."

	| winners |
	winners := someAims collect: [ :each | each team ] as: Set.
	winners ifEmpty: [ ^ self ].
	self endWith: (winners size = 1
			 ifTrue: [ SkBattleEnded winner: winners anyOne round: round because: someAims first outcome ]
			 ifFalse: [ SkBattleEnded drawInRound: round ])
]

{ #category : 'private' }
SkBattle >> endOnPoints [
	"End the battle: the team with the most points wins, or it is a draw when the best are even."

	| best leaders |
	best := self teams inject: 0 into: [ :most :each | most max: (self pointsOf: each) ].
	leaders := self teams select: [ :each | (self pointsOf: each) = best ].
	self endWith: (SkBattleEnded
			 onPoints: (leaders size = 1
					  ifTrue: [ leaders first ]
					  ifFalse: [ nil ])
			 round: round)
]

{ #category : 'private' }
SkBattle >> endRound [
	"Each team scores its beacons. A team with the points to win ends the battle, and so does an aim met as the round ends. No fight lasts for ever: fighters tire more each round (see exhaust:)."

	self scoreBeacons.
	(self teams anySatisfy: [ :each | (self pointsOf: each) >= self class pointsToWin ]) ifTrue: [ ^ self endOnPoints ].
	self endOnAims: (aims select: [ :each | each isMetAtEndOfRoundIn: self ])
]

{ #category : 'private' }
SkBattle >> endTurn [
	"End the turn of the current fighter. A living one counts down its statuses, and takes the beacon it stands on. After the last turn of a round, the round ends (see endRound)."

	| fighter |
	fighter := self currentFighter.
	fighter isAlive ifTrue: [
			self countDownStatusesOf: fighter.
			self takeBeaconUnder: fighter ].
	self record: (SkTurnEnded fighter: fighter).
	self isLastTurnOfRound ifTrue: [
			self endRound.
			isOver ifTrue: [ ^ self ] ].
	self passTurn
]

{ #category : 'AI hooks' }
SkBattle >> endTurnOf: aName [

	^ SkEndTurn fighter: aName
]

{ #category : 'private' }
SkBattle >> endWith: aBattleEnded [

	isOver := true.
	winner := aBattleEnded winner.
	self record: aBattleEnded
]

{ #category : 'accessing' }
SkBattle >> enemiesOf: aFighter [
	"The living enemies, in turn order."

	^ turnOrder select: [ :each | each isAlive and: [ each isEnemyOf: aFighter ] ]
]

{ #category : 'applying' }
SkBattle >> enter: aFighter at: aCell [
	"aFighter entered aCell: its ground acts on it. Answer whether a walk or a push may go on."

	| ground |
	(self groundActsOn: aFighter enteringAt: aCell) ifFalse: [ ^ true ].
	ground := self groundAt: aCell.
	self record: (SkGroundTouched
			 fighter: aFighter
			 ground: ground
			 cell: aCell
			 entering: true).
	ground enterDamage > 0 ifTrue: [ self damage: aFighter by: ground enterDamage ].
	(aFighter isAlive and: [ ground enterStatus isNotNil ]) ifTrue: [ self give: ground enterStatus to: aFighter ].
	ground stopsMoves ifTrue: [ self removeMarkAt: aCell ].
	^ aFighter isAlive and: [ ground stopsMoves not ]
]

{ #category : 'applying' }
SkBattle >> exhaust: aFighter [
	"Late in the fight, aFighter loses HP as its turn starts. No shield absorbs it."

	| loss |
	loss := self exhaustionOf: aFighter.
	loss = 0 ifTrue: [ ^ self ].
	self record: (SkExhausted fighter: aFighter).
	self wound: aFighter by: loss
]

{ #category : 'reading' }
SkBattle >> exhaustionOf: aFighter [
	"The HP aFighter loses to exhaustion when its turn starts in this round."

	^ self exhaustionOf: aFighter inRound: round
]

{ #category : 'reading' }
SkBattle >> exhaustionOf: aFighter inRound: aNumber [
	"The HP aFighter loses to exhaustion when its turn starts in round aNumber: none in the first rounds, then a twentieth of its max HP, then two and so on, rounded up."

	^ (aFighter maxHp * (aNumber - self firstRoundOfExhaustion + 1 max: 0) / 20) ceiling
]

{ #category : 'initialization' }
SkBattle >> faceEnemies: aFighter [
	"Turn aFighter toward the nearest enemy, unless it was told where to look."

	| enemies |
	aFighter facing ifNotNil: [ ^ self ].
	enemies := fighters select: [ :each | each isAlive and: [ each isEnemyOf: aFighter ] ].
	aFighter facing: (enemies ifEmpty: [ #south ] ifNotEmpty: [
				 | nearest |
				 nearest := enemies detectMin: [ :each | terrain distanceFrom: aFighter position to: each position ].
				 SkTerrain facingFrom: aFighter position toward: nearest position ifSame: [ #south ] ])
]

{ #category : 'applying' }
SkBattle >> fell: aFighter by: aNumber [
	"aFighter fell aNumber levels: it hurts, then the ground at the foot acts on it."

	| fall |
	fall := SkFell fighter: aFighter levels: aNumber.
	self record: fall.
	self damage: aFighter by: fall damage.
	aFighter isAlive ifTrue: [ self enter: aFighter at: aFighter position ]
]

{ #category : 'accessing' }
SkBattle >> fighterAt: aCell ifFound: foundBlock ifNone: noneBlock [

	^ self livingFighters detect: [ :each | each position = aCell ] ifFound: foundBlock ifNone: noneBlock
]

{ #category : 'accessing' }
SkBattle >> fighterNamed: aString [

	^ self fighterNamed: aString ifNone: [ self error: ('No fighter is named {1}, or it is out of sight' format: { aString }) ]
]

{ #category : 'accessing' }
SkBattle >> fighterNamed: aString ifNone: aBlock [

	^ fighters detect: [ :each | each name = aString ] ifNone: aBlock
]

{ #category : 'accessing' }
SkBattle >> fighters [
	"The fighters as they were given, dead ones included."

	^ fighters
]

{ #category : 'spells' }
SkBattle >> fightersHitBy: aSpell at: aCell [
	"The living fighters a cast of aSpell at aCell would hit, in turn order."

	^ self livingFighters select: [ :each | aSpell hits: each position around: aCell in: terrain ]
]

{ #category : 'reading' }
SkBattle >> firstRoundOfExhaustion [
	"From this round on, fighters lose HP as their turns start: a round later for every 3 cells of the longer side of my map past 9, as the walk takes longer."

	^ self class firstRoundOfExhaustion + ((terrain width max: terrain height) - 9 // 3 max: 0)
]

{ #category : 'applying' }
SkBattle >> give: aStatus to: aFighter [
	"Give aStatus to aFighter, in place of its status of that kind. On its own turn, the rest of this turn counts as the first of the status's turns, and its MP change at once (see changeMpOf:with:after:)."

	| before |
	before := aFighter amountOf: aStatus kind.
	aFighter give: aStatus.
	aFighter == self currentFighter ifTrue: [ self changeMpOf: aFighter with: aStatus after: before ].
	self record: (SkStatusGiven fighter: aFighter status: aStatus)
]

{ #category : 'testing' }
SkBattle >> groundActsOn: aFighter enteringAt: aCell [

	| ground |
	ground := (self groundAt: aCell) ifNil: [ ^ false ].
	^ ground actsOnEnter and: [ ground touches: aFighter team laidBy: (self layerOf: aCell) ]
]

{ #category : 'grounds' }
SkBattle >> groundAt: aCell [
	"The ground on aCell, laid by a spell or by the map, or nil."

	^ self markAt: aCell ifFound: [ :mark | mark ground ] ifNone: [ terrain groundAt: aCell ]
]

{ #category : 'beacons' }
SkBattle >> hasBeacons [

	^ terrain beacons isNotEmpty
]

{ #category : 'testing' }
SkBattle >> hasLineOfSightFrom: aCell to: anotherCell [
	"Whether no cell the line between them crosses is higher than both, holds a living fighter, or a ground that blocks sight."

	| top |
	top := (terrain heightAt: aCell) max: (terrain heightAt: anotherCell).
	^ (terrain cellsBetween: aCell and: anotherCell) noneSatisfy: [ :cell |
		  (terrain heightAt: cell) > top or: [ (self isTaken: cell) or: [ self blocksSightAt: cell ] ] ]
]

{ #category : 'comparing' }
SkBattle >> hasTheStateOf: aBattle [
	"Whether aBattle stands at the same point of the same fight as I do: the same round, turn, count of actions and end, the same grounds laid, beacons held and points, the same teams out of sight, as many fighters still to come, and its fighters in the same state as mine. Logs and controllers may differ."

	^ round = aBattle round and: [
			  isOver = aBattle isOver and: [
					  actionsThisTurn = aBattle actionsThisTurn and: [
							  self currentFighter name = aBattle currentFighter name and: [
									  self marks = aBattle marks and: [
											  (self beacons allSatisfy: [ :each | (self holderOfBeaconAt: each) = (aBattle holderOfBeaconAt: each) ]) and: [
													  (self teams allSatisfy: [ :each | (self pointsOf: each) = (aBattle pointsOf: each) ]) and: [
															  unseenTeams = aBattle unseenTeams and: [ arrivals size = aBattle arrivals size and: [
																	  fighters size = aBattle fighters size and: [
																		  (1 to: fighters size) allSatisfy: [ :index | (fighters at: index) hasTheStateOf: (aBattle fighters at: index) ] ] ] ] ] ] ] ] ] ] ]
]

{ #category : 'applying' }
SkBattle >> heal: aFighter by: aNumber [

	self record: (SkHealed fighter: aFighter amount: (aFighter gainHp: aNumber))
]

{ #category : 'applying' }
SkBattle >> hit: aFighter with: aSpell by: aCaster bonus: aNumber [
	"aNumber is the caster's might less its weakness, as the spell was cast."

	aSpell isHealing ifTrue: [ self heal: aFighter by: aSpell heal ].
	aSpell isDamaging ifTrue: [
			self damage: aFighter by: (self
					 damageOf: aSpell
					 by: aCaster
					 bonus: aNumber
					 on: aFighter) ].
	(aSpell givesStatus and: [ aFighter isAlive ]) ifTrue: [ self give: aSpell status to: aFighter ]
]

{ #category : 'beacons' }
SkBattle >> holderOfBeaconAt: aCell [
	"The team that holds the beacon on aCell, or nil when nobody does yet."

	^ beaconHolders at: (self indexOfBeaconAt: aCell)
]

{ #category : 'private' }
SkBattle >> indexOfBeaconAt: aCell [

	^ terrain beacons indexOf: aCell ifAbsent: [ self error: ('No beacon is at {1}' format: { aCell }) ]
]

{ #category : 'initialization' }
SkBattle >> initiativeOrder [
	"Highest initiative first. Equal initiatives keep the order the fighters were given in."

	| ranked |
	ranked := fighters withIndexCollect: [ :each :index | each -> index ].
	ranked sort: [ :a :b |
		a key initiative > b key initiative or: [ a key initiative = b key initiative and: [ a value < b value ] ] ].
	^ ranked collect: [ :each | each key ]
]

{ #category : 'testing' }
SkBattle >> is: aFighter behind: aTarget [
	"Whether aFighter stands on the side aTarget turns its back to."

	^ (SkTerrain facingFrom: aTarget position toward: aFighter position ifSame: [ ^ false ]) = (SkTerrain oppositeOf: aTarget facing)
]

{ #category : 'testing' }
SkBattle >> isDraw [
	"Whether the battle is over without a winner."

	^ isOver and: [ winner isNil ]
]

{ #category : 'testing' }
SkBattle >> isHarmful: aCell for: aTeam [
	"Whether entering aCell harms a fighter of aTeam. A walk never crosses such a cell."

	| ground |
	ground := (self groundAt: aCell) ifNil: [ ^ false ].
	^ ground isHarmful and: [ ground touches: aTeam laidBy: (self layerOf: aCell) ]
]

{ #category : 'private' }
SkBattle >> isLastTurnOfRound [

	^ (turnOrder allButFirst: turnIndex) noneSatisfy: [ :each | each isAlive ]
]

{ #category : 'testing' }
SkBattle >> isLegal: anAction [
	"Check anAction without applying it."

	^ [
		  anAction checkIn: self.
		  true ]
		  on: TacIllegalAction
		  do: [ false ]
]

{ #category : 'testing' }
SkBattle >> isOver [

	^ isOver
]

{ #category : 'testing' }
SkBattle >> isTaken: aCell [

	^ self livingFighters anySatisfy: [ :each | each position = aCell ]
]

{ #category : 'testing' }
SkBattle >> isWalkable: aCell [
	"Whether one can stand on aCell, its ground allowing."

	^ (terrain isWalkable: aCell) and: [ self markAt: aCell ifFound: [ :mark | mark ground isWalkable ] ifNone: [ true ] ]
]

{ #category : 'applying' }
SkBattle >> lay: aGround around: aCell with: aSpell by: aTeam [
	"Lay aGround on aCell, or on every cell of the spell's area where it may be laid."

	(self cellsHitBy: aSpell at: aCell) do: [ :each |
		(self canLay: aGround at: each) ifTrue: [ self lay: aGround at: each by: aTeam ] ]
]

{ #category : 'applying' }
SkBattle >> lay: aGround at: aCell by: aTeam [

	| mark |
	mark := SkMark
		        ground: aGround
		        cell: aCell
		        team: aTeam
		        rounds: aGround rounds.
	marks add: mark.
	self record: (SkGroundLaid mark: mark)
]

{ #category : 'grounds' }
SkBattle >> layerOf: aCell [
	"The team whose spell laid the ground of aCell, or nil for none or the map's."

	^ self markAt: aCell ifFound: [ :mark | mark team ] ifNone: [ nil ]
]

{ #category : 'applying' }
SkBattle >> leap: aFighter to: aCell [

	| from facing |
	from := aFighter position.
	facing := SkTerrain facingFrom: from toward: aCell ifSame: [ aFighter facing ].
	aFighter leapTo: aCell facing: facing.
	self record: (SkLeaped
			 fighter: aFighter
			 from: from
			 to: aCell
			 facing: facing).
	self enter: aFighter at: aCell
]

{ #category : 'accessing' }
SkBattle >> livingFighters [
	"In turn order."

	^ turnOrder select: [ :each | each isAlive ]
]

{ #category : 'private' }
SkBattle >> lockedObjects [
	"What only apply: may change."

	| all |
	all := self allFighters.
	^ super lockedObjects
		  add: marks;
		  add: beaconHolders;
		  add: points;
		  addAll: arrivals;
		  addAll: all;
		  addAll: (all collect: [ :each | each spells ]);
		  addAll: (all collect: [ :each | each position ]);
		  yourself
]

{ #category : 'grounds' }
SkBattle >> markAt: aCell ifFound: foundBlock ifNone: noneBlock [

	^ marks detect: [ :each | each cell = aCell ] ifFound: foundBlock ifNone: noneBlock
]

{ #category : 'grounds' }
SkBattle >> marks [
	"The grounds spells laid, which last some more rounds."

	^ marks asArray
]

{ #category : 'testing' }
SkBattle >> mayAct: aFighter [
	"Whether the fighter of aFighter's name may act now."

	^ [
		  self checkTurnOf: aFighter name.
		  true ]
		  on: TacIllegalAction
		  do: [ false ]
]

{ #category : 'applying' }
SkBattle >> move: aFighter with: aSpell from: aCell [
	"Push aFighter away from aCell, or pull it toward aCell, along the row or column they share: a cell at a time, while the next cell is one it can be pushed to. Off a cliff, it falls, which ends the move. A ground that acts on it as it enters ends the move so far, then may stop it. A push stopped early by a cell it cannot take ends in a crash (see crash:by:); a pull, in nothing."

	| step from left drop |
	step := SkTerrain stepFrom: aCell toward: aFighter position ifNotInLine: [ ^ self ].
	aSpell isPulling ifTrue: [ step := step negated ].
	from := aFighter position.
	left := aSpell push abs.
	[ left > 0 and: [ self canPushFrom: aFighter position to: aFighter position + step ] ] whileTrue: [
			drop := terrain climbFrom: aFighter position + step to: aFighter position.
			aFighter placeAt: aFighter position + step.
			left := left - 1.
			drop > 1 ifTrue: [
					self recordPushOf: aFighter from: from with: aSpell.
					^ self fell: aFighter by: drop ].
			(self groundActsOn: aFighter enteringAt: aFighter position) ifTrue: [
					self recordPushOf: aFighter from: from with: aSpell.
					from := aFighter position.
					(self enter: aFighter at: from) ifFalse: [ ^ self ] ] ].
	self recordPushOf: aFighter from: from with: aSpell.
	aSpell isPushing ifTrue: [ self crash: aFighter by: left ]
]

{ #category : 'paths' }
SkBattle >> nearestFreeCellTo: aCell for: aTeam ifFound: foundBlock ifNone: noneBlock [
	"The free cell nearest to aCell along the grid, aCell first, that harms nobody of aTeam. Ties go to the first in reading order."

	| free |
	free := OrderedCollection new.
	terrain cellsDo: [ :each | ((self canLandOn: each) and: [ (self isHarmful: each for: aTeam) not ]) ifTrue: [ free add: each ] ].
	^ free ifEmpty: noneBlock ifNotEmpty: [ foundBlock value: (free detectMin: [ :each | terrain distanceFrom: aCell to: each ]) ]
]

{ #category : 'AI hooks' }
SkBattle >> noteOf: aName at: aCell text: aString [
	"A note on a cell of the board, from the AI of the fighter named aName."

	^ SkCellNote fighter: (self fighterNamed: aName) cell: aCell text: aString
]

{ #category : 'private' }
SkBattle >> passTurn [
	"Give the turn to the next living fighter. Past the last fighter of the order, a new round starts: the grounds spells laid last one round less, and the fighters due in it arrive."

	[
		turnIndex := turnIndex \\ turnOrder size + 1.
		turnIndex = 1 ifTrue: [
				round := round + 1.
				self countDownMarks.
				self bringArrivals ].
		self currentFighter isAlive ] whileFalse.
	self startTurn
]

{ #category : 'paths' }
SkBattle >> pathFor: aFighter to: aCell ifFound: foundBlock ifNone: noneBlock [
	"The shortest walk of aFighter to aCell, its first cell left out."

	^ self
		  pathFrom: aFighter position
		  until: [ :cell | cell = aCell ]
		  ifFound: foundBlock
		  ifNone: noneBlock
]

{ #category : 'paths' }
SkBattle >> pathFor: aFighter toward: anotherFighter ifFound: foundBlock ifNone: noneBlock [
	"The shortest walk of aFighter to a cell next to anotherFighter. It is empty when aFighter stands there already."

	^ self
		  pathFrom: aFighter position
		  until: [ :cell | (terrain distanceFrom: cell to: anotherFighter position) = 1 ]
		  ifFound: foundBlock
		  ifNone: noneBlock
]

{ #category : 'paths' }
SkBattle >> pathFrom: aCell until: aGoalBlock ifFound: foundBlock ifNone: noneBlock [
	"Search breadth first, with no limit on the length of the walk."

	^ self
		  pathFrom: aCell
		  until: aGoalBlock
		  within: Float infinity
		  ifFound: foundBlock
		  ifNone: noneBlock
]

{ #category : 'paths' }
SkBattle >> pathFrom: aCell until: aGoalBlock within: maxSteps ifFound: foundBlock ifNone: noneBlock [
	"Search breadth first for a shortest walk of maxSteps steps or fewer, trying the steps north, east, south, west, so that the same search always finds the same walk. Living fighters and walls block the way; a walk may end on a harmful cell, never cross one. foundBlock gets the cells of the walk, aCell left out."

	^ terrain
		  pathFrom: aCell
		  until: aGoalBlock
		  within: maxSteps
		  stepsFrom: (self walkingStepsFrom: aCell)
		  ifFound: foundBlock
		  ifNone: noneBlock
]

{ #category : 'checking' }
SkBattle >> pathOf: aMove [
	"The walk of aMove, which its fighter's MP allow."

	| fighter |
	fighter := self fighterNamed: aMove fighterName.
	^ self
		  pathFrom: fighter position
		  until: [ :cell | cell = aMove destination ]
		  within: fighter mp
		  ifFound: [ :path | path ]
		  ifNone: [
				  self
					  pathFor: fighter
					  to: aMove destination
					  ifFound: [ :path | self refuse: 'not enough MP' ]
					  ifNone: [ self refuse: 'no path leads there' ] ]
]

{ #category : 'beacons' }
SkBattle >> pointsOf: aTeam [
	"The points aTeam scored with the beacons it held at the end of each round."

	^ points at: (self teams indexOf: aTeam) ifAbsent: [ 0 ]
]

{ #category : 'copying' }
SkBattle >> postCopy [
	"A copy is the battle as it is now, for an AI to read and to try actions on. It shares nothing that changes with me. Every fighter in it plays as a person, so that its play runs no AI, and its log starts empty."

	self postCopyLeavingOut: #(  ) arrivalsOf: teams
]

{ #category : 'copying' }
SkBattle >> postCopyLeavingOut: someNames arrivalsOf: someTeams [
	"Be a copy of the battle I was copied from, without the fighters named in someNames, and with the arrivals of someTeams only. The teams of those left out are still there while they live or are still to come (see unseenTeams). When the current fighter is one of them, the turn is that of the next fighter in the copy, in turn order."

	| kept current copies left late |
	super postCopy.
	kept := [ :each | (someNames includes: each name) not ].
	current := ((0 to: turnOrder size - 1) collect: [ :step | turnOrder at: turnIndex - 1 + step \\ turnOrder size + 1 ]) detect:
		           kept.
	left := fighters reject: kept.
	late := (arrivals reject: [ :each | someTeams includes: each team ]) collect: [ :each | each team ].
	unseenTeams := teams select: [ :team |
		               (unseenTeams includes: team) or: [ (late includes: team) or: [ left anySatisfy: [ :each | each team = team and: [ each isAlive ] ] ] ] ].
	copies := fighters select: kept thenCollect: [ :each | each copy ].
	fighters := copies.
	turnOrder := turnOrder select: kept thenCollect: [ :each | copies detect: [ :copy | copy name = each name ] ].
	turnIndex := turnOrder findFirst: [ :each | each name = current name ].
	arrivals := arrivals select: [ :each | someTeams includes: each team ] thenCollect: [ :each | each copy ].
	marks := marks copy.
	beaconHolders := beaconHolders copy.
	points := points copy.
	fighters beReadOnlyObject.
	arrivals beReadOnlyObject.
	turnOrder beReadOnlyObject.
	unseenTeams beReadOnlyObject.
	self lock
]

{ #category : 'printing' }
SkBattle >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: '(round ';
		print: round;
		nextPutAll: ', ';
		nextPutAll: self currentFighter name;
		nextPutAll: '''s turn)'
]

{ #category : 'paths' }
SkBattle >> reachOf: aFighter [
	"The cells aFighter could walk to if all others stay where they are: with the MP it has left on its own turn, else with those of its next turn."

	^ self
		  cellsWithin: (aFighter == self currentFighter
				   ifTrue: [ aFighter mp ]
				   ifFalse: [ aFighter nextMp ])
		  stepsOf: aFighter position
]

{ #category : 'private' }
SkBattle >> recordPushOf: aFighter from: aCell with: aSpell [

	aFighter position = aCell ifTrue: [ ^ self ].
	self record: (SkPushed
			 fighter: aFighter
			 from: aCell
			 to: aFighter position
			 pulled: aSpell isPulling)
]

{ #category : 'AI hooks' }
SkBattle >> remarkOf: aName text: aString [

	^ SkRemark fighter: (self fighterNamed: aName) text: aString
]

{ #category : 'applying' }
SkBattle >> removeMarkAt: aCell [

	self
		markAt: aCell
		ifFound: [ :mark |
				marks remove: mark.
				self record: (SkGroundGone mark: mark) ]
		ifNone: [ ]
]

{ #category : 'accessing' }
SkBattle >> round [

	^ round
]

{ #category : 'private' }
SkBattle >> scoreBeacons [
	"Each team scores a point for each beacon it holds."

	self teams withIndexDo: [ :team :index |
			| held |
			held := beaconHolders count: [ :each | each = team ].
			held > 0 ifTrue: [
					points at: index put: (points at: index) + held.
					self record: (SkPointsScored team: team points: held total: (points at: index)) ] ]
]

{ #category : 'initialization' }
SkBattle >> setTerrain: aTerrain fighters: aCollection aims: someAims arrivals: someArrivals [
	"Names find fighters and their controllers, and the copies an AI gets share them: they never change, and neither do my aims. Nobody holds a beacon yet, and no team has points. I leave out no fighter: a copy may (see postCopyLeavingOut:)."

	terrain := aTerrain.
	fighters := aCollection asArray.
	aims := someAims asArray.
	arrivals := someArrivals asArray.
	self checkStart.
	teams := (fighters collect: [ :each | each team ] as: OrderedCollection) removeDuplicates asArray.
	unseenTeams := #(  ).
	turnOrder := self initiativeOrder.
	aims do: [ :each | each checkIn: self ].
	self setUpLogAndControllersOf: (self allFighters collect: [ :each | each name ]).
	marks := OrderedCollection new.
	beaconHolders := Array new: terrain beacons size.
	points := Array new: teams size withAll: 0.
	isOver := false.
	round := 1.
	turnIndex := 1.
	fighters do: [ :each | self faceEnemies: each ].
	self startTurn.
	terrain beReadOnly.
	fighters beReadOnlyObject.
	arrivals beReadOnlyObject.
	self allFighters do: [ :each | each name beReadOnlyObject ].
	turnOrder beReadOnlyObject.
	teams beReadOnlyObject.
	aims beReadOnlyObject.
	aims do: [ :each | each beReadOnlyObject ].
	self lock
]

{ #category : 'checking' }
SkBattle >> spellOf: aCast [

	^ (self fighterNamed: aCast fighterName) spellNamed: aCast spellName ifNone: [
			  self refuse: ('{1} has no spell named {2}' format: {
						   aCast fighterName.
						   aCast spellName }) ]
]

{ #category : 'private' }
SkBattle >> startTurn [

	| fighter |
	fighter := self currentFighter.
	fighter refill.
	actionsThisTurn := 0.
	self record: (SkTurnStarted fighter: fighter round: round).
	self actOnTurnStart: fighter
]

{ #category : 'paths' }
SkBattle >> stepsFrom: aCell [

	^ (terrain neighboursOf: aCell) select: [ :each |
		  (terrain canStepFrom: aCell to: each) and: [ (self isWalkable: each) and: [ (self isTaken: each) not ] ] ]
]

{ #category : 'AI hooks' }
SkBattle >> stopOf: aName reason: aString [

	^ SkAIStopped fighter: (self fighterNamed: aName) reason: aString
]

{ #category : 'private' }
SkBattle >> takeBeaconUnder: aFighter [
	"aFighter ends its turn: its team takes the beacon it stands on, if it does not hold it yet."

	| index |
	index := terrain beacons indexOf: aFighter position.
	index = 0 ifTrue: [ ^ self ].
	(beaconHolders at: index) = aFighter team ifTrue: [ ^ self ].
	beaconHolders at: index put: aFighter team.
	self record: (SkBeaconTaken fighter: aFighter cell: aFighter position)
]

{ #category : 'accessing' }
SkBattle >> teams [
	"The teams, in the order their first fighter was given. A copy that leaves out fighters keeps them all."

	^ teams
]

{ #category : 'accessing' }
SkBattle >> terrain [

	^ terrain
]

{ #category : 'applying' }
SkBattle >> touchGroundUnder: aFighter [
	"The ground of aFighter's cell acts on it, as its turn starts."

	| ground |
	ground := (self groundAt: aFighter position) ifNil: [ ^ self ].
	(ground actsOnStart and: [ ground touches: aFighter team laidBy: (self layerOf: aFighter position) ]) ifFalse: [ ^ self ].
	self record: (SkGroundTouched
			 fighter: aFighter
			 ground: ground
			 cell: aFighter position
			 entering: false).
	ground startDamage > 0 ifTrue: [ self damage: aFighter by: ground startDamage ].
	(aFighter isAlive and: [ ground startHeal > 0 ]) ifTrue: [ self heal: aFighter by: ground startHeal ].
	(aFighter isAlive and: [ ground startStatus isNotNil ]) ifTrue: [ self give: ground startStatus to: aFighter ]
]

{ #category : 'AI hooks' }
SkBattle >> turnFor: aName link: aRunner [

	^ SkTurn fighter: aName battle: (self copyForAIOf: aName) link: aRunner
]

{ #category : 'accessing' }
SkBattle >> turnOrder [

	^ turnOrder
]

{ #category : 'accessing' }
SkBattle >> unseenTeams [
	"The teams that have living fighters this copy leaves out, as an AI in fog gets it: none in the battle itself."

	^ unseenTeams
]

{ #category : 'paths' }
SkBattle >> walkingStepsFrom: aStart [
	"A block answering the steps from a cell of a walk from aStart. The walk never crosses a harmful cell: it may end on one."

	| team |
	team := self fighterAt: aStart ifFound: [ :fighter | fighter team ] ifNone: [ nil ].
	^ [ :cell |
		  (cell ~= aStart and: [ self isHarmful: cell for: team ])
			  ifTrue: [ #(  ) ]
			  ifFalse: [ self stepsFrom: cell ] ]
]

{ #category : 'accessing' }
SkBattle >> winner [
	"The winning team, or nil while the fight goes on or after a draw."

	^ winner
]

{ #category : 'applying' }
SkBattle >> wound: aFighter by: aNumber [
	"aFighter loses aNumber HP, whatever its shield, and may die of it."

	self record: (SkDamaged fighter: aFighter amount: (aFighter loseHp: aNumber)).
	aFighter isAlive ifFalse: [ self record: (SkDied fighter: aFighter) ]
]
