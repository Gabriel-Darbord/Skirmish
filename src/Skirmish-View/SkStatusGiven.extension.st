Extension { #name : 'SkStatusGiven' }

{ #category : '*Skirmish-View' }
SkStatusGiven >> forecastOn: aForecast [

	(aForecast changeOf: fighter) getStatus: status kind
]

{ #category : '*Skirmish-View' }
SkStatusGiven >> playOn: aBattleView [

	aBattleView showStatusGiven: self
]
