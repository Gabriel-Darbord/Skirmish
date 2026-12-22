"
I test matches whose coaches and AIs run elsewhere, over a socket. The hosts are in this image: Tactics' own tests start real VMs.
"
Class {
	#name : 'SkMachinesTest',
	#superclass : 'SkEngineTestCase',
	#instVars : [
		'red',
		'blue'
	],
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'running' }
SkMachinesTest >> setUp [

	super setUp.
	red := TacLoopbackMachine new.
	blue := TacLoopbackMachine new
]

{ #category : 'running' }
SkMachinesTest >> tearDown [

	red stop.
	blue stop.
	SkBlockCoach reset.
	super tearDown
]

{ #category : 'tests' }
SkMachinesTest >> testACoachOnAMachineIsNotFollowedForTheSameReasons [

	{
		([ :draft | self error: 'lost' ] -> 'it failed: Error: lost').
		([ :draft | 'Zed' ] -> 'the other team has no character named Zed').
		([ :draft | 42 ] -> 'it failed: Error: answered something that is not a character') } do: [ :each |
			| team draft |
			SkBlockCoach answer: #banIn: with: each key.
			team := SkTeam trio
				        setCoach: SkBlockCoach;
				        yourself.
			draft := ((SkMatch red: team blue: SkTeam guild on: SkArenaMap field) onRed: red blue: blue) newDraft.
			draft run.
			self assert: (draft banOf: #red) equals: 'Rune'.
			self assert: draft remarks asArray equals: { ('The coach of Trio was not followed: ' , each value) } ]
]

{ #category : 'tests' }
SkMachinesTest >> testACoachOnAMachineMayBanNobodyAndPlaceItsFighters [

	| draft zone |
	zone := SkArenaMap field zoneOf: #red.
	SkBlockCoach answer: #banIn: with: [ :draftSheet | nil ].
	SkBlockCoach answer: #placesIn: with: [ :draftSheet | draftSheet startCells last: 3 ].
	draft := ((SkMatch
		           red: (SkTeam trio
				            setCoach: SkBlockCoach;
				            yourself)
		           blue: SkTeam guild
		           on: SkArenaMap field) onRed: red blue: blue) newDraft.
	draft run.
	self assertEmpty: draft remarks.
	self assert: (draft banOf: #red) isNil.
	self assertCollection: ((draft lineupOf: #red) collect: [ :each | each value ]) hasSameElements: (zone last: 3)
]

{ #category : 'tests' }
SkMachinesTest >> testAMatchOnMachinesIsTheSameFight [
	"With fog, beacons, reserves and a coach on both sides: the draft and the fight are those of this image, and the record plays again here."

	| match here there replay |
	match := SkMatch
		         red: SkTeam guild
		         blue: SkTeam guild
		         on: SkArenaMap fen
		         withFog: true.
	here := match play.
	there := (match onRed: red blue: blue) play.
	self assert: there match draft lines equals: here match draft lines.
	self assert: there battle logString equals: here battle logString.
	self assert: red starts equals: 1.
	self assert: blue starts equals: 1.
	replay := there match replayOf: there record.
	self assert: (replay battleAt: replay size) logString equals: here battle logString
]
