Extension { #name : 'SkTurnStarted' }

{ #category : '*Skirmish-View' }
SkTurnStarted >> forecastOn: aForecast [

	aForecast endTurn
]

{ #category : '*Skirmish-View' }
SkTurnStarted >> logLine [

	^ 'Round {1}: {2}' format: {
			  round.
			  fighter name }
]

{ #category : '*Skirmish-View' }
SkTurnStarted >> playOn: aBattleView [

	aBattleView showTurnStart: self
]

{ #category : '*Skirmish-View' }
SkTurnStarted >> unseenLine [
	"Everyone knows the turn order."

	^ self logLine
]
