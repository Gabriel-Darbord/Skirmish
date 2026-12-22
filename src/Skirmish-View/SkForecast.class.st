"
I am what an action would do, for a person to see before they decide: a SkForecastChange for each fighter it would touch, in the order it would.

I read the events the battle foresees for the action (TacBattle>>foresee:). Each event tells me its part with a `forecastOn:` extension method, as it plays on a view with `playOn:`. I stop where the turn ends: what comes next is not the action's doing.

	SkForecast of: (aBattle foresee: (SkCast fighter: 'Ann' spell: 'Repel' at: 3@1))
"
Class {
	#name : 'SkForecast',
	#superclass : 'Object',
	#instVars : [
		'changes',
		'isTurnOver'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkForecast class >> of: someEvents [

	^ self new setEvents: someEvents
]

{ #category : 'accessing' }
SkForecast >> changeOf: aFighter [

	^ changes at: aFighter name ifAbsentPut: [ SkForecastChange of: aFighter name ]
]

{ #category : 'accessing' }
SkForecast >> changes [
	"What happens to each fighter touched, in the order it is."

	^ changes values
]

{ #category : 'reading' }
SkForecast >> endTurn [
	"What follows is not the action's doing."

	isTurnOver := true
]

{ #category : 'initialization' }
SkForecast >> setEvents: someEvents [

	changes := OrderedDictionary new.
	isTurnOver := false.
	someEvents do: [ :each | isTurnOver ifFalse: [ each forecastOn: self ] ]
]
