Extension { #name : 'SkPushed' }

{ #category : '*Skirmish-View' }
SkPushed >> forecastOn: aForecast [

	(aForecast changeOf: fighter) move: self isWalk: false
]
