"
I am a way for a team to win a battle, other than being the last one standing. I am data: a battle owns me, and the copy an AI reads has me too (SkTurn>>aims).

	SkFallAim team: #red fighter: 'Vargo'.
	SkReachAim team: #red fighter: 'Nessa' cells: { 15@5 } place: 'the gate'.
	SkHoldOutAim team: #blue round: 8

The battle ends as soon as isMetIn: answers true, after any action, or when a round ends and isMetAtEndOfRoundIn: does. I never change.
"
Class {
	#name : 'SkAim',
	#superclass : 'Object',
	#instVars : [
		'team'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'testing' }
SkAim >> asks: aFighter [
	"Whether aFighter is one who may meet me by going to my cells."

	^ false
]

{ #category : 'accessing' }
SkAim >> cells [
	"The cells one of my fighters must stand on: none for most aims."

	^ #(  )
]

{ #category : 'checking' }
SkAim >> check: aBoolean else: aReason [

	aBoolean ifFalse: [
			self error: ('The aim to {1} is wrong: {2}' format: {
						 (self orderFor: team).
						 aReason }) ]
]

{ #category : 'checking' }
SkAim >> checkIn: aBattle [
	"Fail unless aBattle, which is about to start, can end on me: my team fights in it, and I am not met yet."

	self check: (aBattle teams includes: team) else: 'its team does not fight'.
	self check: (self isMetIn: aBattle) not else: 'it is met before the battle starts'
]

{ #category : 'testing' }
SkAim >> isAbout: aFighter [
	"Whether aFighter is the one I name."

	^ false
]

{ #category : 'testing' }
SkAim >> isMetAtEndOfRoundIn: aBattle [
	"Whether my team wins as the round of aBattle ends."

	^ false
]

{ #category : 'testing' }
SkAim >> isMetIn: aBattle [
	"Whether my team wins now, after an action or the start of a turn."

	^ false
]

{ #category : 'printing' }
SkAim >> orderFor: aTeam [
	"What aTeam must do about me, for a person to read: what I ask of my team, or what the other team must prevent."

	^ aTeam = team
		  ifTrue: [ self orderForMyTeam ]
		  ifFalse: [ self orderForOthers ]
]

{ #category : 'printing' }
SkAim >> orderForMyTeam [

	^ self subclassResponsibility
]

{ #category : 'printing' }
SkAim >> orderForOthers [

	^ self subclassResponsibility
]

{ #category : 'printing' }
SkAim >> outcome [
	"What happened when I am met, for a person to read."

	^ self subclassResponsibility
]

{ #category : 'printing' }
SkAim >> printOn: aStream [

	aStream
		nextPutAll: 'Team ';
		nextPutAll: team;
		nextPutAll: ': ';
		nextPutAll: self orderForMyTeam
]

{ #category : 'reading' }
SkAim >> progressIn: aBattle [
	"How near aBattle is to my end, from 0 to 1, by what fighters did: 0 for an aim that only waits."

	^ 0
]

{ #category : 'initialization' }
SkAim >> setTeam: aTeam [

	team := aTeam
]

{ #category : 'accessing' }
SkAim >> team [
	"The team that wins when I am met."

	^ team
]
