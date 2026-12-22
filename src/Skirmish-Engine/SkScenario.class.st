"
I am a battle set up in advance, for one team to win: a challenge for the player's AIs, a puzzle, or a mission of the story.

I hold a briefing, a map, a cast, which is each fighter with the AI that plays it unless told otherwise, the fighters that arrive later (arrivals:), the aims of the battle (SkAim) and the goals that judge it once over (SkGoal). My player's team is red.

A subclass finds its scenarios by a pragma on its class side, whose name it gives (declaration) and whose argument is their order:

	SkChallenge all.
	(SkPuzzle named: 'Over the edge') newBattle
"
Class {
	#name : 'SkScenario',
	#superclass : 'Object',
	#instVars : [
		'terrainBlock',
		'castBlock',
		'aims',
		'team',
		'briefing',
		'goals',
		'name',
		'closing',
		'arrivalsBlock'
	],
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'finding' }
SkScenario class >> all [
	"Every scenario that a unary method of my class side declares with my pragma, by its argument, then by selector."

	| pragmas |
	pragmas := (Pragma allNamed: self declaration in: self class) select: [ :each | each methodSelector numArgs = 0 ].
	^ (pragmas sorted: [ :a :b |
			   (a argumentAt: 1) = (b argumentAt: 1)
				   ifTrue: [ a methodSelector <= b methodSelector ]
				   ifFalse: [ (a argumentAt: 1) < (b argumentAt: 1) ] ]) collect: [ :each | self perform: each methodSelector ]
]

{ #category : 'finding' }
SkScenario class >> declaration [
	"The name of the pragma, of one argument, that declares my scenarios."

	^ self subclassResponsibility
]

{ #category : 'testing' }
SkScenario class >> isAbstract [

	^ self == SkScenario
]

{ #category : 'finding' }
SkScenario class >> named: aString [

	^ self all detect: [ :each | each name = aString ] ifNone: [ self error: ('No scenario is named {1}' format: { aString }) ]
]

{ #category : 'instance creation' }
SkScenario class >> named: aString terrain: aTerrainBlock cast: aCastBlock [
	"A scenario on the terrain that aTerrainBlock answers, with the fighters that aCastBlock answers, as fighter -> AI class. Each battle asks for new ones, since it keeps them."

	^ self new setName: aString terrain: aTerrainBlock cast: aCastBlock
]

{ #category : 'accessing' }
SkScenario >> aims [
	"The ways to win my battle besides being the last team standing."

	^ aims
]

{ #category : 'initialization' }
SkScenario >> aims: someAims [

	aims := someAims asArray
]

{ #category : 'initialization' }
SkScenario >> arrivals: aBlock [
	"The fighters that come during my battle: aBlock answers them as round -> (fighter -> AI class), new ones each time, as my cast (see SkArrival)."

	arrivalsBlock := aBlock
]

{ #category : 'accessing' }
SkScenario >> briefing [

	^ briefing
]

{ #category : 'initialization' }
SkScenario >> briefing: aString [

	briefing := aString
]

{ #category : 'accessing' }
SkScenario >> closing [
	"The text once I am won, empty for most scenarios."

	^ closing
]

{ #category : 'initialization' }
SkScenario >> closing: aString [

	closing := aString
]

{ #category : 'accessing' }
SkScenario >> fighters [
	"The fighters of my team, as the battle starts, then those still to come."

	^ self newBattle allFighters select: [ :each | each team = team ]
]

{ #category : 'accessing' }
SkScenario >> goals [

	^ goals
]

{ #category : 'initialization' }
SkScenario >> goals: someGoals [

	goals := someGoals asArray
]

{ #category : 'accessing' }
SkScenario >> name [

	^ name
]

{ #category : 'battles' }
SkScenario >> newBattle [
	"My battle from its start, each fighter played by its AI of my cast."

	| cast late battle |
	cast := castBlock value.
	late := arrivalsBlock value.
	battle := SkBattle
		          terrain: terrainBlock value
		          fighters: (cast collect: [ :each | each key ])
		          aims: (aims collect: [ :each | each copy ])
	arrivals: (late collect: [ :each | SkArrival of: each value key inRound: each key ]).
	cast , (late collect: [ :each | each value ]) do: [ :each | battle control: each key name with: (TacAIController ai: each value) ].
	^ battle
]

{ #category : 'battles' }
SkScenario >> newBattleForAPerson [
	"My battle from its start, a person playing my team, the other team's own AIs the others."

	| battle |
	battle := self newBattle.
	battle allFighters select: [ :each | each team = team ] thenDo: [ :each | battle control: each name with: TacHumanController new ].
	^ battle
]

{ #category : 'battles' }
SkScenario >> newBattleWith: aDictionary [
	"My battle from its start. Each fighter of my team plays with its controller in aDictionary, by fighter name, or else with its starting AI. The other team keeps its own AIs, whatever aDictionary holds for it."

	| battle |
	battle := self newBattle.
	battle allFighters
		select: [ :each | each team = team ]
		thenDo: [ :each | aDictionary at: each name ifPresent: [ :controller | battle control: each name with: controller ] ].
	^ battle
]

{ #category : 'battles' }
SkScenario >> newBattleWithAIs: aDictionary [
	"As newBattleWith:, with an AI class for each fighter of my team in aDictionary, by fighter name."

	| controllers |
	controllers := Dictionary new.
	aDictionary keysAndValuesDo: [ :fighterName :aiClass | controllers at: fighterName put: (TacAIController ai: aiClass) ].
	^ self newBattleWith: controllers
]

{ #category : 'printing' }
SkScenario >> orders [
	"What my team must do, a line for each aim."

	^ aims collect: [ :each | each orderFor: team ]
]

{ #category : 'printing' }
SkScenario >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'battles' }
SkScenario >> replayWithAIs: aDictionary of: aRecord [
	"My fight that aRecord holds, my team's fighters playing the AI classes of aDictionary, by fighter name, as newBattleWithAIs: does (see TacReplay). An empty record gives the fight live from its start: (aScenario replayWithAIs: someAIs of: #()) branchAt: 0."

	^ TacReplay record: aRecord starting: [ :controlling |
			  | battle |
			  battle := self newBattleWithAIs: aDictionary.
			  battle allFighters do: [ :each | battle control: each name with: (controlling value: (battle controllerOf: each)) ].
			  battle ]
]

{ #category : 'judging' }
SkScenario >> run: aDictionary [
	"Play my battle, with the controllers of aDictionary for my team (see newBattleWith:), to its end, and judge it."

	| battle |
	battle := self newBattleWith: aDictionary.
	battle play.
	battle isOver ifFalse: [ self error: ('A fighter of {1} has no AI' format: { name }) ].
	^ self verdictOf: battle
]

{ #category : 'initialization' }
SkScenario >> setName: aString terrain: aTerrainBlock cast: aCastBlock [

	name := aString.
	team := #red.
	terrainBlock := aTerrainBlock.
	castBlock := aCastBlock.
	arrivalsBlock := [ #(  ) ].
	briefing := ''.
	closing := ''.
	aims := #(  ).
	goals := { SkWinGoal new }
]

{ #category : 'accessing' }
SkScenario >> startingAIs [
	"The AI class each fighter of my team starts with, by fighter name."

	^ Dictionary newFrom:
		  (castBlock value , (arrivalsBlock value collect: [ :each | each value ]) select: [ :each | each key team = team ] thenCollect: [ :each | each key name -> each value ])
]

{ #category : 'accessing' }
SkScenario >> team [

	^ team
]

{ #category : 'judging' }
SkScenario >> verdictOf: aBattle [
	"Which of my goals my team met in aBattle, which is over."

	^ SkVerdict goals: goals met: (goals select: [ :each | each isMetBy: aBattle for: team ])
]
