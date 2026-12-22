"
I take the decisions of a team before round 1: whom to ban, whom to field and where to start. A player subclasses me and names the class in the team: SkTeam named:characters:coach:.

	SkCoach << #MyCoach
		package: 'MyTeam'

	MyCoach >> banIn: aDraft
		^ aDraft enemies detect: [ :each | each kitName = 'Cleric' ] ifNone: [ super banIn: aDraft ]

Each question gives me an SkDraftSheet, the draft as my side may see it. I play a plain draft myself: I ban the first character of the other team, pick mine in the order the team lists them, and start on the map's start cells.

A match makes a new coach for each side, so my instance variables last for one draft. Each question has a time limit. When I fail, take too long or answer what the rules do not allow, the plain answer replaces mine. As for an AI: no Random, no clock, no class variables.
"
Class {
	#name : 'SkCoach',
	#superclass : 'Object',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'accessing' }
SkCoach class >> all [
	"Every coach class in the image a team may name, me first, then by name."

	^ { self } , ((self allSubclasses reject: [ :each | each isAbstract ]) asArray sort: [ :a :b | a name <= b name ])
]

{ #category : 'rules' }
SkCoach class >> timeLimit [
	"How long a coach may think about one question."

	^ 5 seconds
]

{ #category : 'deciding' }
SkCoach >> banIn: aDraft [
	"The character of the enemies to ban, or nil for none. I am asked only when the other team has reserves. Plainly: their first character."

	^ aDraft enemies first
]

{ #category : 'deciding' }
SkCoach >> pickIn: aDraft [
	"The character to field next, one of the choices of aDraft. I am asked only when I have a choice. Plainly: the first in the order of the team."

	^ aDraft choices first
]

{ #category : 'deciding' }
SkCoach >> placesIn: aDraft [
	"The start cell of each of the picks of aDraft, in their order: different cells of its startCells. Plainly: those the map gives."

	^ aDraft mapStarts
]
