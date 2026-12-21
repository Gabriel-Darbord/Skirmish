"
A fighter's AI wrote a short note on a cell of the board (SkTurn>>note:at:). The board shows it until the next turn starts. Like every explanation, I stay out of the log.
"
Class {
	#name : 'SkCellNote',
	#superclass : 'SkExplanation',
	#instVars : [
		'cell',
		'text'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkCellNote class >> fighter: aFighter cell: aPoint text: aString [

	^ (self fighter: aFighter) setCell: aPoint text: aString
]

{ #category : 'accessing' }
SkCellNote >> cell [

	^ cell
]

{ #category : 'printing' }
SkCellNote >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ' noted ';
		print: text;
		nextPutAll: ' at ';
		print: cell
]

{ #category : 'initialization' }
SkCellNote >> setCell: aPoint text: aString [

	cell := aPoint.
	text := aString
]

{ #category : 'accessing' }
SkCellNote >> text [

	^ text
]
