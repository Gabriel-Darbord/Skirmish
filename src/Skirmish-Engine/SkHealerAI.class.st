"
I heal the most hurt fighter of my team in reach, my own fighter included. Below half its HP, my fighter steps back from the nearest enemy; else it walks toward the nearest ally, or toward the nearest enemy when it has no ally left. With nothing to heal, I hit an enemy if I can. I am a sample to read and to beat.
"
Class {
	#name : 'SkHealerAI',
	#superclass : 'SkAI',
	#category : 'Skirmish-Engine-Sample AIs',
	#package : 'Skirmish-Engine',
	#tag : 'Sample AIs'
}

{ #category : 'private' }
SkHealerAI >> healIn: aTurn [
	"Cast a healing spell on the most hurt fighter of my team in reach, by share of its HP. Answer whether I cast."

	aTurn spells select: [ :each | each isHealing ] thenDo: [ :spell |
			| hurt |
			hurt := aTurn inReachOf: spell name among: ((aTurn allies copyWith: aTurn me) select: [ :each | each isHurt ]).
			hurt ifNotEmpty: [
					aTurn cast: spell name on: (hurt detectMin: [ :each | each hp / each maxHp ]).
					^ true ] ].
	^ false
]

{ #category : 'private' }
SkHealerAI >> hitIn: aTurn [
	"Cast a damaging spell at the weakest enemy in reach. Answer whether I cast."

	aTurn spells select: [ :each | each isDamaging ] thenDo: [ :spell |
			| targets |
			targets := aTurn inReachOf: spell name among: aTurn enemies.
			targets ifNotEmpty: [
					aTurn cast: spell name on: (aTurn weakest: targets).
					^ true ] ].
	^ false
]

{ #category : 'playing' }
SkHealerAI >> playTurn: aTurn [

	[ self healIn: aTurn ] whileTrue.
	self stepIn: aTurn.
	[ self healIn: aTurn ] whileTrue.
	[ self hitIn: aTurn ] whileTrue
]

{ #category : 'private' }
SkHealerAI >> stepIn: aTurn [
	"Below half my HP, step back from the nearest enemy. Else walk toward the nearest ally, or toward the nearest enemy when I have no ally left. When I see no enemy and have no ally, scout."

	aTurn enemies ifEmpty: [
		^ aTurn allies ifEmpty: [ self scoutIn: aTurn ] ifNotEmpty: [ :allies | aTurn moveToward: (aTurn nearest: allies) ] ].
	aTurn me hp * 2 < aTurn me maxHp ifTrue: [ ^ aTurn moveAwayFrom: (aTurn nearest: aTurn enemies) ].
	aTurn allies
		ifEmpty: [ aTurn moveToward: (aTurn nearest: aTurn enemies) ]
		ifNotEmpty: [ :allies | aTurn moveToward: (aTurn nearest: allies) ]
]
