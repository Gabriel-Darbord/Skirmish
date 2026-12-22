Extension { #name : 'SkBeaconTaken' }

{ #category : '*Skirmish-View' }
SkBeaconTaken >> isKnownBy: aTeam [

	^ true
]

{ #category : '*Skirmish-View' }
SkBeaconTaken >> isShownOn: aBoardMap [
	"Everyone knows who holds the beacons."

	^ true
]

{ #category : '*Skirmish-View' }
SkBeaconTaken >> logLine [
	"The board shows which."

	^ fighter name , ' takes a beacon'
]

{ #category : '*Skirmish-View' }
SkBeaconTaken >> playOn: aBattleView [

	aBattleView showBeaconTaken: self
]
