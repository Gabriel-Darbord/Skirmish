"
I ban the first enemy who heals: a fight without a healer is short. The rest I decide as the plain coach does. I am a sample of a coach that changes one decision.
"
Class {
	#name : 'SkHeadhunterCoach',
	#superclass : 'SkCoach',
	#category : 'Skirmish-Engine-AI',
	#package : 'Skirmish-Engine',
	#tag : 'AI'
}

{ #category : 'deciding' }
SkHeadhunterCoach >> banIn: aDraft [

	^ aDraft enemies detect: [ :each | self heals: each ] ifNone: [ super banIn: aDraft ]
]

{ #category : 'private' }
SkHeadhunterCoach >> heals: aCharacter [
	"Whether one of the spells aCharacter picked heals."

	^ aCharacter kit spells anySatisfy: [ :each | each isHealing and: [ aCharacter build spellNames includes: each name ] ]
]
