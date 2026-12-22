"
My team wins when a fighter of the other team falls: someone to defeat for my team, someone to protect for the other.
"
Class {
	#name : 'SkFallAim',
	#superclass : 'SkAim',
	#instVars : [
		'fighterName'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkFallAim class >> team: aTeam fighter: aName [
	"aTeam wins when the fighter named aName, of the other team, falls."

	^ self new
		  setTeam: aTeam;
		  setFighterName: aName;
		  yourself
]

{ #category : 'checking' }
SkFallAim >> checkIn: aBattle [

	super checkIn: aBattle.
	self
		check: (aBattle fighters anySatisfy: [ :each | each name = fighterName and: [ each team ~= team ] ])
		else: 'no enemy has that name'
]

{ #category : 'testing' }
SkFallAim >> isAbout: aFighter [

	^ aFighter name = fighterName
]

{ #category : 'testing' }
SkFallAim >> isMetIn: aBattle [
	"A copy of a battle in fog may leave my fighter out: it lives then."

	^ aBattle fighters anySatisfy: [ :each | each name = fighterName and: [ each isAlive not ] ]
]

{ #category : 'printing' }
SkFallAim >> orderForMyTeam [

	^ 'defeat ' , fighterName
]

{ #category : 'printing' }
SkFallAim >> orderForOthers [

	^ 'keep {1} alive' format: { fighterName }
]

{ #category : 'printing' }
SkFallAim >> outcome [

	^ fighterName , ' fell'
]

{ #category : 'reading' }
SkFallAim >> progressIn: aBattle [
	"The part of its HP my fighter lost."

	^ aBattle fighters
		  detect: [ :each | each name = fighterName ]
		  ifFound: [ :fighter | 1 - (fighter hp / fighter maxHp) ]
		  ifNone: [ 0 ]
]

{ #category : 'initialization' }
SkFallAim >> setFighterName: aName [

	fighterName := aName
]
