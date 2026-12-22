"
My team wins when my round ends: it holds out until then. For the other team, I am a deadline.
"
Class {
	#name : 'SkHoldOutAim',
	#superclass : 'SkAim',
	#instVars : [
		'round'
	],
	#category : 'Skirmish-Engine-Battle',
	#package : 'Skirmish-Engine',
	#tag : 'Battle'
}

{ #category : 'instance creation' }
SkHoldOutAim class >> team: aTeam round: aNumber [
	"aTeam wins when round aNumber ends."

	^ self new
		  setTeam: aTeam;
		  setRound: aNumber;
		  yourself
]

{ #category : 'testing' }
SkHoldOutAim >> isMetAtEndOfRoundIn: aBattle [

	^ aBattle round >= round
]

{ #category : 'printing' }
SkHoldOutAim >> orderForMyTeam [

	^ 'hold out until round {1} ends' format: { round }
]

{ #category : 'printing' }
SkHoldOutAim >> orderForOthers [

	^ 'win before round {1} ends' format: { round }
]

{ #category : 'printing' }
SkHoldOutAim >> outcome [

	^ 'round {1} is over' format: { round }
]

{ #category : 'accessing' }
SkHoldOutAim >> round [

	^ round
]

{ #category : 'initialization' }
SkHoldOutAim >> setRound: aNumber [

	round := aNumber
]
