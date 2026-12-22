"
I am the draft of a match: the bans, the picks and the start cells of both sides, decided before round 1. SkTeamDraft is something else: a team being edited.

I go through three steps: #ban, #pick and #place, then I am #done. deciders says which sides must decide now; a side without a choice decides nothing. ban:by:, pick:by: and place:by: take a decision, or signal a TacIllegalAction that says why not. run has the coaches of both teams decide everything; askCoachesOf: goes on while one of the sides it is given must decide, so that a person can decide for the other.

	(SkMatchDraft of: (SkMatch red: SkTeam trio blue: SkTeam shadows on: SkArenaMap field)) run; lines
"
Class {
	#name : 'SkMatchDraft',
	#superclass : 'Object',
	#instVars : [
		'match',
		'bans',
		'picks',
		'places',
		'remarks',
		'coaches'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'instance creation' }
SkMatchDraft class >> of: aMatch [

	^ self new setMatch: aMatch
]

{ #category : 'rules' }
SkMatchDraft class >> pickOrder [
	"The sides that pick, in turn. Blue answers red's first pick, and has the last word."

	^ #( #red #blue #blue #red #red #blue )
]

{ #category : 'asking' }
SkMatchDraft >> answerIn: someFields [
	"The answer of a coach that runs on a machine: its cells, or a name (see SkCoachQuestion>>answerKeeping:)."

	self step = #place ifTrue: [ ^ someFields ].
	^ someFields at: 1 ifAbsent: [ nil ]
]

{ #category : 'asking' }
SkMatchDraft >> answerOfCoachOf: aSide [
	"What the coach of aSide answers to the question of this step. It is made at its first question, where its code runs: in a process of its own, or on its team's machine. The plain coach is the game's: it needs neither."

	| team question |
	team := self teamOf: aSide.
	question := self questionFor: aSide.
	team coach == SkCoach ifTrue: [ ^ question askTo: SkCoach new ].
	^ match
		  machineOf: aSide
		  ifPresent: [ :machine |
		  self answerIn: (machine ask: question within: SkCoach timeLimit ifFailed: [ :reason | self refuse: 'it ' , reason ]) ]
		  ifAbsent: [
				  TacPlayerProcess
					  ask: [ question askTo: (coaches at: aSide ifAbsentPut: [ team coach new ]) ]
					  within: SkCoach timeLimit
					  named: team name , '''s coach'
					  ifFailed: [ :reason | self refuse: 'it ' , reason ] ]
]

{ #category : 'asking' }
SkMatchDraft >> askCoachOf: aSide [
	"Have the coach of aSide take the decision its side has to take now. When it fails or answers what the rules do not allow, the plain coach decides instead, and a remark says why."

	[ self take: (self answerOfCoachOf: aSide) by: aSide ]
		on: TacIllegalAction
		do: [ :error |
				remarks add: ('The coach of {1} was not followed: {2}' format: {
							 (self teamOf: aSide) name.
							 error messageText }).
				self take: ((self questionFor: aSide) askTo: SkCoach new) by: aSide ]
]

{ #category : 'asking' }
SkMatchDraft >> askCoachesOf: someSides [
	"Have the coaches decide while one of someSides must. When both sides decide at once, neither coach sees what the other side decided."

	[
		self deciders
			detect: [ :each | someSides includes: each ]
			ifFound: [ :side |
					self askCoachOf: side.
					true ]
			ifNone: [ false ] ] whileTrue
]

{ #category : 'deciding' }
SkMatchDraft >> ban: aNameOrNil by: aSide [
	"aSide bans the character of the other team named aNameOrNil, or nobody when it is nil."

	self check: aSide decides: #ban.
	(aNameOrNil isNil or: [ (self teamOf: (SkMatch sideAgainst: aSide)) characters anySatisfy: [ :each | each name = aNameOrNil ] ])
		ifFalse: [ self refuse: ('the other team has no character named {1}' format: { aNameOrNil }) ].
	bans at: aSide put: aNameOrNil.
	self step = #ban ifFalse: [ self fieldThoseWithoutAChoice ]
]

{ #category : 'reading' }
SkMatchDraft >> banOf: aSide [
	"The name of the character aSide banned, or nil when it banned none."

	^ bans at: aSide ifAbsent: [ nil ]
]

{ #category : 'private' }
SkMatchDraft >> check: aSide decides: aStep [

	(self step = aStep and: [ self deciders includes: aSide ]) ifFalse: [
			self refuse: ('{1} has nothing to {2} now' format: {
						 aSide.
						 aStep }) ]
]

{ #category : 'reading' }
SkMatchDraft >> choicesOf: aSide [
	"The characters aSide can still pick, in the order of its team."

	^ (self teamOf: aSide) characters reject: [ :each |
		  ((picks at: aSide) includes: each name) or: [ (self banOf: (SkMatch sideAgainst: aSide)) = each name ] ]
]

{ #category : 'reading' }
SkMatchDraft >> deciders [
	"The sides that must decide now. Both ban at once, those whose enemies have reserves; both place at once; they pick one after the other."

	| step |
	step := self step.
	step = #ban ifTrue: [ ^ self sides select: [ :each | self mustBan: each ] ].
	step = #pick ifTrue: [ ^ { self nextToPick } ].
	step = #place ifTrue: [ ^ self sides reject: [ :each | places includesKey: each ] ].
	^ #(  )
]

{ #category : 'private' }
SkMatchDraft >> fieldThoseWithoutAChoice [
	"A side with no more characters left than it must still pick picks them all, in the order of its team."

	self sides do: [ :side |
			| choices |
			choices := self choicesOf: side.
			choices size <= (SkTeam fightersPerTeam - (picks at: side) size) ifTrue: [
				(picks at: side) addAll: (choices collect: [ :each | each name ]) ] ]
]

{ #category : 'testing' }
SkMatchDraft >> isDone [

	^ self step = #done
]

{ #category : 'reading' }
SkMatchDraft >> lines [
	"What each side decided, for a person to read, then the remarks. A side that had no choice says nothing of its picks."

	^ Array streamContents: [ :stream |
			  self sides do: [ :side |
					  (self banOf: side) ifNotNil: [ :name |
							  stream nextPut: ('{1} bans {2}' format: {
										   (self teamOf: side) name.
										   name }) ] ].
			  self sides do: [ :side |
					  (self teamOf: side) hasReserves ifTrue: [
							  stream nextPut: ('{1} fields {2}' format: {
										   (self teamOf: side) name.
										   (', ' join: (picks at: side)) }) ] ].
			  stream nextPutAll: remarks ]
]

{ #category : 'reading' }
SkMatchDraft >> lineupOf: aSide [
	"The characters aSide fields, each with its start cell, as character -> cell, in the order of its team: a team that fields the same three always plays the ties of the turn order the same way."

	| cells |
	cells := places at: aSide.
	^ (self teamOf: aSide) characters
		  select: [ :each | cells includesKey: each name ]
		  thenCollect: [ :each | each -> (cells at: each name) ]
]

{ #category : 'reading' }
SkMatchDraft >> match [

	^ match
]

{ #category : 'private' }
SkMatchDraft >> mustBan: aSide [

	^ (bans includesKey: aSide) not and: [ (self teamOf: (SkMatch sideAgainst: aSide)) hasReserves ]
]

{ #category : 'private' }
SkMatchDraft >> nameOfAnswer: anObject [
	"The name a coach answered, as a new string: that of a character, or a text. Its classes are checked first, so that no code of the player runs here."

	| name |
	name := anObject class == SkCharacter
		        ifTrue: [ anObject name ]
		        ifFalse: [ anObject ].
	(TacAIRunner textClasses includes: name class) ifFalse: [ self refuse: 'it answered something that is not a character' ].
	^ String withAll: name
]

{ #category : 'private' }
SkMatchDraft >> nextToPick [
	"The side whose pick comes next, or nil when both have their fighters: red, blue, blue, red, red, blue. A side fielded at once, for want of a choice, passes."

	| turns |
	turns := Dictionary new.
	self class pickOrder do: [ :side |
			turns at: side put: (turns at: side ifAbsent: [ 0 ]) + 1.
			(turns at: side) > (picks at: side) size ifTrue: [ ^ side ] ].
	^ nil
]

{ #category : 'deciding' }
SkMatchDraft >> pick: aName by: aSide [
	"aSide fields its character named aName."

	self check: aSide decides: #pick.
	((self choicesOf: aSide) anySatisfy: [ :each | each name = aName ]) ifFalse: [
		self refuse: ('{1} cannot be picked' format: { aName }) ].
	(picks at: aSide) add: aName.
	self fieldThoseWithoutAChoice
]

{ #category : 'reading' }
SkMatchDraft >> picksOf: aSide [
	"The names of the characters aSide picked so far, in their order."

	^ (picks at: aSide) asArray
]

{ #category : 'deciding' }
SkMatchDraft >> place: someCells by: aSide [
	"The picks of aSide start on someCells, in their order."

	| zone |
	self check: aSide decides: #place.
	zone := match map zoneOf: aSide.
	someCells size = SkTeam fightersPerTeam ifFalse: [
			self refuse: ('it placed {1} fighters, not {2}' format: {
						 someCells size.
						 SkTeam fightersPerTeam }) ].
	someCells
		detect: [ :each | (zone includes: each) not ]
		ifFound: [ :cell |
				self refuse: ('no fighter of {1} may start at {2}' format: {
							 aSide.
							 cell printString }) ]
		ifNone: [ ].
	someCells asSet size = someCells size ifFalse: [ self refuse: 'two fighters would start on the same cell' ].
	places at: aSide put: (Dictionary newFromKeys: (picks at: aSide) andValues: someCells)
]

{ #category : 'private' }
SkMatchDraft >> placesOfAnswer: anObject [
	"The cells a coach answered, as new points. Their classes are checked first, so that no code of the player runs here."

	({
		 Array.
		 OrderedCollection } includes: anObject class) ifFalse: [ self refuse: 'it answered something that is not a list of cells' ].
	^ anObject
		  collect: [ :each |
				  (each class == Point and: [ each x class == SmallInteger and: [ each y class == SmallInteger ] ]) ifFalse: [
					  self refuse: 'it answered something that is not a list of cells' ].
				  each x @ each y ]
		  as: Array
]

{ #category : 'asking' }
SkMatchDraft >> questionFor: aSide [
	"What the coach of aSide must decide now, on a sheet of its own."

	^ SkCoachQuestion step: self step sheet: (self sheetFor: aSide) coach: (self teamOf: aSide) coach name
]

{ #category : 'private' }
SkMatchDraft >> refuse: aReason [

	^ TacIllegalAction signal: aReason
]

{ #category : 'reading' }
SkMatchDraft >> remarks [
	"Why a coach was not followed, each time it was not."

	^ remarks asArray
]

{ #category : 'asking' }
SkMatchDraft >> run [
	"Have the coaches of both teams decide everything."

	self askCoachesOf: self sides
]

{ #category : 'initialization' }
SkMatchDraft >> setMatch: aMatch [

	match := aMatch.
	match startOnMachines.
	coaches := Dictionary new.
	bans := Dictionary new.
	places := Dictionary new.
	remarks := OrderedCollection new.
	picks := Dictionary new.
	self sides do: [ :each | picks at: each put: OrderedCollection new ].
	self step = #ban ifFalse: [ self fieldThoseWithoutAChoice ]
]

{ #category : 'reading' }
SkMatchDraft >> sheetFor: aSide [
	"The draft as the coach of aSide may see it: without the AIs of the other team, and without what the other side decided at the same step."

	| other allies enemies named banned |
	other := SkMatch sideAgainst: aSide.
	allies := (self teamOf: aSide) characters collect: [ :each | each copyPlayedBy: each aiClass ].
	enemies := (self teamOf: other) characters collect: [ :each | each withoutAI ].
	named := [ :names :characters | names collect: [ :name | characters detect: [ :each | each name = name ] ] as: Array ].
	banned := self step = #ban
		          ifTrue: [ #(  ) ]
		          ifFalse: [
		          (allies select: [ :each | each name = (self banOf: other) ])
		          , (enemies select: [ :each | each name = (self banOf: aSide) ]) ].
	^ SkDraftSheet new
		  setSide: aSide map: match map fog: match hasFog;
		  setAllies: allies enemies: enemies banned: banned;
		  setPicks: (named value: (picks at: aSide) value: allies) enemyPicks: (named value: (picks at: other) value: enemies);
		  yourself
]

{ #category : 'private' }
SkMatchDraft >> sides [

	^ #( #red #blue )
]

{ #category : 'reading' }
SkMatchDraft >> step [
	"#ban, #pick, #place or #done."

	(self sides anySatisfy: [ :each | self mustBan: each ]) ifTrue: [ ^ #ban ].
	self nextToPick ifNotNil: [ ^ #pick ].
	(self sides allSatisfy: [ :each | places includesKey: each ]) ifTrue: [ ^ #done ].
	^ #place
]

{ #category : 'private' }
SkMatchDraft >> take: anAnswer by: aSide [
	"Apply what a coach answered to the question of this step."

	| step |
	step := self step.
	step = #ban ifTrue: [ ^ self ban: (anAnswer ifNotNil: [ self nameOfAnswer: anAnswer ]) by: aSide ].
	step = #pick ifTrue: [ ^ self pick: (self nameOfAnswer: anAnswer) by: aSide ].
	^ self place: (self placesOfAnswer: anAnswer) by: aSide
]

{ #category : 'reading' }
SkMatchDraft >> teamOf: aSide [

	^ match teamOn: aSide
]
