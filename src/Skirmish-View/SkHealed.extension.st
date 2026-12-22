Extension { #name : 'SkHealed' }

{ #category : '*Skirmish-View' }
SkHealed >> forecastOn: aForecast [

	(aForecast changeOf: fighter) gain: amount
]

{ #category : '*Skirmish-View' }
SkHealed >> playOn: aBattleView [

	aBattleView showHealing: self
]
