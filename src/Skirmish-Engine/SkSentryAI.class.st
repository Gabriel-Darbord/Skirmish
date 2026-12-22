"
I stand guard: I pace by my post until an enemy comes within 5 cells of one of my team, or hurts one. Then I play as the tactician, to the end of the battle.

A team of us comes all together, once one gives the alarm. SkWardenAI does not listen to it.
"
Class {
	#name : 'SkSentryAI',
	#superclass : 'SkTacticianAI',
	#instVars : [
		'isAwake',
		'post'
	],
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'initialization' }
SkSentryAI >> initialize [

	super initialize.
	isAwake := false
]

{ #category : 'testing' }
SkSentryAI >> isWatchCrossedAround: aFighter in: aTurn [
	"Whether an enemy is within my watch of aFighter."

	^ aTurn enemies anySatisfy: [ :each | (aTurn battle terrain distanceFrom: aFighter position to: each position) <= self watch ]
]

{ #category : 'moving' }
SkSentryAI >> paceIn: aTurn [
	"Walk my round: a step away from my post, then back to it. I step on a safe cell, as high as my post if there is one."

	| terrain here steps |
	terrain := aTurn battle terrain.
	here := aTurn me position.
	post ifNil: [ post := here ].
	here = post ifFalse: [ ^ aTurn moveTowardCell: post ].
	steps := aTurn destinations select: [ :each |
		         (terrain distanceFrom: here to: each) = 1 and: [ (aTurn battle isHarmful: each for: aTurn me team) not ] ].
	steps ifNotEmpty: [
			aTurn moveTo:
				(steps detectMin: [ :each | ((terrain heightAt: each) - (terrain heightAt: here)) abs * 1000 + each y * 1000 + each x ]) ]
]

{ #category : 'playing' }
SkSentryAI >> playTurn: aTurn [

	isAwake := isAwake or: [ self wakesIn: aTurn ].
	isAwake
		ifTrue: [ super playTurn: aTurn ]
		ifFalse: [ self paceIn: aTurn ]
]

{ #category : 'playing' }
SkSentryAI >> wakesIn: aTurn [
	"Whether the alarm is given: one of my team is hurt or dead, or an enemy is within the watch of one of us."

	^ (aTurn battle fighters anySatisfy: [ :each | each team = aTurn me team and: [ each isHurt ] ]) or: [
		  { aTurn me } , aTurn allies anySatisfy: [ :each | self isWatchCrossedAround: each in: aTurn ] ]
]

{ #category : 'accessing' }
SkSentryAI >> watch [
	"How many cells around me I watch."

	^ 5
]
