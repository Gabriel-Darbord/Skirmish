"
I test what a person is told of an action before they decide: that each kind of event is read right, and that what is foretold is what happens.
"
Class {
	#name : 'SkForecastTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'asserting' }
SkForecastTest >> assertForecast: aForecast from: aBattle to: anotherBattle [
	"What aForecast tells of each fighter is what changed between the two battles, one action apart."

	aBattle livingFighters do: [ :before |
			| after change |
			after := anotherBattle fighterNamed: before name.
			change := aForecast changes detect: [ :each | each name = before name ] ifNone: [ SkForecastChange of: before name ].
			self assert: before hp - change lost + change gained equals: after hp.
			self assert: change isDying equals: after isAlive not.
			after isAlive ifTrue: [
				self assert: (change trail ifEmpty: [ before position ] ifNotEmpty: [ :trail | trail last ]) equals: after position ] ]
]

{ #category : 'helpers' }
SkForecastTest >> forecastOf: anAction [

	^ SkForecast of: (battle foresee: anAction)
]

{ #category : 'helpers' }
SkForecastTest >> forecastOfCasting: aSpell at: aCell [
	"Ann, at 1@1, casts aSpell. Bob, at 3@1, has 4 HP."

	battle := self duelWithAnnSpells: { aSpell }.
	^ self forecastOf: (SkCast fighter: 'Ann' spell: aSpell name at: aCell)
]

{ #category : 'helpers' }
SkForecastTest >> legalActionsOf: aFighter in: aBattle [
	"Every walk and every cast the battle accepts from aFighter now."

	| actions |
	actions := OrderedCollection new.
	aBattle terrain cellsDo: [ :cell |
			actions add: (SkMove fighter: aFighter name to: cell).
			aFighter spells do: [ :spell | actions add: (SkCast fighter: aFighter name spell: spell name at: cell) ] ].
	^ actions select: [ :each | aBattle isLegal: each ]
]

{ #category : 'tests' }
SkForecastTest >> testACrashAndAFallAreTold [

	| terrain fight forecast |
	forecast := (self forecastOfCasting: (self bolt withPush: 3) at: 3 @ 1) changes first.
	self assert: (forecast text includesSubstring: ', crashes').
	terrain := SkTerrain rows: #( '3300' ).
	fight := SkBattle terrain: terrain fighters: {
			         ((SkFighter named: 'Ann' team: #red)
				          initiative: 2;
				          position: 1 @ 1;
				          addSpell: (self strike withPush: 1);
				          yourself).
			         ((SkFighter named: 'Bob' team: #blue)
				          maxHp: 20;
				          position: 2 @ 1;
				          yourself) }.
	forecast := (SkForecast of: (fight foresee: (SkCast fighter: 'Ann' spell: 'Strike' at: 2 @ 1))) changes first.
	self assert: forecast lost equals: self strike damage + 4.
	self assert: (forecast text endsWith: ', falls')
]

{ #category : 'tests' }
SkForecastTest >> testALeapTellsWhereTheCasterLands [

	| leap |
	leap := (self
		         forecastOfCasting: (SkSpell
				          leapNamed: 'Blink'
				          cost: 2
				          range: 1
				          to: 3)
		         at: 1 @ 3) changes first.
	self assert: leap name equals: 'Ann'.
	self assert: leap isShift.
	self assert: leap trail last equals: 1 @ 3.
	self assertEmpty: leap text
]

{ #category : 'tests' }
SkForecastTest >> testAPushTellsWhereItsTargetEnds [

	| push |
	push := (self forecastOfCasting: (self bolt withPush: 1) at: 3 @ 1) changes first.
	self assert: push name equals: 'Bob'.
	self assert: push isShift.
	self assert: push trail asArray equals: {
			(3 @ 1).
			(4 @ 1) }.
	self assert: push text equals: '-2'.
	self assert: push color equals: SkBoardElement damageColor
]

{ #category : 'tests' }
SkForecastTest >> testAWalkTellsItsWayAndItsCost [

	| walk |
	walk := (self forecastOf: (SkMove fighter: 'Ann' to: 2 @ 3)) changes first.
	self assert: walk name equals: 'Ann'.
	self assert: walk isWalk.
	self deny: walk isShift.
	self assert: walk trail asArray equals: {
			(1 @ 1).
			(1 @ 2).
			(1 @ 3).
			(2 @ 3) }.
	self assert: walk text equals: '3 MP'.
	self assert: walk color equals: Color white
]

{ #category : 'tests' }
SkForecastTest >> testHealingAndAShieldAreTold [

	| ward |
	ward := (SkSpell
		         named: 'Ward'
		         cost: 1
		         range: 0
		         to: 3
		         damage: 0) withStatus: (SkStatus shield: 1 turns: 2).
	battle := self duelWithAnnSpells: {
			          self bolt.
			          self mend.
			          ward }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1).
	self assert: (self textsOf: (self forecastOf: (SkCast fighter: 'Ann' spell: 'Mend' at: 3 @ 1))) equals: { ('Bob' -> '+2') }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Ward' at: 3 @ 1).
	self
		assert: (self textsOf: (self forecastOf: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1)))
		equals: { ('Bob' -> '-1, shield takes 1') }
]

{ #category : 'tests' }
SkForecastTest >> testWhatFollowsTheTurnIsLeftOut [
	"Bob's poison acts as his turn starts: it is not what ending Ann's turn is about."

	battle := self duelWithAnnSpells: { (self bolt withStatus: (SkStatus poison: 1 turns: 2)) }.
	battle apply: (SkCast fighter: 'Ann' spell: 'Bolt' at: 3 @ 1).
	self assertEmpty: (self forecastOf: (SkEndTurn fighter: 'Ann')) changes
]

{ #category : 'tests' }
SkForecastTest >> testWhatHappensToEachFighterIsSaidShort [
	"Bob has 4 HP."

	| poison |
	poison := self bolt withStatus: (SkStatus poison: 1 turns: 2).
	self assert: (self textsOf: (self forecastOfCasting: poison at: 3 @ 1)) equals: { ('Bob' -> '-2, poison') }.
	self
		assert: (self textsOf: (self forecastOfCasting: (self bolt withBonusDamage: 5 heal: 0 range: 0) at: 3 @ 1))
		equals: { ('Bob' -> '-4, dies') }.
	self assert: (self textsOf: (self forecastOfCasting: self bolt at: 1 @ 3)) equals: #(  )
]

{ #category : 'tests' }
SkForecastTest >> testWhatIsForetoldIsWhatHappens [
	"For every legal action at some moments of a match between AIs: the fighters end where the forecast says, with the HP it says."

	| replay |
	replay := (SkMatch red: SkTeam snares blue: SkTeam brawlers on: SkArenaMap caldera) play replay.
	#( 0 7 14 ) do: [ :turn |
			| start |
			start := replay battleAt: (turn min: replay size - 1).
			(self legalActionsOf: start currentFighter in: start) do: [ :action |
					| forecast after |
					forecast := SkForecast of: (start foresee: action).
					after := start copy.
					after apply: action.
					self assertForecast: forecast from: start to: after ] ]
]

{ #category : 'helpers' }
SkForecastTest >> textsOf: aForecast [

	^ aForecast changes collect: [ :each | each name -> each text ] as: Array
]
