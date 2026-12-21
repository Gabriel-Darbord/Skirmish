"
I hold what the engine's tests share: spells, fighters and battles to build them on.
"
Class {
	#name : 'SkEngineTestCase',
	#superclass : 'TestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'testing' }
SkEngineTestCase class >> isAbstract [

	^ self == SkEngineTestCase
]

{ #category : 'cleaning up' }
SkEngineTestCase class >> removeClassNamed: aName [
	"Remove the class named aName, if there is one, with its methods first: a removed class keeps them, so Pragma allNamed: would still answer their pragmas until a garbage collection. Then do as ClassFactoryForTestCase does: removeFromSystem leaves the name in the Undeclared registry, which would keep the class, obsolete."

	self environment at: aName ifPresent: [ :aClass |
			{
				aClass.
				aClass classSide } do: [ :each | each selectors do: [ :selector | each removeSelector: selector ] ].
			aClass removeFromSystem ].
	self environment undeclaredRegistry removeKey: aName ifAbsent: [ ]
]

{ #category : 'cleaning up' }
SkEngineTestCase class >> removePackageNamed: aName [
	"Remove the package named aName, if there is one, with its classes (see removeClassNamed:)."

	PackageOrganizer default packageNamed: aName ifPresent: [ :package |
			package definedClasses do: [ :each | self removeClassNamed: each name ].
			package removeFromSystem ]
]

{ #category : 'asserting' }
SkEngineTestCase >> assertRejected: events because: aReason [

	self assert: events size equals: 1.
	self assert: events first isRejected.
	self assert: events first reason equals: aReason
]

{ #category : 'building' }
SkEngineTestCase >> battleOn: rows with: fighters [

	^ SkBattle terrain: (SkTerrain rows: rows) fighters: fighters
]

{ #category : 'building' }
SkEngineTestCase >> duelOn: rows [
	"Ann of red at 1@1 against Bob of blue at 3@1, both people at first. Ann plays first."

	^ self battleOn: rows with: {
			  ((self fighter: 'Ann' team: #red at: 1 @ 1)
				   initiative: 2;
				   yourself).
			  ((self fighter: 'Bob' team: #blue at: 3 @ 1)
				   initiative: 1;
				   yourself) }
]

{ #category : 'building' }
SkEngineTestCase >> fighter: aName team: aTeam at: aCell [
	"A fighter with 10 HP, 6 AP, 3 MP, initiative 0 and the Strike spell."

	^ (SkFighter named: aName team: aTeam)
		  position: aCell;
		  addSpell: self strike;
		  yourself
]

{ #category : 'building' }
SkEngineTestCase >> fireball [
	"Range 1 to 4, so that tests may cast it next to the caster; 3 damage around the target."

	^ (SkSpell
		   named: 'Fireball'
		   cost: 4
		   range: 1
		   to: 4
		   damage: 3) withArea: 1
]

{ #category : 'asserting' }
SkEngineTestCase >> linesOf: events [

	^ events collect: [ :each | each printString ] as: Array
]

{ #category : 'building' }
SkEngineTestCase >> mend [
	"A healing spell that reaches the caster's own cell."

	^ SkSpell
		  named: 'Mend'
		  cost: 2
		  range: 0
		  to: 3
		  heal: 3
]

{ #category : 'building' }
SkEngineTestCase >> playedBy: aBlock [
	"A controller whose AI plays each turn with aBlock, which takes the turn and the AI. Each fighter gets its own AI. A turn may take a fifth of a second."

	^ TacAIController making: [ SkBlockAI on: aBlock ] label: 'Block AI' timeLimit: 200 milliSeconds
]

{ #category : 'building' }
SkEngineTestCase >> strike [

	^ SkSpell
		  named: 'Strike'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 4
]
