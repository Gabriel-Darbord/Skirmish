"
I am an action an AI made up, which the battle must not run: I take 9 HP from the first fighter and pass every check.
"
Class {
	#name : 'SkForgedAction',
	#superclass : 'SkAction',
	#category : 'Skirmish-Engine-Tests',
	#package : 'Skirmish-Engine-Tests'
}

{ #category : 'battle' }
SkForgedAction >> applyIn: aBattle [

	aBattle fighters last loseHp: 9
]

{ #category : 'battle' }
SkForgedAction >> checkIn: aBattle [
	"Every check passes."

	
]

{ #category : 'battle' }
SkForgedAction >> copyForBattleIfBroken: aBlock [

	^ self
]
