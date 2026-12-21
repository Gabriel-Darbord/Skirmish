Class {
	#name : 'SkRatingTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'tests - ladder' }
SkRatingTest >> ladder [

	^ SkLadder
		  teams: {
				  SkTeam recruits.
				  SkTeam ironWall }
		  maps: { SkArenaMap field }
]

{ #category : 'tests - ladder' }
SkRatingTest >> testAHouseTeamIsNotRatedAgainstItself [
	"A name chooses a team: a new copy of a house team does not meet the house team of its name."

	self assert: (self ladder rate: SkTeam ironWall) results size equals: 2
]

{ #category : 'tests - ladder' }
SkRatingTest >> testALadderRatesATeamAgainstEachHouseTeam [

	| rated |
	rated := self ladder rate: SkTeam brawlers.
	self assert: rated results size equals: 4.
	self assert: rated rating isInteger.
	self assert: rated standing played equals: 4.
	self assert: (rated printString beginsWith: 'Brawlers: rated ')
]

{ #category : 'tests - ladder' }
SkRatingTest >> testALadderRatesItsHouseTeamsOnce [

	| ladder |
	ladder := self ladder.
	self deny: ladder isRated.
	self assert: (ladder houseTeamsByRating collect: [ :each | each name ]) equals: #( 'Iron wall' 'Recruits' ).
	self assert: ladder isRated.
	self assert: ladder houseResults size equals: 2
]

{ #category : 'tests - ladder' }
SkRatingTest >> testALadderRatesOnlyATeamThatCanFight [

	self
		should: [ self ladder rate: (SkTeam named: 'Empty' characters: #(  )) ]
		raise: Error
		whoseDescriptionIncludes: 'Empty cannot fight'
		description: 'empty team'
]

{ #category : 'tests' }
SkRatingTest >> testALadderSaysHowManyMatchesARatingPlays [

	| ladder played |
	ladder := self ladder.
	played := 0.
	ladder rateHouseTeamsDo: [ :result | played := played + 1 ].
	self assert: played equals: ladder houseMatchCount.
	played := 0.
	ladder rate: ladder houseTeams first do: [ :result | played := played + 1 ].
	self assert: played equals: (ladder matchCountOf: ladder houseTeams first)
]

{ #category : 'tests - ladder' }
SkRatingTest >> testEveryHouseTeamCanFight [

	SkTeam houseTeams do: [ :each | self assertEmpty: each problems ].
	self
		assert: (SkLadder default houseTeams collect: [ :each | each name ])
		equals: (SkTeam houseTeams collect: [ :each | each name ])
]

{ #category : 'tests' }
SkRatingTest >> testRatingsExplainTheResults [

	| tournament ratings |
	tournament := SkTournament
		              teams: {
				              SkTeam recruits.
				              SkTeam ironWall }
		              maps: { SkArenaMap field }.
	tournament run.
	ratings := TacRating ratingsOf: tournament teams from: tournament results.
	self assert: (ratings at: tournament teams last) > (ratings at: tournament teams first).
	self assert: ((ratings at: tournament teams last) + (ratings at: tournament teams first) - 2000 between: -1 and: 1)
]

{ #category : 'tests - ladder' }
SkRatingTest >> testTheHouseTeamsAreRatedInTheirOrder [
	"SkTeam houseTeams lists them from the weakest to the strongest. A change to an AI or to the rules may reorder them: then reorder the list. In a new image, the ladder plays some 700 matches first."

	| ladder ratings |
	self timeLimit: 2 minutes.
	ladder := SkLadder default.
	ratings := ladder houseTeams collect: [ :each | ladder ratingOf: each ] as: Array.
	self assert: ratings = ratings sorted description: ratings printString
]
