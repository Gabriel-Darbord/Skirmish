"
I test the draft of a match, its coaches and the matches drafted.
"
Class {
	#name : 'SkMatchDraftTest',
	#superclass : 'SkEngineTestCase',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'building' }
SkMatchDraftTest >> draftOf: aRedTeam against: aBlueTeam [

	^ (SkMatch red: aRedTeam blue: aBlueTeam on: SkArenaMap field) newDraft
]

{ #category : 'building' }
SkMatchDraftTest >> five: aCoachClass [

	^ self team: 'Five' of: #( 'Ann' 'Ben' 'Cat' 'Dan' 'Eve' ) coach: aCoachClass
]

{ #category : 'building' }
SkMatchDraftTest >> foes [

	^ self team: 'Foes' of: #( 'Fay' 'Gus' 'Hal' 'Ida' 'Jon' ) coach: SkCoach
]

{ #category : 'asserting' }
SkMatchDraftTest >> namesIn: someCharacters [

	^ someCharacters collect: [ :each | each name ] as: Array
]

{ #category : 'building' }
SkMatchDraftTest >> team: aName of: someNames coach: aCoachClass [
	"A team of idle warriors with someNames, whose drafts aCoachClass plays."

	^ (SkTeam named: aName characters: (someNames collect: [ :each | SkCharacter named: each kit: SkKit warrior ai: SkIdleAI ]))
		  setCoach: aCoachClass;
		  yourself
]

{ #category : 'running' }
SkMatchDraftTest >> tearDown [

	SkBlockCoach reset.
	super tearDown
]

{ #category : 'tests - coaches' }
SkMatchDraftTest >> testACoachNotFollowedLeavesThePlainAnswerAndSaysWhy [

	{
		([ :draft | self error: 'lost' ] -> 'it failed: Error: lost').
		([ :draft | 'Ann' ] -> 'Ann cannot be picked').
		([ :draft | 42 ] -> 'it answered something that is not a character').
		([ :draft | nil ] -> 'it answered something that is not a character') } do: [ :each |
			| draft |
			SkBlockCoach answer: #pickIn: with: each key.
			draft := self draftOf: (self five: SkBlockCoach) against: self three.
			draft run.
			self assert: (draft picksOf: #red) equals: #( 'Ben' 'Cat' 'Dan' ).
			self assert: draft remarks first equals: 'The coach of Five was not followed: ' , each value ]
]

{ #category : 'tests - coaches' }
SkMatchDraftTest >> testACoachSeesTheOtherTeamWithoutItsAIsAndNotItsBan [

	| draft sheet |
	draft := self draftOf: (self five: SkCoach) against: self foes.
	draft ban: 'Hal' by: #red.
	sheet := draft sheetFor: #blue.
	self assertEmpty: sheet banned.
	self assert: (sheet enemies collect: [ :each | each aiClass ] as: Set) equals: (Set with: nil).
	self assert: (sheet allies collect: [ :each | each aiClass ] as: Set) equals: (Set with: SkIdleAI).
	draft ban: 'Ann' by: #blue.
	self assert: (self namesIn: (draft sheetFor: #blue) banned) equals: #( 'Hal' 'Ann' ).
	self assert: (self namesIn: (draft sheetFor: #blue) enemyChoices) equals: #( 'Ben' 'Cat' 'Dan' 'Eve' )
]

{ #category : 'tests - coaches' }
SkMatchDraftTest >> testACoachThatChangesItsSheetChangesNothingElse [

	| five result |
	five := self five: SkBlockCoach.
	SkBlockCoach answer: #pickIn: with: [ :draft |
			draft allies do: [ :each |
					each build attributes at: 1 put: #vitality -> 99.
					each
						setName: 'Zed'
						kitName: 'Mage'
						build: nil
						aiClass: SkBruteAI ].
			draft mapStarts first setX: 5 setY: 4.
			'Eve' ].
	result := (SkMatch red: five blue: self three on: SkArenaMap field) drafted.
	self assert: (self namesIn: five characters) equals: #( 'Ann' 'Ben' 'Cat' 'Dan' 'Eve' ).
	self assert: (result newBattle fighterNamed: 'Eve') maxHp equals: 26.
	self assert: (SkArenaMap field startsOf: #red) first equals: 1 @ 2
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testADecisionTheRulesForbidIsRefused [

	| draft refuse |
	refuse := [ :block :reason |
		          self
			          should: block
			          raise: TacIllegalAction
			          whoseDescriptionIncludes: reason
			          description: reason ].
	draft := self draftOf: (self five: SkCoach) against: self foes.
	refuse value: [ draft pick: 'Ann' by: #red ] value: 'nothing to pick now'.
	refuse value: [ draft ban: 'Ann' by: #red ] value: 'no character named Ann'.
	draft ban: 'Fay' by: #red.
	refuse value: [ draft ban: 'Gus' by: #red ] value: 'nothing to ban now'.
	draft ban: 'Ann' by: #blue.
	refuse value: [ draft pick: 'Gus' by: #blue ] value: 'nothing to pick now'.
	refuse value: [ draft pick: 'Ann' by: #red ] value: 'Ann cannot be picked'.
	draft askCoachesOf: #( #blue ).
	#( 'Ben' 'Cat' 'Dan' ) do: [ :each |
			draft pick: each by: #red.
			draft step = #pick ifTrue: [ draft askCoachesOf: #( #blue ) ] ].
	self assert: draft step equals: #place.
	refuse
		value: [
				draft
					place: {
							(1 @ 1).
							(1 @ 2) }
					by: #red ]
		value: '2 fighters, not 3'.
	refuse
		value: [
				draft
					place: {
							(1 @ 1).
							(1 @ 1).
							(1 @ 2) }
					by: #red ]
		value: 'on the same cell'.
	refuse
		value: [
				draft
					place: {
							(1 @ 1).
							(1 @ 2).
							(5 @ 4) }
					by: #red ]
		value: 'may start at (5@4)'
]

{ #category : 'tests - matches' }
SkMatchDraftTest >> testAMatchStartsAsItsDraftSays [

	| draft battle |
	draft := self draftOf: (self five: SkCoach) against: self three.
	draft ban: 'Ann' by: #blue.
	#( 'Eve' 'Ben' 'Dan' ) do: [ :each | draft pick: each by: #red ].
	draft
		place: {
				(1 @ 1).
				(2 @ 4).
				(1 @ 7) }
		by: #red.
	self should: [ draft match draftedAs: draft ] raise: Error.
	draft askCoachesOf: #( #blue ).
	battle := (draft match draftedAs: draft) newBattle.
	self assert: (battle fighters collect: [ :each | each name -> each position ]) equals: {
			('Ben' -> (2 @ 4)).
			('Dan' -> (1 @ 7)).
			('Eve' -> (1 @ 1)).
			('Kim' -> (9 @ 2)).
			('Lou' -> (9 @ 4)).
			('Max' -> (9 @ 6)) }
]

{ #category : 'tests - matches' }
SkMatchDraftTest >> testAReplayAsksNoCoachAgain [

	| result asked |
	asked := 0.
	SkBlockCoach answer: #pickIn: with: [ :draft |
			asked := asked + 1.
			draft choices last ].
	result := (SkMatch red: (self five: SkBlockCoach) blue: self three on: SkArenaMap field) play.
	self assert: (result match draft picksOf: #red) equals: #( 'Eve' 'Dan' 'Cat' ).
	self assert: asked equals: 3.
	self assert: result newReplay fighters size equals: 6.
	self assert: asked equals: 3
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testATeamOfFourLeftWithThreeFieldsThem [

	| draft |
	draft := self draftOf: (self team: 'Four' of: #( 'Ann' 'Ben' 'Cat' 'Dan' ) coach: SkCoach) against: self foes.
	draft ban: 'Hal' by: #red.
	draft ban: 'Ben' by: #blue.
	self assert: (draft picksOf: #red) equals: #( 'Ann' 'Cat' 'Dan' ).
	self assert: draft deciders equals: #( #blue )
]

{ #category : 'tests - teams' }
SkMatchDraftTest >> testATeamTakesThreeToFiveCharactersAndACoachOfTheImage [

	self assert: self three canFight.
	self assert: self foes canFight.
	self
		assert: (self team: 'Six' of: #( 'A' 'B' 'C' 'D' 'E' 'F' ) coach: SkCoach) problems
		equals: #( 'A team has 3 to 5 characters, not 6' ).
	self
		should: [ SkTeam named: 'Odd' characters: #(  ) coach: Object ]
		raise: Error
		whoseDescriptionIncludes: 'A team''s coach is SkCoach or a subclass of it'
		description: 'no coach'.
	self deny: (SkCoach all includes: SkBlockCoach).
	self assert: SkCoach all first equals: SkCoach
]

{ #category : 'tests - maps' }
SkMatchDraftTest >> testAZoneIsTheStartCellsAndTheFreeCellsNextToThem [

	| map |
	map := SkArenaMap field.
	self assert: (map zoneOf: #red) equals: {
			(1 @ 1).
			(1 @ 2).
			(2 @ 2).
			(1 @ 3).
			(1 @ 4).
			(2 @ 4).
			(1 @ 5).
			(1 @ 6).
			(2 @ 6).
			(1 @ 7) }.
	SkArenaMap all do: [ :each |
			| terrain |
			terrain := each terrain.
			#( #red #blue ) do: [ :side |
					self assertCollection: (each zoneOf: side) includesAll: (each startsOf: side).
					(each zoneOf: side) do: [ :cell |
							self assert: (terrain isWalkable: cell).
							self deny: (terrain isHarmful: cell).
							self deny: (each beacons includes: cell) ] ].
			self assertEmpty: ((each zoneOf: #red) intersection: (each zoneOf: #blue)) ]
]

{ #category : 'tests - coaches' }
SkMatchDraftTest >> testOneCoachPlaysTheWholeDraft [
	"So it can keep notes from one question to the next."

	| coaches |
	coaches := OrderedCollection new.
	SkBlockCoach
		answer: #banIn: with: [ :draft :coach |
				coaches add: coach.
				nil ];
		answer: #pickIn: with: [ :draft :coach |
				coaches add: coach.
				draft choices first ].
	(self draftOf: (self five: SkBlockCoach) against: self foes) run.
	self assert: coaches size equals: 4.
	self assert: coaches asIdentitySet size equals: 1
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testOnlyATeamWithReservesLosesOneToABan [

	| draft |
	draft := self draftOf: (self five: SkCoach) against: self three.
	self assert: draft deciders equals: #( #blue ).
	self should: [ draft ban: 'Kim' by: #red ] raise: TacIllegalAction.
	draft ban: 'Cat' by: #blue.
	self assert: (draft picksOf: #blue) equals: #( 'Kim' 'Lou' 'Max' ).
	self assert: (self namesIn: (draft choicesOf: #red)) equals: #( 'Ann' 'Ben' 'Dan' 'Eve' )
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testThePlainCoachesBanTheFirstAndPickInOrder [

	| draft |
	draft := self draftOf: (self five: SkCoach) against: self foes.
	self assert: draft step equals: #ban.
	self assert: draft deciders equals: #( #red #blue ).
	draft run.
	self assert: draft lines equals: #( 'Five bans Fay' 'Foes bans Ann' 'Five fields Ben, Cat, Dan' 'Foes fields Gus, Hal, Ida' )
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testTheSidesPickInTurns [

	| draft order |
	draft := self draftOf: (self five: SkCoach) against: self foes.
	draft ban: nil by: #red.
	draft ban: nil by: #blue.
	order := OrderedCollection new.
	[ draft step = #pick ] whileTrue: [
			order add: draft deciders first.
			draft pick: (draft choicesOf: draft deciders first) last name by: draft deciders first ].
	self assert: order asArray equals: #( #red #blue #blue #red #red #blue ).
	self assert: (draft picksOf: #red) equals: #( 'Eve' 'Dan' 'Cat' )
]

{ #category : 'tests - coaches' }
SkMatchDraftTest >> testTheTrialCoachFieldsTheLineupThatWins [
	"Its three idle characters lose, whoever they meet: it leaves them out as far as it can."

	| team draft |
	team := SkTeam
		        named: 'Mixed'
		        characters: ({
				         ('Ann' -> SkIdleAI).
				         ('Ben' -> SkIdleAI).
				         ('Cat' -> SkTacticianAI).
				         ('Dan' -> SkTacticianAI).
				         ('Eve' -> SkTacticianAI) } collect: [ :each | SkCharacter named: each key kit: SkKit warrior ai: each value ])
		        coach: SkTrialCoach.
	draft := self draftOf: team against: self three.
	draft run.
	self assert: draft lines equals: #( 'Three bans Ann' 'Mixed fields Cat, Dan, Eve' )
]

{ #category : 'tests - rules' }
SkMatchDraftTest >> testTwoTeamsOfThreeOnlyPlaceTheirFighters [

	| draft |
	draft := self draftOf: self three against: self three.
	self assert: draft step equals: #place.
	self assert: (draft picksOf: #red) equals: #( 'Kim' 'Lou' 'Max' ).
	self assert: draft deciders equals: #( #red #blue ).
	draft run.
	self assert: draft isDone.
	self assertEmpty: draft lines.
	self assert: ((draft lineupOf: #red) collect: [ :each | each value ]) equals: (SkArenaMap field startsOf: #red)
]

{ #category : 'building' }
SkMatchDraftTest >> three [

	^ self team: 'Three' of: #( 'Kim' 'Lou' 'Max' ) coach: SkCoach
]
