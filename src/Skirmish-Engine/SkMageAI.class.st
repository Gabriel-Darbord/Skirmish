"
I cast area spells where they hit more enemies than allies, and other damaging spells at the weakest enemy in reach. Then I step back from an enemy within 2 cells, or walk toward the nearest enemy when none is in range, and cast again if I can. I am a sample to read and to beat.
"
Class {
	#name : 'SkMageAI',
	#superclass : 'SkAI',
	#category : 'Skirmish-Engine-Sample AIs',
	#package : 'Skirmish-Engine',
	#tag : 'Sample AIs'
}

{ #category : 'private' }
SkMageAI >> blastIn: aTurn [
	"Cast an area spell at the cell where it hits the most enemies, counting the allies it hits against it, if that count is above 0. Answer whether I cast."

	aTurn spells select: [ :each | each isDamaging and: [ each area > 0 ] ] thenDo: [ :spell |
			| cells best |
			cells := aTurn cellsToCast: spell name.
			cells ifNotEmpty: [
					best := cells detectMax: [ :cell | self gainOf: spell name at: cell in: aTurn ].
					(self gainOf: spell name at: best in: aTurn) > 0 ifTrue: [
							aTurn cast: spell name at: best.
							^ true ] ] ].
	^ false
]

{ #category : 'private' }
SkMageAI >> boltIn: aTurn [
	"Cast a damaging spell without an area at the weakest enemy in reach. Answer whether I cast."

	aTurn spells select: [ :each | each isDamaging and: [ each area = 0 ] ] thenDo: [ :spell |
			| targets |
			targets := aTurn inReachOf: spell name among: aTurn enemies.
			targets ifNotEmpty: [
					aTurn cast: spell name on: (aTurn weakest: targets).
					^ true ] ].
	^ false
]

{ #category : 'private' }
SkMageAI >> castAllIn: aTurn [
	"Cast while a cast does some good."

	[ (self blastIn: aTurn) or: [ self boltIn: aTurn ] ] whileTrue
]

{ #category : 'private' }
SkMageAI >> gainOf: aSpellName at: aCell in: aTurn [
	"The enemies a cast at aCell hits, minus the allies it hits, my fighter included."

	^ (aTurn fightersHitBy: aSpellName at: aCell) inject: 0 into: [ :sum :each |
			  (each isEnemyOf: aTurn me)
				  ifTrue: [ sum + 1 ]
				  ifFalse: [ sum - 1 ] ]
]

{ #category : 'playing' }
SkMageAI >> playTurn: aTurn [

	self castAllIn: aTurn.
	self stepIn: aTurn.
	self castAllIn: aTurn
]

{ #category : 'private' }
SkMageAI >> stepIn: aTurn [
	"Step back from an enemy within 2 cells. Else walk toward the nearest enemy if it stands beyond the range of my spells. When I see no enemy, scout."

	| nearest |
	aTurn enemies ifEmpty: [ ^ self scoutIn: aTurn ].
	nearest := aTurn nearest: aTurn enemies.
	(aTurn distanceTo: nearest) <= 2 ifTrue: [ ^ aTurn moveAwayFrom: nearest ].
	(aTurn distanceTo: nearest) > (aTurn spells detectMax: [ :each | each maxRange ]) maxRange ifTrue: [ aTurn moveToward: nearest ]
]
