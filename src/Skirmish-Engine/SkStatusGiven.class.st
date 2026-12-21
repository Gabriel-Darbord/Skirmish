"
A fighter got a status, in place of any of its kind.
"
Class {
	#name : 'SkStatusGiven',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'status'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkStatusGiven class >> fighter: aFighter status: aStatus [

	^ (self fighter: aFighter) setStatus: aStatus
]

{ #category : 'printing' }
SkStatusGiven >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' gets ';
		print: status
]

{ #category : 'initialization' }
SkStatusGiven >> setStatus: aStatus [

	status := aStatus
]

{ #category : 'accessing' }
SkStatusGiven >> status [

	^ status
]
