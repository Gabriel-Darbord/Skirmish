"
A fighter ended its turn on a beacon its team did not hold: its team holds it now.
"
Class {
	#name : 'SkBeaconTaken',
	#superclass : 'SkFighterEvent',
	#instVars : [
		'cell'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkBeaconTaken class >> fighter: aFighter cell: aCell [

	^ (self fighter: aFighter) setCell: aCell
]

{ #category : 'accessing' }
SkBeaconTaken >> cell [

	^ cell
]

{ #category : 'printing' }
SkBeaconTaken >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' takes the beacon at ';
		print: cell
]

{ #category : 'initialization' }
SkBeaconTaken >> setCell: aCell [

	cell := aCell
]
