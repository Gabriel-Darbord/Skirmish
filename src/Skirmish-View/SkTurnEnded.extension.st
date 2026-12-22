Extension { #name : 'SkTurnEnded' }

{ #category : '*Skirmish-View' }
SkTurnEnded >> forecastOn: aForecast [

	aForecast endTurn
]

{ #category : '*Skirmish-View' }
SkTurnEnded >> isKnownBy: aTeam [

	^ true
]

{ #category : '*Skirmish-View' }
SkTurnEnded >> isShownOn: aBoardMap [
	"Everyone knows the turn order."

	^ true
]

{ #category : '*Skirmish-View' }
SkTurnEnded >> logLine [
	"The next turn starts at once."

	^ nil
]
