"
A fighter's AI said why it does what it does (SkTurn>>say:). Like every explanation, I stay out of the log.
"
Class {
	#name : 'SkRemark',
	#superclass : 'SkExplanation',
	#instVars : [
		'text'
	],
	#category : 'Skirmish-Engine-Events',
	#package : 'Skirmish-Engine',
	#tag : 'Events'
}

{ #category : 'instance creation' }
SkRemark class >> fighter: aFighter text: aString [

	^ (self fighter: aFighter) setText: aString
]

{ #category : 'printing' }
SkRemark >> describeOn: aStream [

	aStream
		nextPutAll: fighter name;
		nextPutAll: ': ';
		nextPutAll: text
]

{ #category : 'initialization' }
SkRemark >> setText: aString [

	text := aString
]

{ #category : 'accessing' }
SkRemark >> text [

	^ text
]
