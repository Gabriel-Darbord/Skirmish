"
I am a battle of Skirmish, a TacBattle with its rules: a terrain, two teams of fighters, whose turn it is, and the log of every event.

apply: is the only way to change me. It checks the action, applies it and answers the events that happened. An illegal action changes nothing and answers a TacRejected with the reason; rejections stay out of my log. The same start and the same actions give the same events.

Outside apply:, I am read-only, and so are my fighters, their spells and positions, my terrain and my events: code that tries to change them gets a ModificationForbidden.

The turn order sorts the fighters by initiative, highest first, and stays the same for the whole fight. When its turn starts, a fighter gets all its AP and MP back. A turn ends with SkEndTurn, or by itself after 20 actions. A team with no fighter alive loses. From round 12 on, fighters tire: each loses more HP every round, so no fight lasts for ever.

A spell with an area hits every living fighter in it, in turn order (`fightersHitBy:at:`). I look for a winner once all are hit: a blast that leaves nobody alive is a draw. A spell may push or pull the fighter it hits, or make its caster leap.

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
		'unseenTeams'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'challenges' }
SkBattle class >> challengeArena: someFighters [
	"The open field of the challenges, a hill in its middle, with someFighters on it."

	^ self terrain: (SkTerrain rows: #( '0000000' '0000000' '0001000' '0000000' '0000000' )) fighters: someFighters
]

{ #category : 'challenges' }
SkBattle class >> challengeFighter: aName team: aTeam hp: hp initiative: initiative at: aCell spell: aSpell [

	^ (SkFighter named: aName team: aTeam)
		  maxHp: hp;
		  initiative: initiative;
		  position: aCell;
		  addSpell: aSpell;
		  yourself
]

{ #category : 'challenges' }
SkBattle class >> challengeFirstOrders [
	"Ann ends her turn and nothing else; Bob, weaker, walks up to her and strikes."

	| battle |
	battle := self challengeArena: {
			          (self
				           challengeFighter: 'Ann'
				           team: #red
				           hp: 14
				           initiative: 10
				           at: 1 @ 3
				           spell: self challengeStrike).
			          (self
				           challengeFighter: 'Bob'
				           team: #blue
				           hp: 6
				           initiative: 5
				           at: 6 @ 3
				           spell: self challengeStrike) }.
	battle control: 'Ann' with: (TacAIController ai: SkIdleAI).
	battle control: 'Bob' with: (TacAIController ai: SkBruteAI).
	^ battle
]

{ #category : 'challenges' }
SkBattle class >> challengeFirstStrike [
	"Ann and Cid are alike, but Ann plays first. Both start with SkBruteAI, so Ann walks into Cid's reach and he strikes first."

	| battle |
	battle := self challengeArena: {
			          (self
				           challengeFighter: 'Ann'
				           team: #red
				           hp: 14
				           initiative: 10
				           at: 1 @ 3
				           spell: self challengeStrike).
			          (self
				           challengeFighter: 'Cid'
				           team: #blue
				           hp: 14
				           initiative: 8
				           at: 7 @ 3
				           spell: self challengeStrike) }.
	battle fighters do: [ :each | battle control: each name with: (TacAIController ai: SkBruteAI) ].
	^ battle
]

{ #category : 'challenges' }
SkBattle class >> challengeHealersDuty [
	"Cid is stronger than Ann. Eve, who heals, starts with an AI that does nothing."

	| battle mend |
	mend := SkSpell
		        named: 'Mend'
		        cost: 3
		        range: 0
		        to: 3
		        heal: 3.
	battle := self challengeArena: {
			          (self
				           challengeFighter: 'Ann'
				           team: #red
				           hp: 16
				           initiative: 10
				           at: 1 @ 2
				           spell: self challengeStrike).
			          (self
				           challengeFighter: 'Eve'
				           team: #red
				           hp: 8
				           initiative: 9
				           at: 1 @ 4
				           spell: mend).
			          (self
				           challengeFighter: 'Cid'
				           team: #blue
				           hp: 22
				           initiative: 8
				           at: 7 @ 3
				           spell: self challengeStrike) }.
	battle control: 'Ann' with: (TacAIController ai: SkBruteAI).
	battle control: 'Eve' with: (TacAIController ai: SkIdleAI).
	battle control: 'Cid' with: (TacAIController ai: SkBruteAI).
	^ battle
]

{ #category : 'challenges' }
SkBattle class >> challengeStrike [

	^ SkSpell
		  named: 'Strike'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 5
]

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
	"From this round on, fighters lose HP as their turns start."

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
	"Check the start and start the first turn."

	^ self new setTerrain: aTerrain fighters: aCollection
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

{ #category : 'beacons' }
SkBattle >> beacons [
	"The cells of the beacons, in the order the map gives them."

	^ terrain beacons
]

{ #category : 'testing' }
SkBattle >> blocksSightAt: aCell [

	^ ((self groundAt: aCell) ifNil: [ ^ false ]) blocksSight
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

{ #category : 'spells' }
SkBattle >> cellsHitBy: aSpell at: aCell [
	"The cells of the map a cast of aSpell at aCell would hit, in reading order."

	| cells |
	cells := OrderedCollection new.
	terrain cellsDo: [ :each | (aSpell hits: each around: aCell in: terrain) ifTrue: [ cells add: each ] ].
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
	(spell isLeap and: [ (self canLandOn: aCast cell) not ]) ifTrue: [ self refuse: 'nobody can land there' ].
	(spell laysGround and: [ spell area = 0 and: [ (self canLay: spell ground at: aCast cell) not ] ]) ifTrue: [
		self refuse: ('a {1} cannot be laid there' format: { spell ground name }) ]
]

{ #category : 'checking' }
SkBattle >> checkEndTurn: anEndTurn [

	self checkTurnOf: anEndTurn fighterName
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

	(fighters collect: [ :each | each team ] as: Set) size = 2 ifFalse: [ self error: 'A battle needs two teams' ].
	(fighters collect: [ :each | each name ] as: Set) size = fighters size ifFalse: [ self error: 'Two fighters have the same name' ].
	(fighters collect: [ :each | each position ] as: Set) size = fighters size ifFalse: [
		self error: 'Two fighters stand on the same cell' ].
	fighters do: [ :each |
			each isReadOnlyObject ifTrue: [ self error: ('{1} is already in a battle' format: { each name }) ].
			each isAlive ifFalse: [ self error: ('{1} has no HP' format: { each name }) ].
			(terrain isWalkable: each position) ifFalse: [ self error: ('{1} stands outside the map or on water' format: { each name }) ] ]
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
	"End the battle when a single team is left, or nobody. A team whose living fighters this copy leaves out is still there: an AI in fog wins nothing by losing sight of its enemies."

	| left |
	left := self livingFighters collect: [ :each | each team ] as: Set.
	left addAll: unseenTeams.
	left size = 1 ifTrue: [ ^ self endWith: (SkBattleEnded winner: left anyOne round: round) ].
	left ifEmpty: [ self endWith: (SkBattleEnded drawInRound: round) ]
]

{ #category : 'AI hooks' }
SkBattle >> copyForAIOf: aName [
	"The copy the AI of the fighter named aName reads: the battle as its team sees it (see copySeenBy:)."

	^ self copySeenBy: (self fighterNamed: aName) team
]

{ #category : 'sight' }
SkBattle >> copySeenBy: aTeam [
	"A copy of me as aTeam sees it: all of me without fog. In fog, the living enemies it does not see are left out."

	| seen |
	terrain hasFog ifFalse: [ ^ self copy ].
	seen := self cellsSeenBy: aTeam.
	^ self shallowCopy postCopyLeavingOut: (self livingFighters
			   select: [ :each | each team ~= aTeam and: [ (seen includes: each position) not ] ]
			   thenCollect: [ :each | each name ])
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

{ #category : 'applying' }
SkBattle >> end: aKind of: aFighter [

	aFighter drop: aKind.
	self record: (SkStatusEnded fighter: aFighter kind: aKind)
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
	"Each team scores its beacons. A team with the points to win ends the battle. No fight lasts for ever: fighters tire more each round (see exhaust:)."

	self scoreBeacons.
	(self teams anySatisfy: [ :each | (self pointsOf: each) >= self class pointsToWin ]) ifTrue: [ self endOnPoints ]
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

	^ (aFighter maxHp * (aNumber - self class firstRoundOfExhaustion + 1 max: 0) / 20) ceiling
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
	"Whether aBattle stands at the same point of the same fight as I do: the same round, turn, count of actions and end, the same grounds laid, beacons held and points, the same teams out of sight, and its fighters in the same state as mine. Logs and controllers may differ."

	^ round = aBattle round and: [
			  isOver = aBattle isOver and: [
					  actionsThisTurn = aBattle actionsThisTurn and: [
							  self currentFighter name = aBattle currentFighter name and: [
									  self marks = aBattle marks and: [
											  (self beacons allSatisfy: [ :each | (self holderOfBeaconAt: each) = (aBattle holderOfBeaconAt: each) ]) and: [
													  (self teams allSatisfy: [ :each | (self pointsOf: each) = (aBattle pointsOf: each) ]) and: [
															  unseenTeams = aBattle unseenTeams and: [
																	  fighters size = aBattle fighters size and: [
																		  (1 to: fighters size) allSatisfy: [ :index | (fighters at: index) hasTheStateOf: (aBattle fighters at: index) ] ] ] ] ] ] ] ] ] ]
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

	^ super lockedObjects
		  add: marks;
		  add: beaconHolders;
		  add: points;
		  addAll: fighters;
		  addAll: (fighters collect: [ :each | each spells ]);
		  addAll: (fighters collect: [ :each | each position ]);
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
	"Push aFighter away from aCell, or pull it toward aCell, along the row or column they share: a cell at a time, while the next cell is one it can land on. A ground that acts on it as it enters ends the move so far, then may stop it. A push stopped early by a cell it cannot land on deals 1 damage for each cell left; a pull, none."

	| step from left |
	step := SkTerrain stepFrom: aCell toward: aFighter position ifNotInLine: [ ^ self ].
	aSpell isPulling ifTrue: [ step := step negated ].
	from := aFighter position.
	left := aSpell push abs.
	[ left > 0 and: [ self canLandOn: aFighter position + step ] ] whileTrue: [
			aFighter placeAt: aFighter position + step.
			left := left - 1.
			(self groundActsOn: aFighter enteringAt: aFighter position) ifTrue: [
					self recordPushOf: aFighter from: from with: aSpell.
					from := aFighter position.
					(self enter: aFighter at: from) ifFalse: [ ^ self ] ] ].
	self recordPushOf: aFighter from: from with: aSpell.
	(aSpell isPushing and: [ left > 0 ]) ifTrue: [ self damage: aFighter by: left ]
]

{ #category : 'AI hooks' }
SkBattle >> noteOf: aName at: aCell text: aString [
	"A note on a cell of the board, from the AI of the fighter named aName."

	^ SkCellNote fighter: (self fighterNamed: aName) cell: aCell text: aString
]

{ #category : 'private' }
SkBattle >> passTurn [
	"Give the turn to the next living fighter. Past the last fighter of the order, a new round starts, and the grounds spells laid last one round less."

	[
		turnIndex := turnIndex \\ turnOrder size + 1.
		turnIndex = 1 ifTrue: [
				round := round + 1.
				self countDownMarks ].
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

	self postCopyLeavingOut: #(  )
]

{ #category : 'copying' }
SkBattle >> postCopyLeavingOut: someNames [
	"Be a copy of the battle I was copied from, without the fighters named in someNames. Their teams are still there while they live (see unseenTeams). When the current fighter is one of them, the turn is that of the next fighter in the copy, in turn order."

	| kept current copies left |
	super postCopy.
	kept := [ :each | (someNames includes: each name) not ].
	current := ((0 to: turnOrder size - 1) collect: [ :step | turnOrder at: turnIndex - 1 + step \\ turnOrder size + 1 ]) detect:
		           kept.
	left := fighters reject: kept.
	unseenTeams := teams select: [ :team |
		               (unseenTeams includes: team) or: [ left anySatisfy: [ :each | each team = team and: [ each isAlive ] ] ] ].
	copies := fighters select: kept thenCollect: [ :each | each copy ].
	fighters := copies.
	turnOrder := turnOrder select: kept thenCollect: [ :each | copies detect: [ :copy | copy name = each name ] ].
	turnIndex := turnOrder findFirst: [ :each | each name = current name ].
	marks := marks copy.
	beaconHolders := beaconHolders copy.
	points := points copy.
	fighters beReadOnlyObject.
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
SkBattle >> setTerrain: aTerrain fighters: aCollection [
	"Names find fighters and their controllers, and the copies an AI gets share them: they never change. Nobody holds a beacon yet, and no team has points. I leave out no fighter: a copy may (see postCopyLeavingOut:)."

	terrain := aTerrain.
	fighters := aCollection asArray.
	self checkStart.
	teams := (fighters collect: [ :each | each team ] as: OrderedCollection) removeDuplicates asArray.
	unseenTeams := #(  ).
	turnOrder := self initiativeOrder.
	self setUpLogAndControllersOf: (fighters collect: [ :each | each name ]).
	marks := OrderedCollection new.
	beaconHolders := Array new: terrain beacons size.
	points := Array new: teams size withAll: 0.
	isOver := false.
	round := 1.
	turnIndex := 1.
	self startTurn.
	terrain beReadOnly.
	fighters beReadOnlyObject.
	fighters do: [ :each | each name beReadOnlyObject ].
	turnOrder beReadOnlyObject.
	teams beReadOnlyObject.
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
