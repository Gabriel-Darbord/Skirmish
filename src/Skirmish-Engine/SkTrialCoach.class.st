"
I choose by trying: I play short battles between the line-ups that may meet, and go for the one that ends best for my team.

My team plays with its own AIs. I do not know those of the enemies, so SkTacticianAI plays them. I guess that they field their first characters left. My trials remember each battle I played, by its line-ups: the same one comes back from one question to the next.
"
Class {
	#name : 'SkTrialCoach',
	#superclass : 'SkCoach',
	#instVars : [
		'trials'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'deciding' }
SkTrialCoach >> banIn: aDraft [
	"The enemy without whom my first three do best against the first three enemies left."

	| mine |
	mine := self lineupFrom: #(  ) and: aDraft allies.
	^ aDraft enemies detectMax: [ :each |
		  self worthOf: mine against: (self lineupFrom: #(  ) and: (aDraft enemies copyWithout: each)) in: aDraft ]
]

{ #category : 'initialization' }
SkTrialCoach >> initialize [

	super initialize.
	trials := Dictionary new
]

{ #category : 'private' }
SkTrialCoach >> lineupFrom: somePicks and: someChoices [
	"somePicks, then as many of someChoices as make a line-up."

	^ somePicks asArray , (someChoices first: SkTeam fightersPerTeam - somePicks size)
]

{ #category : 'private' }
SkTrialCoach >> lineupsIn: aDraft [
	"Every line-up I can still field, each in the order of my team."

	| lineups |
	lineups := OrderedCollection new.
	aDraft choices
		combinations: SkTeam fightersPerTeam - aDraft picks size
		atATimeDo: [ :some | lineups add: (aDraft allies select: [ :each | (aDraft picks includes: each) or: [ some includes: each ] ]) ].
	^ lineups
]

{ #category : 'deciding' }
SkTrialCoach >> pickIn: aDraft [
	"The next fighter of the line-up that does best, my picks so far included."

	| theirs best |
	theirs := self lineupFrom: aDraft enemyPicks and: aDraft enemyChoices.
	best := (self lineupsIn: aDraft) detectMax: [ :each | self worthOf: each against: theirs in: aDraft ].
	^ best detect: [ :each | (aDraft picks includes: each) not ]
]

{ #category : 'private' }
SkTrialCoach >> worthOf: someAllies against: someEnemies in: aDraft [
	"The HP my team has left at the end of a trial, less those the enemies have."

	| key |
	key := {
		       someAllies.
		       someEnemies } collect: [ :lineup | lineup collect: [ :each | each name ] ].
	^ trials at: key ifAbsentPut: [
			  | battle |
			  battle := aDraft battleOf: someAllies against: someEnemies playedBy: SkTacticianAI.
			  battle play.
			  battle livingFighters inject: 0 into: [ :sum :each |
					  each team = aDraft side
						  ifTrue: [ sum + each hp ]
						  ifFalse: [ sum - each hp ] ] ]
]
