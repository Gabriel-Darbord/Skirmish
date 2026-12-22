"
I am a team of the arena: a name, three to five characters, of whom three fight, and a coach, who chooses them. A player declares me in a class-side method with the pragma <skirmishTeam>, which SkTeam all finds:

	MyTeams class >> blades
		<skirmishTeam>
		^ SkTeam named: 'Blades' characters: {
			  (SkCharacter named: 'Kara' kit: SkKit warrior ai: MyBrute).
			  (SkCharacter named: 'Ilo' kit: SkKit mage ai: SkMageAI).
			  (SkCharacter named: 'Sun' kit: SkKit cleric ai: SkHealerAI) }

named:characters:coach: names a coach class of the player's. A team whose method failed keeps the reason as its failure. problems says what keeps a team from fighting. A team found by its method knows that method, so that the team builder can save it back there.
"
Class {
	#name : 'SkTeam',
	#superclass : 'Object',
	#instVars : [
		'name',
		'characters',
		'failure',
		'method',
		'coach',
		'sharesItsName'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'accessing' }
SkTeam class >> all [
	"Every team declared in the image by a <skirmishTeam> pragma on a unary class-side method, sorted by name (see fromMethods:)."

	^ self fromMethods: ((Pragma allNamed: #skirmishTeam)
			   select: [ :each | each method methodClass isClassSide and: [ each methodSelector numArgs = 0 ] ]
			   thenCollect: [ :each | each method ])
]

{ #category : 'samples' }
SkTeam class >> arcane [
	"Two mages behind a warrior."

	<skirmishTeam>
	^ self named: 'Arcane' characters: {
			  (SkCharacter named: 'Vex' kit: SkKit warrior ai: SkBruteAI).
			  (SkCharacter named: 'Ilo' kit: SkKit mage ai: SkMageAI).
			  (SkCharacter named: 'Nim' kit: SkKit mage ai: SkMageAI) }
]

{ #category : 'samples' }
SkTeam class >> bastion [
	"A guardian who shields, a sapper who bombs and weakens, and a cleric, played by tacticians."

	<skirmishTeam>
	^ self named: 'Bastion' characters: {
			  (SkCharacter
				   named: 'Tor'
				   kit: SkKit guardian
				   build: (SkBuild spells: #( 'Bash' 'Ward' 'Bulwark' ) attributes: {
							    (#vitality -> 2).
							    (#wisdom -> 2) })
				   ai: SkTacticianAI).
			  (SkCharacter
				   named: 'Pell'
				   kit: SkKit sapper
				   build: (SkBuild spells: #( 'Bomb' 'Acid' 'Firebomb' ) attributes: {
							    (#power -> 2).
							    (#reach -> 2) })
				   ai: SkTacticianAI).
			  (SkCharacter named: 'Ina' kit: SkKit cleric ai: SkTacticianAI) }
]

{ #category : 'house teams' }
SkTeam class >> brawlers [
	"One of each kit, all played by brutes: the mage and the cleric walk up and hit like the warrior."

	<skirmishTeam>
	^ self named: 'Brawlers' characters: {
			  (SkCharacter named: 'Ox' kit: SkKit warrior ai: SkBruteAI).
			  (SkCharacter named: 'Moth' kit: SkKit mage ai: SkBruteAI).
			  (SkCharacter named: 'Nell' kit: SkKit cleric ai: SkBruteAI) }
]

{ #category : 'house teams' }
SkTeam class >> farShots [
	"Two rangers and a mage who hit from afar and step back, played by kiters."

	<skirmishTeam>
	^ self named: 'Far shots' characters: {
			  (SkCharacter named: 'Ash' kit: SkKit ranger ai: SkKiterAI).
			  (SkCharacter
				   named: 'Lune'
				   kit: SkKit mage
				   build: (SkBuild spells: #( 'Bolt' 'Lance' 'Blink' ) attributes: {
							    (#vitality -> 2).
							    (#reach -> 2) })
				   ai: SkKiterAI).
			  (SkCharacter named: 'Teal' kit: SkKit ranger ai: SkKiterAI) }
]

{ #category : 'rules' }
SkTeam class >> fightersPerTeam [
	"How many characters of a team fight a match."

	^ 3
]

{ #category : 'private' }
SkTeam class >> fromMethod: aMethod [
	"The team aMethod answers, or one that says why it gives none. A team whose problems cannot be told, as when one of its parts was made without its instance creation method, gives none either. Either way, the team knows aMethod."

	| team |
	team := TacDeclaration
		        valueOf: aMethod
		        ifFailed: [ :reason |
		        ^ (self named: aMethod printString failure: aMethod printString , ' ' , reason) setMethod: aMethod ].
	(team isKindOf: self) ifFalse: [
		^ (self named: aMethod printString failure: aMethod printString , ' answers no team') setMethod: aMethod ].
	[ team problems ]
		on: Error
		do: [ :error |
				^ (self
					   named: aMethod printString
					   failure: aMethod printString , ' answers a team that cannot be checked: ' , error description) setMethod: aMethod ].
	^ team setMethod: aMethod
]

{ #category : 'private' }
SkTeam class >> fromMethods: someMethods [
	"The teams someMethods answer, sorted by name. A method that fails, takes too long or answers no team gives a team that cannot fight, named after the method. Two teams of the same name cannot fight either: a name chooses a team."

	| teams |
	teams := someMethods collect: [ :each | self fromMethod: each ] as: Array.
	^ (TacDeclaration withUniqueNames: teams else: [ :each | each sharingItsName ]) sort: [ :a :b | a name <= b name ]
]

{ #category : 'samples' }
SkTeam class >> guild [
	"Five characters, of whom three fight, and a coach who bans healers: a team with reserves."

	<skirmishTeam>
	^ self
		  named: 'Guild'
		  characters: {
				  (SkCharacter named: 'Rune' kit: SkKit warrior ai: SkTacticianAI).
				  (SkCharacter named: 'Isa' kit: SkKit mage ai: SkTacticianAI).
				  (SkCharacter named: 'Olm' kit: SkKit cleric ai: SkTacticianAI).
				  (SkCharacter named: 'Birk' kit: SkKit ranger ai: SkKiterAI).
				  (SkCharacter named: 'Saga' kit: SkKit rogue ai: SkRusherAI) }
		  coach: SkHeadhunterCoach
]

{ #category : 'house teams' }
SkTeam class >> houseTeams [
	"The teams the game comes with, from the weakest to the strongest, as their ratings told when they were chosen (see SkLadder)."

	^ {
		  self recruits.
		  self brawlers.
		  self stampede.
		  self trio.
		  self farShots.
		  self shell.
		  self snares.
		  self phalanx }
]

{ #category : 'samples' }
SkTeam class >> hunters [
	"Three rangers who shoot and step back, played by the mage's AI."

	<skirmishTeam>
	^ self named: 'Hunters' characters: {
			  (SkCharacter named: 'Fen' kit: SkKit ranger ai: SkMageAI).
			  (SkCharacter
				   named: 'Rook'
				   kit: SkKit ranger
				   build: (SkBuild spells: #( 'Arrow' 'Volley' 'Hook' ) attributes: {
							    (#power -> 2).
							    (#reach -> 2) })
				   ai: SkMageAI).
			  (SkCharacter
				   named: 'Wren'
				   kit: SkKit ranger
				   build: (SkBuild spells: #( 'Arrow' 'Snipe' 'Repel' ) attributes: {
							    (#power -> 2).
							    (#vitality -> 2) })
				   ai: SkMageAI) }
]

{ #category : 'samples' }
SkTeam class >> ironWall [
	"Two warriors and a cleric who keeps them standing."

	<skirmishTeam>
	^ self named: 'Iron wall' characters: {
			  (SkCharacter named: 'Bran' kit: SkKit warrior ai: SkBruteAI).
			  (SkCharacter named: 'Hild' kit: SkKit warrior ai: SkBruteAI).
			  (SkCharacter named: 'Oda' kit: SkKit cleric ai: SkHealerAI) }
]

{ #category : 'rules' }
SkTeam class >> maxCharacters [
	"How many characters a team may have, its reserves included."

	^ 5
]

{ #category : 'instance creation' }
SkTeam class >> named: aName characters: someCharacters [
	"A team of someCharacters with the plain coach (see named:characters:coach:)."

	^ self named: aName characters: someCharacters coach: SkCoach
]

{ #category : 'instance creation' }
SkTeam class >> named: aName characters: someCharacters coach: aCoachClass [
	"A team of someCharacters, each made with SkCharacter named:kit:ai: or named:kit:build:ai:, whose drafts aCoachClass, a subclass of SkCoach, plays. A team's method that breaks this fails, and says why."

	(aName isString and: [ aName isNotEmpty ]) ifFalse: [ ^ self error: 'A team''s name is a string that is not empty' ].
	(someCharacters isCollection and: [ someCharacters allSatisfy: [ :each | each class == SkCharacter ] ]) ifFalse: [
		^ self error: 'A team''s characters are made with SkCharacter named:kit:ai:' ].
	(SkCoach all includes: aCoachClass) ifFalse: [ ^ self error: 'A team''s coach is SkCoach or a subclass of it' ].
	^ self new
		  setName: aName characters: someCharacters failure: '';
		  setCoach: aCoachClass;
		  yourself
]

{ #category : 'instance creation' }
SkTeam class >> named: aName failure: aReason [
	"A team whose method failed: it cannot fight, and says why."

	^ self new setName: aName characters: #(  ) failure: aReason
]

{ #category : 'house teams' }
SkTeam class >> phalanx [
	"Three warriors played by tacticians."

	<skirmishTeam>
	^ self named: 'Phalanx' characters: {
			  (SkCharacter named: 'Ajax' kit: SkKit warrior ai: SkTacticianAI).
			  (SkCharacter named: 'Brun' kit: SkKit warrior ai: SkTacticianAI).
			  (SkCharacter named: 'Cato' kit: SkKit warrior ai: SkTacticianAI) }
]

{ #category : 'house teams' }
SkTeam class >> recruits [
	"Points and spells spent on what does not help them, played by brutes: the bottom of the ladder."

	<skirmishTeam>
	^ self named: 'Recruits' characters: {
			  (SkCharacter
				   named: 'Pip'
				   kit: SkKit warrior
				   build: (SkBuild spells: #( 'Second Wind' 'Shove' 'Charge' ) attributes: {
							    (#reach -> 2).
							    (#wisdom -> 2) })
				   ai: SkBruteAI).
			  (SkCharacter
				   named: 'Tam'
				   kit: SkKit mage
				   build: (SkBuild spells: #( 'Gust' 'Blink' 'Lance' ) attributes: {
							    (#agility -> 2).
							    (#wisdom -> 2) })
				   ai: SkBruteAI).
			  (SkCharacter
				   named: 'Bo'
				   kit: SkKit cleric
				   build: (SkBuild spells: #( 'Rescue' 'Judgment' 'Smite' ) attributes: { (#reach -> 2) })
				   ai: SkBruteAI) }
]

{ #category : 'samples' }
SkTeam class >> samples [
	"Three teams the game comes with, for the tests of the arena. The other teams in my 'samples' protocol show more ways to build a team; some were house teams once."

	^ {
		  self ironWall.
		  self arcane.
		  self trio }
]

{ #category : 'samples' }
SkTeam class >> shadows [
	"Two rogues who go for the back, and a druid who roots and poisons, played by tacticians."

	<skirmishTeam>
	^ self named: 'Shadows' characters: {
			  (SkCharacter named: 'Vis' kit: SkKit rogue ai: SkTacticianAI).
			  (SkCharacter
				   named: 'Nyx'
				   kit: SkKit rogue
				   build: (SkBuild spells: #( 'Stab' 'Ambush' 'Shadowstep' ) attributes: {
							    (#power -> 2).
							    (#agility -> 2) })
				   ai: SkTacticianAI).
			  (SkCharacter
				   named: 'Moss'
				   kit: SkKit druid
				   build: (SkBuild spells: #( 'Thorns' 'Renew' 'Swarm' ) attributes: {
							    (#vitality -> 2).
							    (#wisdom -> 2) })
				   ai: SkTacticianAI) }
]

{ #category : 'house teams' }
SkTeam class >> shell [
	"Two guardians who shield and a cleric who heals, keeping together, played by turtles."

	<skirmishTeam>
	^ self named: 'Shell' characters: {
			  (SkCharacter
				   named: 'Holt'
				   kit: SkKit guardian
				   build: (SkBuild spells: #( 'Bash' 'Ward' 'Bulwark' ) attributes: {
							    (#vitality -> 2).
							    (#wisdom -> 2) })
				   ai: SkTurtleAI).
			  (SkCharacter named: 'Sage' kit: SkKit cleric ai: SkTurtleAI).
			  (SkCharacter
				   named: 'Bram'
				   kit: SkKit guardian
				   build: (SkBuild spells: #( 'Bash' 'Ward' 'Haul' ) attributes: {
							    (#vitality -> 2).
							    (#power -> 2) })
				   ai: SkTurtleAI) }
]

{ #category : 'house teams' }
SkTeam class >> snares [
	"Two sappers who lay traps and fire, and a druid who lays bramble, played by trappers."

	<skirmishTeam>
	^ self named: 'Snares' characters: {
			  (SkCharacter
				   named: 'Tink'
				   kit: SkKit sapper
				   build: (SkBuild spells: #( 'Bomb' 'Snare' 'Firebomb' ) attributes: {
							    (#power -> 2).
							    (#reach -> 2) })
				   ai: SkTrapperAI).
			  (SkCharacter
				   named: 'Wick'
				   kit: SkKit sapper
				   build: (SkBuild spells: #( 'Snare' 'Acid' 'Blast' ) attributes: {
							    (#vitality -> 2).
							    (#power -> 2) })
				   ai: SkTrapperAI).
			  (SkCharacter named: 'Fern' kit: SkKit druid ai: SkTrapperAI) }
]

{ #category : 'house teams' }
SkTeam class >> stampede [
	"A warrior and two rogues who charge, played by rushers."

	<skirmishTeam>
	^ self named: 'Stampede' characters: {
			  (SkCharacter
				   named: 'Grit'
				   kit: SkKit warrior
				   build: (SkBuild spells: #( 'Strike' 'Crush' 'Charge' ) attributes: {
							    (#vitality -> 2).
							    (#power -> 2) })
				   ai: SkRusherAI).
			  (SkCharacter
				   named: 'Lash'
				   kit: SkKit rogue
				   build: (SkBuild spells: #( 'Stab' 'Ambush' 'Shadowstep' ) attributes: {
							    (#power -> 2).
							    (#agility -> 2) })
				   ai: SkRusherAI).
			  (SkCharacter
				   named: 'Fang'
				   kit: SkKit rogue
				   build: (SkBuild spells: #( 'Stab' 'Cripple' 'Shadowstep' ) attributes: {
							    (#power -> 2).
							    (#agility -> 2) })
				   ai: SkRusherAI) }
]

{ #category : 'samples' }
SkTeam class >> trio [
	"One of each kit."

	<skirmishTeam>
	^ self named: 'Trio' characters: {
			  (SkCharacter named: 'Kara' kit: SkKit warrior ai: SkBruteAI).
			  (SkCharacter named: 'Sol' kit: SkKit mage ai: SkMageAI).
			  (SkCharacter named: 'Mira' kit: SkKit cleric ai: SkHealerAI) }
]

{ #category : 'samples' }
SkTeam class >> vanguard [
	"Two warriors and a cleric played by tacticians."

	<skirmishTeam>
	^ self named: 'Vanguard' characters: {
			  (SkCharacter named: 'Dane' kit: SkKit warrior ai: SkTacticianAI).
			  (SkCharacter named: 'Gord' kit: SkKit warrior ai: SkTacticianAI).
			  (SkCharacter named: 'Faye' kit: SkKit cleric ai: SkTacticianAI) }
]

{ #category : 'initialization' }
SkTeam >> beSharingItsName [

	sharesItsName := true
]

{ #category : 'testing' }
SkTeam >> canFight [

	^ self problems isEmpty
]

{ #category : 'accessing' }
SkTeam >> characters [

	^ characters
]

{ #category : 'accessing' }
SkTeam >> coach [
	"The class of the coach who plays my drafts."

	^ coach
]

{ #category : 'testing' }
SkTeam >> hasFailed [
	"Whether my method gave no team: then I have no characters, and my problems say why."

	^ failure isNotEmpty
]

{ #category : 'testing' }
SkTeam >> hasReserves [
	"Whether I have more characters than fight a match: then the other side bans one, and my coach picks among the others."

	^ characters size > self class fightersPerTeam
]

{ #category : 'initialization' }
SkTeam >> initialize [

	super initialize.
	coach := SkCoach.
	sharesItsName := false
]

{ #category : 'accessing' }
SkTeam >> method [
	"The method that declares me, or nil when I was made otherwise."

	^ method
]

{ #category : 'accessing' }
SkTeam >> name [

	^ name
]

{ #category : 'printing' }
SkTeam >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'checking' }
SkTeam >> problems [
	"What keeps me from fighting, for a person to read. Empty when I can fight."

	| problems names |
	failure ifNotEmpty: [ ^ { failure } ].
	sharesItsName ifTrue: [ ^ { ('Two teams are named {1}' format: { name }) } ].
	problems := OrderedCollection new.
	(characters size between: self class fightersPerTeam and: self class maxCharacters) ifFalse: [
			problems add: ('A team has {1} to {2} characters, not {3}' format: {
						 self class fightersPerTeam.
						 self class maxCharacters.
						 characters size }) ].
	characters do: [ :each | problems addAll: each problems ].
	names := Bag withAll: (characters collect: [ :each | each name ]).
	names asSet do: [ :each |
		(names occurrencesOf: each) > 1 ifTrue: [ problems add: ('Two characters are named {1}' format: { each }) ] ].
	^ problems asArray
]

{ #category : 'initialization' }
SkTeam >> setCoach: aCoachClass [

	coach := aCoachClass
]

{ #category : 'private' }
SkTeam >> setMethod: aMethod [

	method := aMethod
]

{ #category : 'initialization' }
SkTeam >> setName: aName characters: someCharacters failure: aString [

	name := aName.
	characters := someCharacters asArray.
	failure := aString
]

{ #category : 'private' }
SkTeam >> sharingItsName [
	"A copy of me that cannot fight, because another team has my name too: a name chooses a team. The builder can still edit it, to rename it."

	^ self copy beSharingItsName
]

{ #category : 'printing' }
SkTeam >> summary [
	"The kits of my characters, their AIs, and my coach if it is not the plain one, in short: 'Warrior, Warrior, Cleric; SkTacticianAI'."

	^ '{1}; {2}{3}' format: {
			  (', ' join: (characters collect: [ :each | each kitName asString ])).
			  (', ' join: (characters collect: [ :each | each aiClass printString ] as: Set) sorted).
			  (coach == SkCoach
				   ifTrue: [ '' ]
				   ifFalse: [ '; coach ' , coach printString ]) }
]
