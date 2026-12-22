Extension { #name : 'SkDied' }

{ #category : '*Skirmish-View' }
SkDied >> forecastOn: aForecast [

	(aForecast changeOf: fighter) die
]

{ #category : '*Skirmish-View' }
SkDied >> isKnownBy: aTeam [

	^ true
]

{ #category : '*Skirmish-View' }
SkDied >> isShownOn: aBoardMap [
	"Everyone knows who is dead."

	^ true
]

{ #category : '*Skirmish-View' }
SkDied >> playOn: aBattleView [

	aBattleView showDeath: self
]
