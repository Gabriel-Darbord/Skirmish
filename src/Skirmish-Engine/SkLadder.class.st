"
I am the ladder of Skirmish: the house teams on every map anyone can fight on.

	SkLadder default ratings.
	SkLadder default rate: SkTeam trio.

The default ladder is computed once per image; SkLadder reset forgets it, as after a change to an AI that a house team uses, or a new map.
"
Class {
	#name : 'SkLadder',
	#superclass : 'TacLadder',
	#classInstVars : [
		'default'
	],
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'accessing' }
SkLadder class >> default [
	"The ladder of the house teams on every map of the game that anyone can fight on. Its ratings are computed once per image."

	^ default ifNil: [ default := self teams: SkTeam houseTeams maps: (SkArenaMap all select: [ :each | each canBeFoughtOn ]) ]
]

{ #category : 'class initialization' }
SkLadder class >> reset [
	"Forget the default ladder and its ratings, as after a change to an AI that a house team uses."

	default := nil
]

{ #category : 'instance creation' }
SkLadder class >> teams: someHouseTeams maps: someMaps [
	"There must be two house teams and a map, every team must be able to fight, and anyone on every map."

	^ self tournament: (SkTournament teams: someHouseTeams maps: someMaps)
]
