"
I make the dropdowns of the game, so that a choice looks the same on every screen: which AI, which coach, which class, which team, which map. I say what each list holds, and what the note next to each choice says: the classes and AIs of a team, the size of a map, the first sentence of the comment of an AI or a coach. A player who comments an AI sees that sentence in the lists.

	SkChoices ai: SkBruteAI whenChosenDo: [ :aClass | ... ]
"
Class {
	#name : 'SkChoices',
	#superclass : 'Object',
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'choices' }
SkChoices class >> ai: aClass whenChosenDo: aBlock [
	"Every AI of the image, aClass chosen."

	^ self class: aClass among: SkAI all whenChosenDo: aBlock
]

{ #category : 'private' }
SkChoices class >> class: aClass among: someClasses whenChosenDo: aBlock [

	^ TacDropdown
		  choices: someClasses
		  chosen: aClass
		  named: [ :each | each name ]
		  noted: [ :each | self firstSentenceOf: each ]
		  whenChosenDo: aBlock
]

{ #category : 'choices' }
SkChoices class >> coach: aClass whenChosenDo: aBlock [
	"Every coach of the image, aClass chosen."

	^ self class: aClass among: SkCoach all whenChosenDo: aBlock
]

{ #category : 'private' }
SkChoices class >> described: anObject among: someObjects whenChosenDo: aBlock [
	"someObjects, which answer name and summary."

	^ TacDropdown
		  choices: someObjects
		  chosen: anObject
		  named: [ :each | each name ]
		  noted: [ :each | each summary ]
		  whenChosenDo: aBlock
]

{ #category : 'private' }
SkChoices class >> firstSentenceOf: aClass [
	"The first sentence of the comment of aClass, or '' if it has none."

	| line end |
	aClass hasComment ifFalse: [ ^ '' ].
	line := aClass comment trimBoth lines first.
	end := line indexOfSubCollection: '. '.
	^ end = 0
		  ifTrue: [ line ]
		  ifFalse: [ line first: end ]
]

{ #category : 'choices' }
SkChoices class >> kit: aKit whenChosenDo: aBlock [
	"Every class of the game, aKit chosen."

	^ self described: aKit among: SkKit all whenChosenDo: aBlock
]

{ #category : 'choices' }
SkChoices class >> map: aMap among: someMaps whenChosenDo: aBlock [
	"someMaps, which can be fought on, aMap chosen."

	^ self described: aMap among: someMaps whenChosenDo: aBlock
]

{ #category : 'choices' }
SkChoices class >> sight: aSideOrNil among: someSides whenChosenDo: aBlock [
	"What one of someSides sees in the fog, or everything, which nil stands for."

	^ TacDropdown
		  choices: { nil } , someSides
		  chosen: aSideOrNil
		  named: [ :each | 'Sight: ' , (each ifNil: [ 'all' ]) ]
		  noted: [ :each | each ifNil: [ 'Every fighter, fog or not' ] ifNotNil: [ 'What the {1} team sees' format: { each } ] ]
		  whenChosenDo: aBlock
]

{ #category : 'choices' }
SkChoices class >> team: aTeam among: someTeams whenChosenDo: aBlock [
	"someTeams, aTeam chosen."

	^ self described: aTeam among: someTeams whenChosenDo: aBlock
]
