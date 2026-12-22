"
I am the board of a battle that has not started: the fighters of one side, which may start on any cell of their zone (see SkDraftView). When one of them is selected, the board tints that zone, not where the fighter could walk.
"
Class {
	#name : 'SkPlacingMap',
	#superclass : 'SkBoardMap',
	#instVars : [
		'zone'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkPlacingMap class >> battle: aBattle zone: someCells [
	"someCells are cells of aBattle."

	^ (self battle: aBattle)
		  setZone: someCells;
		  yourself
]

{ #category : 'actions' }
SkPlacingMap >> accepts: anEntity at: aCell [
	"The fighter's own cell needs no tint: it is there already."

	^ false
]

{ #category : 'actions' }
SkPlacingMap >> forecastOf: anEntity at: aCell [
	"Nothing happens to a fighter put on another start cell."

	^ SkForecast of: #(  )
]

{ #category : 'movement' }
SkPlacingMap >> pathsFor: anEntity [
	"Every cell of the zone, each with its way from the fighter: nobody walks, so it is only the two cells."

	^ Dictionary newFrom: (zone collect: [ :each |
				   | cell |
				   cell := self boardCellOf: each.
				   cell -> {
					   anEntity position.
					   cell } ])
]

{ #category : 'movement' }
SkPlacingMap >> reachOf: anEntity [
	"Nobody walks yet."

	^ #(  )
]

{ #category : 'initialization' }
SkPlacingMap >> setZone: someCells [

	zone := someCells
]
