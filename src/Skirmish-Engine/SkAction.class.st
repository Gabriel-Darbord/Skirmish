"
I am what a controller asks a battle to do for a fighter. I name the fighter, so that I am plain data: the same actions can be played again on a fresh start of the same battle.

My subclasses say how the battle checks and applies them.
"
Class {
	#name : 'SkAction',
	#superclass : 'TacAction',
	#instVars : [
		'fighterName'
	],
	#category : 'Skirmish-Engine-Actions',
	#package : 'Skirmish-Engine',
	#tag : 'Actions'
}

{ #category : 'instance creation' }
SkAction class >> fighter: aName [

	^ self new setFighterName: aName
]

{ #category : 'comparing' }
SkAction >> fields [
	"What tells two actions apart."

	^ { fighterName }
]

{ #category : 'accessing' }
SkAction >> fighterName [

	^ fighterName
]

{ #category : 'initialization' }
SkAction >> setFighterName: aString [

	fighterName := aString
]
