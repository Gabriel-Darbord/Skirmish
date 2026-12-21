"
I am a build: what a player chooses for a character within its class (its kit): three of the kit's five spells, and up to four points of attributes, two at most in each.

	SkBuild spells: #( 'Strike' 'Shove' 'Charge' ) attributes: { #vitality -> 2. #power -> 2 }

Each point of vitality gives 3 max HP; of power, 1 damage on spells that deal damage; of wisdom, 1 healing on spells that heal; of agility, 2 initiative; of reach, 1 maximum range on spells that reach 2 cells or more. The kit makes the fighter with these bonuses: a battle never sees me. problemsFor: says what breaks the rules.
"
Class {
	#name : 'SkBuild',
	#superclass : 'Object',
	#instVars : [
		'spellNames',
		'attributes'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'rules' }
SkBuild class >> attributeNames [

	^ #( #vitality #power #wisdom #agility #reach )
]

{ #category : 'rules' }
SkBuild class >> maxPointsPerAttribute [

	^ 2
]

{ #category : 'rules' }
SkBuild class >> points [
	"The points of attributes a build may spend."

	^ 4
]

{ #category : 'instance creation' }
SkBuild class >> spells: someSpellNames attributes: someAssociations [
	"someSpellNames are strings; someAssociations give each attribute its points, as #power -> 2. Whether they follow the rules of a kit, problemsFor: says. I keep copies of them, so that a change to the collections given changes nothing in me."

	(someSpellNames isCollection and: [ someSpellNames isString not and: [ someSpellNames allSatisfy: [ :each | each isString ] ] ])
		ifFalse: [ ^ self error: 'A build''s spells are a collection of spell names' ].
	(someAssociations isCollection and: [
		 someAssociations allSatisfy: [ :each | each isAssociation and: [ each key isSymbol and: [ each value class == SmallInteger ] ] ] ])
		ifFalse: [ ^ self error: 'A build''s attributes are associations such as #power -> 2' ].
	^ self new
		  setSpellNames: (someSpellNames collect: [ :each | String withAll: each ] as: Array)
		  attributes: (someAssociations collect: [ :each | each key asSymbol -> each value ] as: Array)
]

{ #category : 'rules' }
SkBuild class >> spellsPerCharacter [

	^ 3
]

{ #category : 'accessing' }
SkBuild >> attributes [
	"The points given to each attribute, as associations such as #power -> 2."

	^ attributes
]

{ #category : 'fighting' }
SkBuild >> boost: aSpell [
	"aSpell as my attributes make it."

	^ aSpell withBonusDamage: (self pointsIn: #power) heal: (self pointsIn: #wisdom) range: (self pointsIn: #reach)
]

{ #category : 'accessing' }
SkBuild >> pointsIn: anAttribute [
	"The points spent in anAttribute, such as #power."

	^ attributes inject: 0 into: [ :sum :each |
			  each key = anAttribute
				  ifTrue: [ sum + each value ]
				  ifFalse: [ sum ] ]
]

{ #category : 'accessing' }
SkBuild >> pointsSpent [

	^ attributes inject: 0 into: [ :sum :each | sum + each value ]
]

{ #category : 'printing' }
SkBuild >> printOn: aStream [

	aStream nextPutAll: (', ' join: spellNames).
	self class attributeNames select: [ :each | (self pointsIn: each) > 0 ] thenDo: [ :each |
			aStream
				nextPutAll: '; ';
				nextPutAll: each;
				space;
				print: (self pointsIn: each) ]
]

{ #category : 'checking' }
SkBuild >> problemsFor: aKit [
	"What breaks the rules of builds for a character of aKit, for a person to read, each fault once. Empty when nothing does."

	| rules |
	rules := self class.
	^ Array streamContents: [ :stream |
			  spellNames size = rules spellsPerCharacter ifFalse: [
					  stream nextPut: ('A build has {1} spells, not {2}' format: {
								   rules spellsPerCharacter.
								   spellNames size }) ].
			  spellNames asSet size = spellNames size ifFalse: [ stream nextPut: 'A build names a spell twice' ].
			  spellNames asOrderedCollection removeDuplicates do: [ :each |
					  (aKit spells anySatisfy: [ :spell | spell name = each ]) ifFalse: [
							  stream nextPut: ('{1} has no spell named {2}' format: {
										   aKit name.
										   each }) ] ].
			  attributes do: [ :each |
				  (rules attributeNames includes: each key) ifFalse: [
					  stream nextPut: ('There is no attribute named {1}' format: { each key }) ] ].
			  rules attributeNames do: [ :each |
					  (self pointsIn: each) > rules maxPointsPerAttribute ifTrue: [
							  stream nextPut: ('{1} has {2} points, more than {3}' format: {
										   each.
										   (self pointsIn: each).
										   rules maxPointsPerAttribute }) ] ].
			  (attributes allSatisfy: [ :each | each value >= 0 ]) ifFalse: [ stream nextPut: 'A build spends no negative points' ].
			  self pointsSpent > rules points ifTrue: [
					  stream nextPut: ('A build spends {1} points, more than {2}' format: {
								   self pointsSpent.
								   rules points }) ] ]
]

{ #category : 'initialization' }
SkBuild >> setSpellNames: someSpellNames attributes: someAssociations [

	spellNames := someSpellNames.
	attributes := someAssociations
]

{ #category : 'accessing' }
SkBuild >> spellNames [

	^ spellNames
]
