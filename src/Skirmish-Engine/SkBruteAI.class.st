"
I hit the weakest enemy in reach with my fighter's first damaging spell, as often as its AP allow. When no enemy is in reach, I walk toward the nearest one first. I am a sample to read and to beat.
"
Class {
	#name : 'SkBruteAI',
	#superclass : 'SkAI',
	#category : 'Skirmish-Engine-Sample AIs',
	#package : 'Skirmish-Engine',
	#tag : 'Sample AIs'
}

{ #category : 'private' }
SkBruteAI >> hitWith: aSpellName in: aTurn [
	"Cast aSpellName on the weakest enemy in reach, if any. Answer whether I cast."

	| targets |
	targets := aTurn inReachOf: aSpellName among: aTurn enemies.
	targets ifEmpty: [ ^ false ].
	aTurn cast: aSpellName on: (aTurn weakest: targets).
	^ true
]

{ #category : 'playing' }
SkBruteAI >> playTurn: aTurn [
	"Hit the nearest enemy with my first damaging spell as often as I can, walking up to it first if I must. When I see no enemy, scout."

	aTurn enemies ifEmpty: [ ^ self scoutIn: aTurn ].
	aTurn spells
		detect: [ :each | each isDamaging ]
		ifFound: [ :attack |
				(self hitWith: attack name in: aTurn) ifFalse: [ aTurn moveToward: (aTurn nearest: aTurn enemies) ].
				[ self hitWith: attack name in: aTurn ] whileTrue ]
		ifNone: [ aTurn moveToward: (aTurn nearest: aTurn enemies) ]
]
