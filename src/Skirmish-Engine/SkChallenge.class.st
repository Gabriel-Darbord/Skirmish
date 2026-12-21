"
I am a challenge: a battle, the team the player writes AIs for, a briefing, and goals. My battle is a class-side method of SkBattle, which sets the AIs of the other team. The player's fighters start with my starting AIs, often poor ones: the challenge is to write better.

SkChallenge all finds the challenges by their <challenge: n> pragma. run: plays one to its end, without a view, and judges it.
"
Class {
	#name : 'SkChallenge',
	#superclass : 'Object',
	#instVars : [
		'team',
		'briefing',
		'goals',
		'name',
		'selector',
		'startingAIs'
	],
	#category : 'Skirmish-Engine-Challenges',
	#package : 'Skirmish-Engine',
	#tag : 'Challenges'
}

{ #category : 'finding' }
SkChallenge class >> all [
	"Every challenge declared by a <challenge: n> pragma on a unary method of my class side, by n, easiest first, then by selector."

	| pragmas |
	pragmas := (Pragma allNamed: #challenge: in: self class) select: [ :each | each methodSelector numArgs = 0 ].
	^ (pragmas sorted: [ :a :b |
			   (a argumentAt: 1) = (b argumentAt: 1)
				   ifTrue: [ a methodSelector <= b methodSelector ]
				   ifFalse: [ (a argumentAt: 1) < (b argumentAt: 1) ] ]) collect: [ :each | self perform: each methodSelector ]
]

{ #category : 'challenges' }
SkChallenge class >> firstOrders [

	<challenge: 1>
	^ (self named: 'First orders' battle: #challengeFirstOrders team: #red)
		  briefing: 'Ann only ends her turn. Write her an AI that walks up to Bob and strikes him.';
		  goals: {
				  SkWinGoal new.
				  (SkWinByRoundGoal round: 2) };
		  startingAIs: { ('Ann' -> SkIdleAI) };
		  yourself
]

{ #category : 'challenges' }
SkChallenge class >> firstStrike [

	<challenge: 2>
	^ (self named: 'First strike' battle: #challengeFirstStrike team: #red)
		  briefing:
			  'Ann and Cid are alike, and both play like SkBruteAI. Whoever walks into reach is struck first: let Cid come, then step in and strike.';
		  goals: {
				  SkWinGoal new.
				  (SkWinByRoundGoal round: 3) };
		  startingAIs: { ('Ann' -> SkBruteAI) };
		  yourself
]

{ #category : 'challenges' }
SkChallenge class >> healersDuty [

	<challenge: 3>
	^ (self named: 'Healer''s duty' battle: #challengeHealersDuty team: #red)
		  briefing: 'Cid is stronger than Ann. Eve, who heals, must keep Ann standing, and keep out of Cid''s reach.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new };
		  startingAIs: {
				  ('Ann' -> SkBruteAI).
				  ('Eve' -> SkIdleAI) };
		  yourself
]

{ #category : 'finding' }
SkChallenge class >> named: aString [

	^ self all detect: [ :each | each name = aString ] ifNone: [ self error: ('No challenge is named {1}' format: { aString }) ]
]

{ #category : 'instance creation' }
SkChallenge class >> named: aString battle: aSelector team: aSide [
	"A challenge on the battle that the class-side method of SkBattle named aSelector answers, where the player writes the AIs of aSide."

	^ self new setName: aString selector: aSelector team: aSide
]

{ #category : 'accessing' }
SkChallenge >> briefing [

	^ briefing
]

{ #category : 'initialization' }
SkChallenge >> briefing: aString [

	briefing := aString
]

{ #category : 'accessing' }
SkChallenge >> fighters [
	"The fighters of my team, as the battle starts."

	^ self newBattle fighters select: [ :each | each team = team ]
]

{ #category : 'accessing' }
SkChallenge >> goals [

	^ goals
]

{ #category : 'initialization' }
SkChallenge >> goals: someGoals [

	goals := someGoals asArray
]

{ #category : 'accessing' }
SkChallenge >> name [

	^ name
]

{ #category : 'battles' }
SkChallenge >> newBattle [
	"My battle from its start, the other team's AIs set. My selector names a method of SkBattle class, written in a challenge, never read from a player's data."

	^ SkBattle perform: selector
]

{ #category : 'battles' }
SkChallenge >> newBattleWith: aDictionary [
	"My battle from its start. Each fighter of my team plays with its controller in aDictionary, by fighter name, or else with its starting AI. The other team keeps its own AIs, whatever aDictionary holds for it."

	| battle |
	battle := self newBattle.
	battle fighters select: [ :each | each team = team ] thenDo: [ :each |
		battle control: each name with: (aDictionary at: each name ifAbsent: [ TacAIController ai: (startingAIs at: each name) ]) ].
	^ battle
]

{ #category : 'battles' }
SkChallenge >> newBattleWithAIs: aDictionary [
	"As newBattleWith:, with an AI class for each fighter of my team in aDictionary, by fighter name."

	| controllers |
	controllers := Dictionary new.
	aDictionary keysAndValuesDo: [ :fighterName :aiClass | controllers at: fighterName put: (TacAIController ai: aiClass) ].
	^ self newBattleWith: controllers
]

{ #category : 'printing' }
SkChallenge >> printOn: aStream [

	aStream
		nextPutAll: 'the challenge ';
		nextPutAll: self name
]

{ #category : 'battles' }
SkChallenge >> replayWithAIs: aDictionary of: aRecord [
	"My fight that aRecord holds, my team's fighters playing the AI classes of aDictionary, by fighter name, as newBattleWithAIs: does (see TacReplay). An empty record gives the fight live from its start: (aChallenge replayWithAIs: someAIs of: #()) branchAt: 0."

	^ TacReplay record: aRecord starting: [ :controlling |
			  | battle |
			  battle := self newBattleWithAIs: aDictionary.
			  battle fighters do: [ :each | battle control: each name with: (controlling value: (battle controllerOf: each)) ].
			  battle ]
]

{ #category : 'judging' }
SkChallenge >> run: aDictionary [
	"Play my battle, with the controllers of aDictionary for my team (see newBattleWith:), to its end, and judge it."

	| battle |
	battle := self newBattleWith: aDictionary.
	battle play.
	battle isOver ifFalse: [ self error: ('A fighter of {1} has no AI' format: { name }) ].
	^ self verdictOf: battle
]

{ #category : 'initialization' }
SkChallenge >> setName: aString selector: aSymbol team: aSide [

	name := aString.
	selector := aSymbol.
	team := aSide.
	briefing := ''.
	goals := { SkWinGoal new }.
	startingAIs := Dictionary new
]

{ #category : 'accessing' }
SkChallenge >> startingAIs [
	"The AI class each fighter of my team starts with, by fighter name."

	^ startingAIs copy
]

{ #category : 'initialization' }
SkChallenge >> startingAIs: someAssociations [
	"The AI class each fighter of my team starts with, by fighter name."

	startingAIs := Dictionary newFrom: someAssociations
]

{ #category : 'accessing' }
SkChallenge >> team [

	^ team
]

{ #category : 'judging' }
SkChallenge >> verdictOf: aBattle [
	"Which of my goals my team met in aBattle, which is over."

	^ SkVerdict goals: goals met: (goals select: [ :each | each isMetBy: aBattle for: team ])
]
