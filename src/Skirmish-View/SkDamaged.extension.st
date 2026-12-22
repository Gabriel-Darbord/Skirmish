Extension { #name : 'SkDamaged' }

{ #category : '*Skirmish-View' }
SkDamaged >> forecastOn: aForecast [

	(aForecast changeOf: fighter) lose: amount
]

{ #category : '*Skirmish-View' }
SkDamaged >> playOn: aBattleView [

	aBattleView showDamage: self
]
