"
I am what covers a cell beyond its height and water: a bush, lava, a trap... A map lays some of us for the whole fight; spells lay others for some rounds (SkMark).

I say whether one can walk on me and see through me, what I do to a fighter who enters my cell, and what I do to one who starts its turn on it. A trap spares the allies of its sapper.

I never change. The class side holds every ground of the game.

	SkGround named: 'lava'.
"
Class {
	#name : 'SkGround',
	#superclass : 'Object',
	#instVars : [
		'name',
		'isWalkable',
		'blocksSight',
		'enterDamage',
		'enterStatus',
		'stopsMoves',
		'startDamage',
		'startHeal',
		'startStatus',
		'rounds',
		'spareAllies'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'accessing' }
SkGround class >> all [

	^ {
		  self bush.
		  self reeds.
		  self pillar.
		  self rock.
		  self spring.
		  self shrine.
		  self lava.
		  self bog.
		  self trap.
		  self fire.
		  self bramble.
		  self rampart }
]

{ #category : 'grounds' }
SkGround class >> bog [

	^ self named: 'bog' do: [ :ground | ground onEnterDamage: 0 status: (SkStatus poison: 2 turns: 2) stops: false ]
]

{ #category : 'grounds' }
SkGround class >> bramble [

	^ self named: 'bramble' do: [ :ground |
			  ground
				  beWall;
				  lastRounds: 3 ]
]

{ #category : 'grounds' }
SkGround class >> bush [

	^ self named: 'bush' do: [ :ground | ground beCover ]
]

{ #category : 'grounds' }
SkGround class >> fire [

	^ self named: 'fire' do: [ :ground |
			  ground
				  onEnterDamage: 3 status: nil stops: false;
				  onStartDamage: 3 heal: 0 status: nil;
				  lastRounds: 2 ]
]

{ #category : 'grounds' }
SkGround class >> lava [

	^ self named: 'lava' do: [ :ground |
			  ground
				  onEnterDamage: 5 status: nil stops: false;
				  onStartDamage: 5 heal: 0 status: nil ]
]

{ #category : 'accessing' }
SkGround class >> mapLetters [
	"The letter of each ground a map may lay, in the rows of its grounds."

	^ Dictionary newFrom: {
			  ($b -> 'bush').
			  ($r -> 'reeds').
			  ($p -> 'pillar').
			  ($k -> 'rock').
			  ($s -> 'spring').
			  ($h -> 'shrine').
			  ($l -> 'lava').
			  ($g -> 'bog') }
]

{ #category : 'accessing' }
SkGround class >> named: aString [

	^ self all detect: [ :each | each name = aString ] ifNone: [ self error: 'No ground is named ' , aString printString ]
]

{ #category : 'private' }
SkGround class >> named: aString do: aBlock [
	"A new ground, which aBlock sets up, then read-only."

	| ground |
	ground := self new setName: aString.
	aBlock value: ground.
	^ ground
		  beReadOnlyObject;
		  yourself
]

{ #category : 'grounds' }
SkGround class >> pillar [

	^ self named: 'pillar' do: [ :ground |
			  ground
				  beWall;
				  beCover ]
]

{ #category : 'grounds' }
SkGround class >> rampart [

	^ self named: 'rampart' do: [ :ground |
			  ground
				  beWall;
				  beCover;
				  lastRounds: 2 ]
]

{ #category : 'grounds' }
SkGround class >> reeds [

	^ self named: 'reeds' do: [ :ground | ground beCover ]
]

{ #category : 'grounds' }
SkGround class >> rock [

	^ self named: 'rock' do: [ :ground |
			  ground
				  beWall;
				  beCover ]
]

{ #category : 'grounds' }
SkGround class >> shrine [

	^ self named: 'shrine' do: [ :ground | ground onStartDamage: 0 heal: 0 status: (SkStatus might: 2 turns: 1) ]
]

{ #category : 'grounds' }
SkGround class >> spring [

	^ self named: 'spring' do: [ :ground | ground onStartDamage: 0 heal: 4 status: nil ]
]

{ #category : 'grounds' }
SkGround class >> trap [
	"Rooted for 2 turns: a fighter who walks in on its own turn is stuck for the rest of it and for its next."

	^ self named: 'trap' do: [ :ground |
			  ground
				  onEnterDamage: 6 status: (SkStatus rootedFor: 2) stops: true;
				  beSparingAllies;
				  lastRounds: 4 ]
]

{ #category : 'comparing' }
SkGround >> = anObject [

	^ self class = anObject class and: [ name = anObject name ]
]

{ #category : 'testing' }
SkGround >> actsOnEnter [

	^ enterDamage > 0 or: [ enterStatus isNotNil or: [ stopsMoves ] ]
]

{ #category : 'testing' }
SkGround >> actsOnStart [

	^ startDamage > 0 or: [ startHeal > 0 or: [ startStatus isNotNil ] ]
]

{ #category : 'initialization' }
SkGround >> beCover [
	"Nobody sees through me."

	blocksSight := true
]

{ #category : 'initialization' }
SkGround >> beSparingAllies [
	"I touch only the enemies of the team that laid me."

	spareAllies := true
]

{ #category : 'initialization' }
SkGround >> beWall [
	"Nobody may walk on me or stand on me."

	isWalkable := false
]

{ #category : 'testing' }
SkGround >> blocksSight [

	^ blocksSight
]

{ #category : 'accessing' }
SkGround >> enterDamage [

	^ enterDamage
]

{ #category : 'accessing' }
SkGround >> enterStatus [
	"The status I give a fighter who enters my cell, or nil."

	^ enterStatus
]

{ #category : 'comparing' }
SkGround >> hash [

	^ name hash
]

{ #category : 'initialization' }
SkGround >> initialize [

	super initialize.
	isWalkable := true.
	blocksSight := false.
	enterDamage := 0.
	stopsMoves := false.
	startDamage := 0.
	startHeal := 0.
	rounds := 0.
	spareAllies := false
]

{ #category : 'testing' }
SkGround >> isHarmful [
	"Whether entering my cell does harm. A walk never crosses such a cell."

	^ enterDamage > 0 or: [ stopsMoves or: [ enterStatus isNotNil and: [ enterStatus isHarmful ] ] ]
]

{ #category : 'testing' }
SkGround >> isWalkable [

	^ isWalkable
]

{ #category : 'initialization' }
SkGround >> lastRounds: aNumber [
	"Laid by a spell, I last aNumber rounds."

	rounds := aNumber
]

{ #category : 'accessing' }
SkGround >> name [

	^ name
]

{ #category : 'initialization' }
SkGround >> onEnterDamage: anAmount status: aStatus stops: aBoolean [

	enterDamage := anAmount.
	enterStatus := aStatus.
	stopsMoves := aBoolean
]

{ #category : 'initialization' }
SkGround >> onStartDamage: aDamage heal: aHeal status: aStatus [

	startDamage := aDamage.
	startHeal := aHeal.
	startStatus := aStatus
]

{ #category : 'printing' }
SkGround >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'accessing' }
SkGround >> rounds [
	"How many rounds I last when a spell lays me."

	^ rounds
]

{ #category : 'initialization' }
SkGround >> setName: aString [

	name := aString
]

{ #category : 'testing' }
SkGround >> sparesAllies [
	"Whether I touch only the enemies of the team that laid me."

	^ spareAllies
]

{ #category : 'accessing' }
SkGround >> startDamage [

	^ startDamage
]

{ #category : 'accessing' }
SkGround >> startHeal [

	^ startHeal
]

{ #category : 'accessing' }
SkGround >> startStatus [
	"The status I give a fighter who starts its turn on my cell, or nil."

	^ startStatus
]

{ #category : 'testing' }
SkGround >> stopsMoves [
	"Whether a walk or a push that enters my cell stops there."

	^ stopsMoves
]

{ #category : 'testing' }
SkGround >> touches: aTeam laidBy: aLayersTeam [
	"Whether I act on a fighter of aTeam, when aLayersTeam laid me (nil for a map's ground)."

	^ (spareAllies and: [ aTeam = aLayersTeam ]) not
]
