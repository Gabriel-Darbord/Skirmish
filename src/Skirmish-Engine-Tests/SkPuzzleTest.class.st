Class {
	#name : 'SkPuzzleTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests' }
SkPuzzleTest >> testAPuzzleIsLostWhenTheRoundEnds [

	| verdict |
	verdict := SkPuzzle all first run: Dictionary new.
	self assert: verdict metCount equals: 0
]

{ #category : 'tests' }
SkPuzzleTest >> testEveryPuzzleIsWonByItsSolution [

	SkPuzzle all do: [ :each |
			| replay battle |
			replay := each solutionReplay.
			battle := replay battleAt: replay size.
			self assert: battle winner = #red description: each name.
			self assert: battle round equals: 1 ]
]

{ #category : 'tests' }
SkPuzzleTest >> testPuzzlesHaveNamesOfTheirOwn [

	| names |
	names := SkPuzzle all collect: [ :each | each name ].
	self assert: names asSet size equals: names size.
	self assert: (SkPuzzle named: names last) name equals: names last
]

{ #category : 'tests' }
SkPuzzleTest >> testThePlayersFightersAllPlayFirst [
	"The enemies would otherwise play before the round is lost."

	SkPuzzle all do: [ :each |
			| battle teams |
			battle := each newBattle.
			teams := battle turnOrder collect: [ :fighter | fighter team ].
			self assert: (teams copyFrom: (teams lastIndexOf: #red) + 1 to: teams size) size equals: (teams occurrencesOf: #blue) ]
]

{ #category : 'tests' }
SkPuzzleTest >> testTheSimplestAISolvesNoPuzzle [
	"One that it solves would teach nothing."

	SkPuzzle all do: [ :each | self deny: (each isSolvedBy: SkBruteAI) description: each name ]
]

{ #category : 'tests - solver' }
SkPuzzleTest >> testTheSolverFindsTheOnlyWay [

	| solver |
	solver := SkPuzzleSolver on: (SkPuzzle named: 'Leap of faith').
	solver run.
	self assert: solver winCount equals: 1.
	self assert: solver solution equals: (SkPuzzle named: 'Leap of faith') solution
]

{ #category : 'tests - solver' }
SkPuzzleTest >> testTheSolverSaysWhenNothingWins [

	| solver |
	solver := SkPuzzleSolver on: (SkPuzzle
			           named: 'Hopeless'
			           rows: #( '0000' )
			           grounds: #( '....' )
			           biome: #meadow
			           fighters: [
					           {
						           (SkPuzzle
							            player: 'Odo'
							            kit: SkKit warrior
							            spells: #( 'Strike' 'Shove' 'Crush' )
							            initiative: 1
							            at: 1 @ 1).
						           (SkPuzzle
							            enemy: 'Grim'
							            kit: SkKit warrior
							            hp: 20
							            at: 3 @ 1
							            facing: #west) } ]).
	solver run.
	self assert: solver winCount equals: 0.
	self assert: solver solution isNil.
	self assert: solver stateCount > 1
]
