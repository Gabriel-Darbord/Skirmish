"
I test the draft screen as a person uses it, for a side against a coach: the game goes from one decision to the next, then to the fight.
"
Class {
	#name : 'SkDraftViewTest',
	#superclass : 'SkViewTestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'helpers' }
SkDraftViewTest >> play: aSide red: aRedTeam blue: aBlueTeam [
	"A game where a person starts to play aSide."

	^ SkGameView new
		  play: aSide in: (SkMatch red: aRedTeam blue: aBlueTeam on: SkArenaMap field);
		  yourself
]

{ #category : 'helpers' }
SkDraftViewTest >> rowOf: aName in: aGame [
	"The line of the character whose name and kit are aName, such as 'Rune, Warrior'."

	^ (aGame allChildrenBreadthFirstSelect: [ :each |
		   each children size = 3 and: [ (self labelsIn: each children second) includes: aName ] ]) first
]

{ #category : 'tests' }
SkDraftViewTest >> testAPersonBansPicksPlacesThenFights [
	"The person plays blue with the guild, against the guild: both sides ban, blue answers red's first pick, and has the last word."

	| game view |
	game := self play: #blue red: SkTeam guild blue: SkTeam guild.
	self assert: ((self labelsIn: game) includes: 'Ban a character of Guild: it will not fight.').
	self assert: ((self labelsOfButtonsIn: game) count: [ :each | each = 'Ban' ]) equals: 5.
	self press: 'Ban' in: game.
	self assert: ((self labelsIn: game) includes: 'Pick a fighter: number 1 of 3.').
	self assert: ((self labelsOfButtonsIn: game) count: [ :each | each = 'Pick' ]) equals: 4.
	self assert: ((self labelsIn: game) count: [ :each | each = 'Banned' ]) equals: 2.
	self assert: ((self labelsIn: game) count: [ :each | each = 'Fights' ]) equals: 1.
	3 timesRepeat: [ self press: 'Pick' in: game ].
	view := self viewIn: game.
	self assert: view board map entities size equals: 6.
	self press: 'Start the fight' in: game.
	self assert: game battleView battle fighters size equals: 6.
	self assert: (game battleView battle fighters noneSatisfy: [ :each | each kind = 'Cleric' and: [ each team = #blue ] ]).
	self assert: (game battleView panel logLines first: 2) asArray equals: #( 'Guild bans Olm' 'Guild bans Rune' )
]

{ #category : 'tests' }
SkDraftViewTest >> testBanningNobodyLeavesThemAll [

	| game |
	game := self play: #red red: SkTeam trio blue: SkTeam guild.
	self press: 'Ban nobody' in: game.
	self deny: ((self labelsIn: game) includes: 'Banned').
	self assert: (self viewIn: game) board isNotNil
]

{ #category : 'tests' }
SkDraftViewTest >> testInAWindowTheCoachesThinkInAJob [

	| game |
	game := SkGameView new.
	space root addChild: game.
	game play: #red in: (SkMatch red: SkTeam guild blue: SkTeam guild on: SkArenaMap field).
	self assert: game isRunningAJob.
	space waitUntilTrue: [ (self labelsIn: game) includes: 'Ban a character of Guild: it will not fight.' ].
	self deny: game isRunningAJob
]

{ #category : 'tests' }
SkDraftViewTest >> testTeamsOfThreeOnlyPlaceTheirFighters [
	"The second fighter takes the first one's place, then the first another cell."

	| game view starts free |
	game := self play: #red red: SkTeam trio blue: SkTeam arcane.
	view := self viewIn: game.
	starts := SkArenaMap field startsOf: #red.
	self assert: view cells equals: starts asArray.
	free := (SkArenaMap field zoneOf: #red) detect: [ :each | (starts includes: each) not ].
	view clickCell: starts second.
	self assert: view board selectedEntity name equals: 'Sol'.
	view clickCell: starts first.
	self assert: view board selectedEntity isNil.
	self assert: (view cells first: 2) equals: {
			starts second.
			starts first }.
	view clickCell: starts second.
	view clickCell: free.
	self assert: view cells first equals: free.
	self press: 'Start the fight' in: game.
	self assert: (game battleView battle fighterNamed: 'Kara') position equals: free.
	self assert: (game battleView battle fighterNamed: 'Sol') position equals: starts first
]

{ #category : 'tests' }
SkDraftViewTest >> testTheBanOfTheCoachShowsOnlyOnceThePersonHasBanned [
	"The person's team comes first: the coach bans its healer."

	| game |
	game := self play: #red red: SkTeam guild blue: SkTeam guild.
	self deny: ((self labelsIn: game) includes: 'Banned').
	self press: 'Ban nobody' in: game.
	self assertCollection: (self labelsIn: (self rowOf: 'Olm, Cleric' in: game)) includesAll: #( 'Banned' )
]

{ #category : 'tests' }
SkDraftViewTest >> testTheBoardTintsTheZoneOfTheFighterTaken [

	| view starts |
	view := self viewIn: (self play: #red red: SkTeam trio blue: SkTeam arcane).
	self assertEmpty: view board reachableCells.
	starts := SkArenaMap field startsOf: #red.
	view clickCell: starts first.
	self
		assertCollection: (view board reachableCells collect: [ :each | view board map battleCellOf: each ])
		hasSameElements: ((SkArenaMap field zoneOf: #red) copyWithout: starts first).
	view clickCell: 5 @ 1.
	self assert: view cells equals: starts asArray
]

{ #category : 'tests' }
SkDraftViewTest >> testTheOtherTeamShowsNoAI [

	| labels |
	labels := self labelsIn: (self play: #red red: SkTeam trio blue: SkTeam guild).
	self assert: (labels includes: 'Guild (blue)').
	self assert: (labels noneSatisfy: [ :each | each includesSubstring: 'TacticianAI' ])
]

{ #category : 'tests' }
SkDraftViewTest >> testTheRestIsLeftToTheCoachOfTheTeam [

	| game |
	game := self play: #red red: SkTeam guild blue: SkTeam guild.
	self press: 'Leave the rest to SkHeadhunterCoach' in: game.
	self assert: game battleView isWaitingForPerson.
	self assert: (game battleView panel logLines first: 2) asArray equals: #( 'Guild bans Olm' 'Guild bans Olm' )
]

{ #category : 'helpers' }
SkDraftViewTest >> viewIn: aGame [

	^ (aGame allChildrenBreadthFirstSelect: [ :each | each isKindOf: SkDraftView ]) first
]
