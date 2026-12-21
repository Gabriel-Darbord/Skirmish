"
I am an event that happened to one fighter.
"
Class {
	#name : 'SkFighterEvent',
	#superclass : 'SkEvent',
	#instVars : [
		'fighter'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkFighterEvent class >> fighter: aFighter [

	^ self new setFighter: aFighter
]

{ #category : 'accessing' }
SkFighterEvent >> fighter [

	^ fighter
]

{ #category : 'initialization' }
SkFighterEvent >> setFighter: aFighter [

	fighter := aFighter
]
