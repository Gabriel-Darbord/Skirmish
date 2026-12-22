"
I tell about the fighter a person points at: its name, class and side, its HP, AP and MP, its statuses and its spells. I lie over the board and let the pointer through.

	SkFighterCard of: aFighter hp: 12 ap: 6 mp: 3
"
Class {
	#name : 'SkFighterCard',
	#superclass : 'BlElement',
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkFighterCard class >> linesOf: aFighter hp: aNumberOrNil ap: anAp mp: anMp [

	| title |
	title := '{1}, {2} ({3})' format: {
			         aFighter name.
			         aFighter kind.
			         aFighter team }.
	aNumberOrNil ifNil: [
			^ {
				  title.
				  'Out of sight' } ].
	^ {
		  title.
		  ('HP {1} of {2}, {3} AP, {4} MP' format: {
				   aNumberOrNil.
				   aFighter maxHp.
				   anAp.
				   anMp }) } , (aFighter statuses collect: [ :each | each printString ])
]

{ #category : 'instance creation' }
SkFighterCard class >> of: aFighter hp: aNumberOrNil ap: anAp mp: anMp [
	"The card of aFighter, which has aNumberOrNil HP left, or nil when the side shown does not see it: its HP and statuses are then unknown. anAp and anMp are what it has to spend."

	^ self new
		  setLines: (self
				   linesOf: aFighter
				   hp: aNumberOrNil
				   ap: anAp
				   mp: anMp)
		  spells: (aFighter spells collect: [ :each | each printString ])
]

{ #category : 'initialization' }
SkFighterCard >> initialize [

	super initialize.
	self
		layout: (BlLinearLayout vertical cellSpacing: 2);
		padding: (BlInsets all: 8);
		position: 10 @ 52;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		background: (Color
				 r: 0.07
				 g: 0.07
				 b: 0.09
				 alpha: 0.88);
		border: (BlBorder paint: (Color r: 0.4 g: 0.4 b: 0.5) width: 1);
		constraintsDo: [ :c |
				c horizontal fitContent.
				c vertical fitContent ];
		preventMeAndChildrenMouseEvents
]

{ #category : 'accessing' }
SkFighterCard >> lines [

	^ children collect: [ :each | each text asString ] as: Array
]

{ #category : 'initialization' }
SkFighterCard >> setLines: someLines spells: moreLines [
	"The spells are dimmer than what changes during the fight."

	self
		addChildren: (someLines collect: [ :each | SkBattlePanel newLabel: each ]);
		addChildren: (moreLines collect: [ :each | SkBattlePanel newLabel: each color: SkBattlePanel noteColor ])
]
