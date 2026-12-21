"
I check the pictures of SkArt: each reads, each class has its figure, and the methods hold what the files of the checkout hold.
"
Class {
	#name : 'SkArtTest',
	#superclass : 'TestCase',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'running' }
SkArtTest >> artDirectory [
	"The art directory of the checkout this image was loaded from, if Iceberg knows it."

	^ IceRepository registry
		  detect: [ :each | each name = 'Skirmish' and: [ each location isNotNil and: [ (each location / 'art') exists ] ] ]
		  ifFound: [ :each | each location / 'art' ]
		  ifNone: [ nil ]
]

{ #category : 'tests' }
SkArtTest >> testEveryClassHasAFigureOfItsOwn [

	| figures |
	figures := SkKit all collect: [ :each | SkArt art: #figure named: each name asLowercase ifNone: [ nil ] ].
	self deny: (figures includes: nil).
	self assert: (figures collect: [ :each | each shapes ]) asIdentitySet size equals: figures size
]

{ #category : 'tests' }
SkArtTest >> testEveryFigureWearsItsTeamsColour [

	SkArt arts keysAndValuesDo: [ :key :art |
		key key = #figure ifTrue: [ self assert: (art shapes anySatisfy: [ :each | each fill = #team ]) description: key value ] ]
]

{ #category : 'tests' }
SkArtTest >> testEveryPictureReads [

	SkArt reset.
	self assert: SkArt arts size equals: SkArt svgs size.
	self assert: SkArt arts size >= 29
]

{ #category : 'tests' }
SkArtTest >> testTheMethodsHoldWhatTheFilesHold [

	| directory files |
	directory := self artDirectory ifNil: [ ^ self skip: 'No checkout of Skirmish to compare with' ].
	files := Dictionary new.
	SkArt kinds do: [ :kind |
			(directory / (kind , 's') filesMatching: '*.svg') do: [ :file |
				files at: kind -> file basenameWithoutExtension put: file contents withInternalLineEndings ] ].
	self assert: SkArt svgs keys asSet equals: files keys asSet.
	files keysAndValuesDo: [ :key :svg | self assert: (SkArt svgs at: key) equals: svg ]
]
