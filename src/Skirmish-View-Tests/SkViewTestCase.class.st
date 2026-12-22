"
I hold what the view tests share: a duel between Ann and Bob on a small map with water and a hill, both played by people unless a test says otherwise, and the check that a board shows what its battle holds.

    row 1   0 0 0 0      Ann at 1@1, Bob at 3@1
    row 2   0 ~ 2 0      water at 2@2, a hill of height 2 at 3@2
    row 3   0 0 0 0

A view that is not shown ends its slides at once. To see them take time, a test adds the view to `space`, a headless BlSpace, and waits with `space settle`.
"
Class {
	#name : 'SkViewTestCase',
	#superclass : 'BlSpaceTestCase',
	#instVars : [
		'battle',
		'progress',
		'settings'
	],
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'testing' }
SkViewTestCase class >> isAbstract [

	^ self == SkViewTestCase
]

{ #category : 'asserting' }
SkViewTestCase >> assertBoardShowsBattleOf: aView [
	"The board after playing back must equal a board built anew from the battle, in its model and in the badges it draws: the same fighters, statuses, facings and grounds, and the same fighters to come."

	| fresh shown |
	fresh := SkBoardMap battle: aView battle.
	shown := aView board map.
	self assert: (self entitiesOf: shown) equals: (self entitiesOf: fresh).
	self assert: (self badgesDrawnOn: aView board) equals: (fresh entities collect: [ :each | each badgeText ] as: Array) sort.
	shown entities do: [ :each |
			self assert: (shown statusesOf: each name) equals: (fresh statusesOf: each name).
			self assert: (shown facingOf: each name) equals: (fresh facingOf: each name) ].
	self assert: shown arrivalLines asArray equals: fresh arrivalLines asArray.
	shown cellsDo: [ :cell | self assert: (self groundOf: cell on: shown) equals: (self groundOf: cell on: fresh) ]
]

{ #category : 'helpers' }
SkViewTestCase >> badgeOf: aName on: aBoard [
	"The badge aBoard draws for the fighter named aName: the piece that holds a text starting with the name."

	^ aBoard children detect: [ :each |
		  each children anySatisfy: [ :child | (child isKindOf: BlTextElement) and: [ child text asString beginsWith: aName , ' ' ] ] ]
]

{ #category : 'asserting' }
SkViewTestCase >> badgesDrawnOn: aBoard [
	"The texts of the badges aBoard draws, sorted. A badge is the only piece that holds a text element, but for the tags of the notes."

	^ ((aBoard children copyWithoutAll: aBoard noteTags)
		   flatCollect: [ :each |
		   each children select: [ :child | child isKindOf: BlTextElement ] thenCollect: [ :child | child text asString ] ]
		   as: Array) sort
]

{ #category : 'fixtures' }
SkViewTestCase >> bolt [

	^ SkSpell
		  named: 'Bolt'
		  cost: 2
		  range: 1
		  to: 3
		  damage: 2
]

{ #category : 'helpers' }
SkViewTestCase >> buttonsIn: anElement [

	^ anElement allChildrenBreadthFirstSelect: [ :each | each isKindOf: TacButton ]
]

{ #category : 'helpers' }
SkViewTestCase >> choose: aName at: anIndex in: anElement [
	"Choose aName in the dropdown at anIndex among those of anElement, as a click on it in the list does."

	| dropdown |
	dropdown := (self dropdownsIn: anElement) at: anIndex.
	dropdown choose: (dropdown choices detect: [ :each | (dropdown nameOf: each) = aName ])
]

{ #category : 'helpers' }
SkViewTestCase >> chosenIn: anElement [
	"The name of what each dropdown of anElement shows."

	^ (self dropdownsIn: anElement) collect: [ :each | each label ] as: Array
]

{ #category : 'helpers' }
SkViewTestCase >> classOfTeams [
	"Where a test has the team builder save new teams."

	^ #SkTestTeams
]

{ #category : 'helpers' }
SkViewTestCase >> colorOf: aTextElement [

	^ ((aTextElement text attributesAt: 1) detect: [ :each | each isKindOf: BlTextForegroundAttribute ]) paint
]

{ #category : 'helpers' }
SkViewTestCase >> dropdownsIn: anElement [

	^ (anElement allChildrenBreadthFirstSelect: [ :each | each isKindOf: TacDropdown ]) asArray
]

{ #category : 'fixtures' }
SkViewTestCase >> duel [
	"Ann (6 AP, 3 MP, Strike and Bolt) against Bob (4 HP, Strike). Ann plays first. Both are played by people."

	^ self duelWithAnnSpells: {
			  self strike.
			  self bolt }
]

{ #category : 'fixtures' }
SkViewTestCase >> duelInFog [
	"Ann and Bob, played by people, on a strip of 7 by 2 cells where a team sees 2 cells around its fighters, and a beacon lies at 3@1. Ann at 1@1 sees up to 3@1; Bob at 6@1 is out of her sight.
	    row 1   A . o . . B .
	    row 2   . . . . . . ."

	^ self duelInFogWithBobAt: 6 @ 1 sight: 2
]

{ #category : 'fixtures' }
SkViewTestCase >> duelInFogWithBobAt: aCell sight: aNumber [

	| terrain fight |
	terrain := (SkTerrain rows: #( '0000000' '0000000' ))
		           beacons: { (3 @ 1) } sight: aNumber;
		           yourself.
	fight := SkBattle terrain: terrain fighters: {
			         ((SkFighter named: 'Ann' team: #red)
				          maxHp: 12;
				          initiative: 10;
				          position: 1 @ 1;
				          addSpell: self strike;
				          yourself).
			         ((SkFighter named: 'Bob' team: #blue)
				          maxHp: 4;
				          initiative: 5;
				          position: aCell;
				          addSpell: self strike;
				          yourself) }.
	fight fighters do: [ :each | fight control: each name with: TacHumanController new ].
	^ fight
]

{ #category : 'fixtures' }
SkViewTestCase >> duelWithAnnSpells: aCollection [

	| ann fight |
	ann := (SkFighter named: 'Ann' team: #red)
		       maxHp: 12;
		       initiative: 10;
		       position: 1 @ 1;
		       yourself.
	aCollection do: [ :each | ann addSpell: each ].
	fight := SkBattle terrain: (SkTerrain rows: #( '0000' '0~20' '0000' )) fighters: {
			         ann.
			         ((SkFighter named: 'Bob' team: #blue)
				          maxHp: 4;
				          initiative: 5;
				          position: 3 @ 1;
				          addSpell: self strike;
				          yourself) }.
	fight fighters do: [ :each | fight control: each name with: TacHumanController new ].
	^ fight
]

{ #category : 'asserting' }
SkViewTestCase >> entitiesOf: aMap [
	"Answer the name, cell and badge of each entity of aMap, by name."

	^ (aMap entities asArray collect: [ :each |
			   {
				   each name.
				   each position.
				   each badgeText } ]) sort: [ :a :b | a first <= b first ]
]

{ #category : 'building' }
SkViewTestCase >> fireball [

	^ (SkSpell
		   named: 'Fireball'
		   cost: 4
		   range: 1
		   to: 3
		   damage: 3) withArea: 1
]

{ #category : 'helpers' }
SkViewTestCase >> groundOf: aCell on: aBoardMap [
	"The ground aBoardMap shows on aCell, or nil."

	^ aBoardMap groundAt: aCell ifFound: [ :ground | ground ] ifNone: [ nil ]
]

{ #category : 'helpers' }
SkViewTestCase >> labelsIn: anElement [

	^ (anElement allChildrenBreadthFirstSelect: [ :each | each isKindOf: BlTextElement ])
		  collect: [ :each | each text asString ]
		  as: Array
]

{ #category : 'helpers' }
SkViewTestCase >> labelsOfButtonsIn: anElement [

	^ (self buttonsIn: anElement) collect: [ :each | each label ] as: Array
]

{ #category : 'fixtures' }
SkViewTestCase >> mend [

	^ SkSpell
		  named: 'Mend'
		  cost: 2
		  range: 0
		  to: 3
		  heal: 3
]

{ #category : 'helpers' }
SkViewTestCase >> noteTagsOn: aBoard [
	"The texts of the tags of the notes aBoard draws, in the order it draws them."

	^ aBoard noteTags collect: [ :each | each children first text asString ] as: Array
]

{ #category : 'helpers' }
SkViewTestCase >> packageOfTeams [

	^ 'Skirmish-Test-Teams'
]

{ #category : 'helpers' }
SkViewTestCase >> press: aLabel in: anElement [
	"Click the button named aLabel among the children of anElement, as Bloc would on a mouse click."

	((self buttonsIn: anElement) detect: [ :each | each label = aLabel ]) dispatchEvent: BlClickEvent new
]

{ #category : 'helpers' }
SkViewTestCase >> removeClassOfTeams [
	"Remove the class and the package where a test had the team builder save, if it did."

	SkEngineTestCase
		removeClassNamed: self classOfTeams;
		removePackageNamed: self packageOfTeams
]

{ #category : 'helpers' }
SkViewTestCase >> ringsOn: aBoard [
	"The colours of the beacon rings aBoard draws: its only pieces shaped as ellipses."

	^ (aBoard children select: [ :each | each geometry isKindOf: BlEllipseGeometry ] thenCollect: [ :each | each border paint color ])
		  asArray
]

{ #category : 'running' }
SkViewTestCase >> setUp [
	"The player's progress and settings are put aside: a test starts from none, and leaves the player's as they were."

	super setUp.
	progress := SkProgress default.
	SkProgress default: SkProgress new.
	settings := SkBoardSettings default.
	SkBoardSettings default: SkBoardSettings new.
	battle := self duel
]

{ #category : 'fixtures' }
SkViewTestCase >> strike [

	^ SkSpell
		  named: 'Strike'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 5
]

{ #category : 'running' }
SkViewTestCase >> tearDown [

	SkProgress default: progress.
	SkBoardSettings default: settings.
	super tearDown
]

{ #category : 'helpers' }
SkViewTestCase >> veilsOn: aBoard [
	"How many cells aBoard veils with fog."

	^ aBoard children count: [ :each |
		  (each background isKindOf: BlPaintBackground) and: [ each background paint color = SkBoardElement fogColor ] ]
]
