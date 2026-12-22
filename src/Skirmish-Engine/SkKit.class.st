"
I am a kit: what the game calls a class, as class means something else in Pharo. I give a character its HP, initiative, MP and the five spells it chooses from, and a standard build for who does not choose. Kits are the game's: a player picks one for each character, and a build within it, but cannot change its numbers.

	SkKit warrior.
	SkKit all.
	SkKit warrior fighterNamed: 'Kara' team: #red at: 1@2 build: SkKit warrior standardBuild
"
Class {
	#name : 'SkKit',
	#superclass : 'Object',
	#instVars : [
		'name',
		'maxHp',
		'initiative',
		'maxMp',
		'spells',
		'standardBuild'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'spells' }
SkKit class >> acid [

	^ (SkSpell
		   named: 'Acid'
		   cost: 3
		   range: 1
		   to: 3
		   damage: 2) withStatus: (SkStatus weak: 2 turns: 2)
]

{ #category : 'accessing' }
SkKit class >> all [

	^ {
		  self warrior.
		  self mage.
		  self cleric.
		  self ranger.
		  self rogue.
		  self guardian.
		  self sapper.
		  self druid }
]

{ #category : 'spells' }
SkKit class >> ambush [

	^ (SkSpell
		   named: 'Ambush'
		   cost: 5
		   range: 1
		   to: 1
		   damage: 6) withBackstab: 6
]

{ #category : 'spells' }
SkKit class >> arrow [

	^ SkSpell
		  named: 'Arrow'
		  cost: 3
		  range: 2
		  to: 5
		  damage: 3
]

{ #category : 'spells' }
SkKit class >> bash [

	^ (SkSpell
		   named: 'Bash'
		   cost: 3
		   range: 1
		   to: 1
		   damage: 3) withPush: 1
]

{ #category : 'spells' }
SkKit class >> blast [

	^ (SkSpell
		   named: 'Blast'
		   cost: 3
		   range: 1
		   to: 1
		   damage: 4) withPush: 2
]

{ #category : 'spells' }
SkKit class >> blink [

	^ SkSpell
		  leapNamed: 'Blink'
		  cost: 2
		  range: 1
		  to: 3
]

{ #category : 'spells' }
SkKit class >> bolt [

	^ SkSpell
		  named: 'Bolt'
		  cost: 3
		  range: 2
		  to: 4
		  damage: 3
]

{ #category : 'spells' }
SkKit class >> bomb [

	^ (SkSpell
		   named: 'Bomb'
		   cost: 4
		   range: 2
		   to: 4
		   damage: 3) withArea: 1
]

{ #category : 'spells' }
SkKit class >> bramble [

	^ (SkSpell
		   named: 'Bramble'
		   cost: 2
		   range: 1
		   to: 3
		   damage: 0) laying: SkGround bramble
]

{ #category : 'spells' }
SkKit class >> bulwark [

	^ ((SkSpell
		    named: 'Bulwark'
		    cost: 4
		    range: 0
		    to: 0
		    damage: 0) withArea: 1) withStatus: (SkStatus shield: 5 turns: 2)
]

{ #category : 'spells' }
SkKit class >> charge [

	^ SkSpell
		  leapNamed: 'Charge'
		  cost: 3
		  range: 2
		  to: 3
]

{ #category : 'kits' }
SkKit class >> cleric [

	^ (self
		   named: 'Cleric'
		   maxHp: 14
		   initiative: 8
		   maxMp: 3
		   spells: {
				   self mend.
				   self smite.
				   self prayer.
				   self judgment.
				   self rescue })
		  standardBuild: (SkBuild spells: #( 'Mend' 'Smite' 'Prayer' ) attributes: {
						   (#vitality -> 2).
						   (#wisdom -> 2) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> cripple [

	^ (SkSpell
		   named: 'Cripple'
		   cost: 3
		   range: 1
		   to: 2
		   damage: 2) withStatus: (SkStatus slow: 2 turns: 2)
]

{ #category : 'spells' }
SkKit class >> crush [

	^ SkSpell
		  named: 'Crush'
		  cost: 5
		  range: 1
		  to: 1
		  damage: 8
]

{ #category : 'kits' }
SkKit class >> druid [

	^ (self
		   named: 'Druid'
		   maxHp: 15
		   initiative: 7
		   maxMp: 3
		   spells: {
				   self thorns.
				   self renew.
				   self bramble.
				   self swarm.
				   self quicken })
		  standardBuild: (SkBuild spells: #( 'Thorns' 'Renew' 'Bramble' ) attributes: {
						   (#vitality -> 2).
						   (#wisdom -> 2) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> fireball [

	^ (SkSpell
		   named: 'Fireball'
		   cost: 6
		   range: 2
		   to: 4
		   damage: 4) withArea: 1
]

{ #category : 'spells' }
SkKit class >> firebomb [

	^ ((SkSpell
		    named: 'Firebomb'
		    cost: 5
		    range: 2
		    to: 4
		    damage: 2) withArea: 1) laying: SkGround fire
]

{ #category : 'kits' }
SkKit class >> guardian [

	^ (self
		   named: 'Guardian'
		   maxHp: 24
		   initiative: 4
		   maxMp: 3
		   spells: {
				   self bash.
				   self ward.
				   self bulwark.
				   self haul.
				   self rampart })
		  standardBuild: (SkBuild spells: #( 'Bash' 'Ward' 'Rampart' ) attributes: {
						   (#vitality -> 2).
						   (#wisdom -> 2) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> gust [

	^ (SkSpell
		   named: 'Gust'
		   cost: 2
		   range: 1
		   to: 3
		   damage: 1) withPush: 2
]

{ #category : 'spells' }
SkKit class >> haul [

	^ (SkSpell
		   named: 'Haul'
		   cost: 3
		   range: 2
		   to: 3
		   damage: 0) withPull: 2
]

{ #category : 'spells' }
SkKit class >> hook [

	^ (SkSpell
		   named: 'Hook'
		   cost: 3
		   range: 2
		   to: 4
		   damage: 1) withPull: 2
]

{ #category : 'spells' }
SkKit class >> judgment [

	^ SkSpell
		  named: 'Judgment'
		  cost: 4
		  range: 2
		  to: 3
		  damage: 3
]

{ #category : 'spells' }
SkKit class >> lance [

	^ SkSpell
		  named: 'Lance'
		  cost: 4
		  range: 4
		  to: 6
		  damage: 4
]

{ #category : 'kits' }
SkKit class >> mage [

	^ (self
		   named: 'Mage'
		   maxHp: 12
		   initiative: 10
		   maxMp: 3
		   spells: {
				   self bolt.
				   self fireball.
				   self lance.
				   self gust.
				   self blink })
		  standardBuild: (SkBuild spells: #( 'Bolt' 'Fireball' 'Blink' ) attributes: {
						   (#vitality -> 2).
						   (#power -> 2) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> mend [

	^ SkSpell
		  named: 'Mend'
		  cost: 3
		  range: 0
		  to: 3
		  heal: 4
]

{ #category : 'accessing' }
SkKit class >> named: aName ifFound: aFoundBlock ifNone: aBlock [

	^ self all detect: [ :each | each name = aName ] ifFound: aFoundBlock ifNone: aBlock
]

{ #category : 'accessing' }
SkKit class >> named: aName ifNone: aBlock [

	^ self all detect: [ :each | each name = aName ] ifNone: aBlock
]

{ #category : 'private' }
SkKit class >> named: aName maxHp: hp initiative: anInteger maxMp: mp spells: someSpells [
	"Only the kits of my class side exist: a character names its kit, and the arena looks it up by that name."

	^ self new
		  setName: aName
		  maxHp: hp
		  initiative: anInteger
		  maxMp: mp
		  spells: someSpells
]

{ #category : 'spells' }
SkKit class >> prayer [

	^ (SkSpell
		   named: 'Prayer'
		   cost: 5
		   range: 0
		   to: 2
		   heal: 3) withArea: 1
]

{ #category : 'spells' }
SkKit class >> quicken [

	^ (SkSpell
		   named: 'Quicken'
		   cost: 2
		   range: 0
		   to: 3
		   damage: 0) withStatus: (SkStatus haste: 2 turns: 1)
]

{ #category : 'spells' }
SkKit class >> rampart [

	^ (SkSpell
		   named: 'Rampart'
		   cost: 3
		   range: 1
		   to: 2
		   damage: 0) laying: SkGround rampart
]

{ #category : 'kits' }
SkKit class >> ranger [

	^ (self
		   named: 'Ranger'
		   maxHp: 14
		   initiative: 9
		   maxMp: 3
		   spells: {
				   self arrow.
				   self snipe.
				   self volley.
				   self repel.
				   self hook })
		  standardBuild: (SkBuild spells: #( 'Arrow' 'Snipe' 'Repel' ) attributes: {
						   (#vitality -> 2).
						   (#power -> 1).
						   (#reach -> 1) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> renew [

	^ (SkSpell
		   named: 'Renew'
		   cost: 3
		   range: 0
		   to: 3
		   damage: 0) withStatus: (SkStatus regen: 3 turns: 3)
]

{ #category : 'spells' }
SkKit class >> repel [

	^ (SkSpell
		   named: 'Repel'
		   cost: 3
		   range: 1
		   to: 3
		   damage: 2) withPush: 1
]

{ #category : 'spells' }
SkKit class >> rescue [

	^ (SkSpell
		   named: 'Rescue'
		   cost: 3
		   range: 2
		   to: 4
		   damage: 0) withPull: 2
]

{ #category : 'kits' }
SkKit class >> rogue [

	^ (self
		   named: 'Rogue'
		   maxHp: 14
		   initiative: 11
		   maxMp: 4
		   spells: {
				   self stab.
				   self venom.
				   self shadowstep.
				   self cripple.
				   self ambush })
		  standardBuild: (SkBuild spells: #( 'Stab' 'Venom' 'Shadowstep' ) attributes: {
						   (#vitality -> 2).
						   (#power -> 2) });
		  yourself
]

{ #category : 'kits' }
SkKit class >> sapper [

	^ (self
		   named: 'Sapper'
		   maxHp: 13
		   initiative: 7
		   maxMp: 3
		   spells: {
				   self bomb.
				   self snare.
				   self firebomb.
				   self acid.
				   self blast })
		  standardBuild: (SkBuild spells: #( 'Bomb' 'Snare' 'Acid' ) attributes: {
						   (#vitality -> 2).
						   (#power -> 1).
						   (#reach -> 1) });
		  yourself
]

{ #category : 'spells' }
SkKit class >> secondWind [

	^ SkSpell
		  named: 'Second Wind'
		  cost: 3
		  range: 0
		  to: 0
		  heal: 5
]

{ #category : 'spells' }
SkKit class >> shadowstep [

	^ SkSpell
		  leapNamed: 'Shadowstep'
		  cost: 2
		  range: 1
		  to: 3
]

{ #category : 'spells' }
SkKit class >> shove [

	^ (SkSpell
		   named: 'Shove'
		   cost: 2
		   range: 1
		   to: 1
		   damage: 2) withPush: 2
]

{ #category : 'spells' }
SkKit class >> smite [

	^ SkSpell
		  named: 'Smite'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 3
]

{ #category : 'spells' }
SkKit class >> snare [

	^ (SkSpell
		   named: 'Snare'
		   cost: 3
		   range: 1
		   to: 3
		   damage: 0) laying: SkGround trap
]

{ #category : 'spells' }
SkKit class >> snipe [

	^ SkSpell
		  named: 'Snipe'
		  cost: 5
		  range: 4
		  to: 7
		  damage: 5
]

{ #category : 'spells' }
SkKit class >> stab [

	^ (SkSpell
		   named: 'Stab'
		   cost: 3
		   range: 1
		   to: 1
		   damage: 4) withBackstab: 4
]

{ #category : 'spells' }
SkKit class >> strike [

	^ SkSpell
		  named: 'Strike'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 5
]

{ #category : 'spells' }
SkKit class >> swarm [

	^ ((SkSpell
		    named: 'Swarm'
		    cost: 5
		    range: 2
		    to: 4
		    damage: 2) withArea: 1) withStatus: (SkStatus poison: 1 turns: 2)
]

{ #category : 'spells' }
SkKit class >> thorns [

	^ (SkSpell
		   named: 'Thorns'
		   cost: 3
		   range: 1
		   to: 4
		   damage: 3) withStatus: (SkStatus rootedFor: 1)
]

{ #category : 'spells' }
SkKit class >> venom [

	^ (SkSpell
		   named: 'Venom'
		   cost: 3
		   range: 1
		   to: 3
		   damage: 1) withStatus: (SkStatus poison: 3 turns: 3)
]

{ #category : 'spells' }
SkKit class >> volley [

	^ (SkSpell
		   named: 'Volley'
		   cost: 5
		   range: 3
		   to: 5
		   damage: 2) withArea: 1
]

{ #category : 'spells' }
SkKit class >> ward [

	^ (SkSpell
		   named: 'Ward'
		   cost: 3
		   range: 0
		   to: 3
		   damage: 0) withStatus: (SkStatus shield: 8 turns: 2)
]

{ #category : 'kits' }
SkKit class >> warrior [

	^ (self
		   named: 'Warrior'
		   maxHp: 20
		   initiative: 6
		   maxMp: 3
		   spells: {
				   self strike.
				   self crush.
				   self shove.
				   self charge.
				   self secondWind })
		  standardBuild: (SkBuild spells: #( 'Strike' 'Shove' 'Charge' ) attributes: {
						   (#vitality -> 2).
						   (#power -> 2) });
		  yourself
]

{ #category : 'fighting' }
SkKit >> fighterNamed: aName team: aSide at: aCell [
	"A new fighter of this kit, with its standard build, ready for a battle."

	^ self
		  fighterNamed: aName
		  team: aSide
		  at: aCell
		  build: standardBuild
]

{ #category : 'fighting' }
SkKit >> fighterNamed: aName team: aSide at: aCell build: aBuild [
	"A new fighter of this kit, as aBuild makes it, ready for a battle. aBuild must follow the rules (see SkBuild>>problemsFor:)."

	| fighter |
	fighter := (SkFighter named: aName team: aSide)
		           kind: name;
		           maxHp: maxHp + (3 * (aBuild pointsIn: #vitality));
		           initiative: initiative + (2 * (aBuild pointsIn: #agility));
		           maxMp: maxMp;
		           position: aCell;
		           yourself.
	aBuild spellNames do: [ :each | fighter addSpell: (aBuild boost: (self spellNamed: each)) ].
	^ fighter
]

{ #category : 'accessing' }
SkKit >> initiative [

	^ initiative
]

{ #category : 'accessing' }
SkKit >> maxHp [

	^ maxHp
]

{ #category : 'accessing' }
SkKit >> maxMp [

	^ maxMp
]

{ #category : 'accessing' }
SkKit >> name [

	^ name
]

{ #category : 'printing' }
SkKit >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'initialization' }
SkKit >> setName: aName maxHp: hp initiative: anInteger maxMp: mp spells: someSpells [

	name := aName.
	maxHp := hp.
	initiative := anInteger.
	maxMp := mp.
	spells := someSpells asArray
]

{ #category : 'accessing' }
SkKit >> spellNamed: aName [

	^ spells detect: [ :each | each name = aName ] ifNone: [
			  self error: ('{1} has no spell named {2}' format: {
						   name.
						   aName }) ]
]

{ #category : 'accessing' }
SkKit >> spells [

	^ spells
]

{ #category : 'accessing' }
SkKit >> standardBuild [
	"The build of a character whose player does not choose one."

	^ standardBuild
]

{ #category : 'initialization' }
SkKit >> standardBuild: aBuild [

	standardBuild := aBuild
]

{ #category : 'accessing' }
SkKit >> summary [
	"What a character of mine starts from and the spells to pick from, in short: 'HP 20, initiative 6, MP 3; Strike, Crush'."

	^ 'HP {1}, initiative {2}, MP {3}; {4}' format: {
			  maxHp.
			  initiative.
			  maxMp.
			  (', ' join: (spells collect: [ :each | each name ])) }
]
