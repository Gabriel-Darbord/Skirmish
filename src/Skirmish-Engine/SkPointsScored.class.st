"
A round ended: a team scored a point for each beacon it holds.
"
Class {
	#name : 'SkPointsScored',
	#superclass : 'SkEvent',
	#instVars : [
		'team',
		'points',
		'total'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkPointsScored class >> team: aTeam points: aNumber total: aTotal [

	^ self new setTeam: aTeam points: aNumber total: aTotal
]

{ #category : 'printing' }
SkPointsScored >> describeOn: aStream [

	aStream
		nextPutAll: 'Team ';
		nextPutAll: team;
		nextPutAll: ' scores ';
		print: points;
		nextPutAll: (points = 1
				 ifTrue: [ ' point, ' ]
				 ifFalse: [ ' points, ' ]);
		print: total;
		nextPutAll: ' in all'
]

{ #category : 'accessing' }
SkPointsScored >> points [
	"The points scored this round."

	^ points
]

{ #category : 'initialization' }
SkPointsScored >> setTeam: aTeam points: aNumber total: aTotal [

	team := aTeam.
	points := aNumber.
	total := aTotal
]

{ #category : 'accessing' }
SkPointsScored >> team [

	^ team
]

{ #category : 'accessing' }
SkPointsScored >> total [
	"The team's points so far."

	^ total
]
