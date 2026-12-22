Extension { #name : 'SkLeaped' }

{ #category : '*Skirmish-View' }
SkLeaped >> forecastOn: aForecast [

	(aForecast changeOf: fighter) move: self isWalk: false
]
