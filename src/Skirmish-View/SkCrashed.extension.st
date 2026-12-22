Extension { #name : 'SkCrashed' }

{ #category : '*Skirmish-View' }
SkCrashed >> forecastOn: aForecast [

	(aForecast changeOf: fighter) suffer: 'crashes'
]

{ #category : '*Skirmish-View' }
SkCrashed >> playOn: aBattleView [

	aBattleView showMishap: 'crash' of: fighter name
]
