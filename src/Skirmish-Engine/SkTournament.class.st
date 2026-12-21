"
I am the tournament of Skirmish: my matches are SkMatch.

	(SkTournament teams: SkTeam samples maps: SkArenaMap all) run; standings
"
Class {
	#name : 'SkTournament',
	#superclass : 'TacTournament',
	#category : 'Skirmish-Engine-Arena',
	#package : 'Skirmish-Engine',
	#tag : 'Arena'
}

{ #category : 'accessing' }
SkTournament >> matchOf: aTeam against: anotherTeam on: aMap [

	^ SkMatch red: aTeam blue: anotherTeam on: aMap
]
