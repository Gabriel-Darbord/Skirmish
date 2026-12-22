Extension { #name : 'SkAbsorbed' }

{ #category : '*Skirmish-View' }
SkAbsorbed >> forecastOn: aForecast [

	(aForecast changeOf: fighter) absorb: amount
]
