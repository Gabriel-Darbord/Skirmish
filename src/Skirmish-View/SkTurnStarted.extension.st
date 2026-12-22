Extension { #name : 'SkTurnStarted' }

{ #category : '*Skirmish-View' }
SkTurnStarted >> forecastOn: aForecast [

	aForecast endTurn
]

{ #category : '*Skirmish-View' }
SkTurnStarted >> playOn: aBattleView [

	aBattleView showTurnStart: self
]

{ #category : '*Skirmish-View' }
SkTurnStarted >> unseenLine [
	"Everyone knows the turn order, but not the AP and MP of a fighter out of sight: they would tell its statuses."

	^ 'Round {1}: {2} starts the turn' format: {
			  round.
			  fighter name }
]
