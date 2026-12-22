Extension { #name : 'SkFell' }

{ #category : '*Skirmish-View' }
SkFell >> forecastOn: aForecast [

	(aForecast changeOf: fighter) suffer: 'falls'
]

{ #category : '*Skirmish-View' }
SkFell >> playOn: aBattleView [

	aBattleView showMishap: 'fall' of: fighter name
]
