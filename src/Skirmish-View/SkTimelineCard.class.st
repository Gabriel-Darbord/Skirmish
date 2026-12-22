"
I am a fighter in the SkTimeline: its figure, its name, and a bar of the HP it has left. In fog, a fighter the side shown does not see has no bar.
"
Class {
	#name : 'SkTimelineCard',
	#superclass : 'BlElement',
	#instVars : [
		'name',
		'hpBar'
	],
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'instance creation' }
SkTimelineCard class >> of: anEntity [
	"The card of the fighter that anEntity, of a SkBoardMap, stands for."

	^ self new setEntity: anEntity
]

{ #category : 'accessing' }
SkTimelineCard class >> width [

	^ 66
]

{ #category : 'accessing' }
SkTimelineCard >> barWidth [

	^ self class width - 14
]

{ #category : 'initialization' }
SkTimelineCard >> initialize [

	super initialize.
	self
		layout: (BlLinearLayout vertical
				 cellSpacing: 2;
				 alignTopCenter;
				 yourself);
		padding: (BlInsets all: 3);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 6);
		constraintsDo: [ :c |
				c horizontal exact: self class width.
				c vertical fitContent ]
]

{ #category : 'testing' }
SkTimelineCard >> isPlaying [

	^ self border paint color = Color white
]

{ #category : 'accessing' }
SkTimelineCard >> name [

	^ name
]

{ #category : 'initialization' }
SkTimelineCard >> setEntity: anEntity [

	name := anEntity name.
	hpBar := BlElement new
		         geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
		         background: SkBoardElement healColor;
		         yourself.
	self
		background: (anEntity color alpha: 0.3);
		addChild: (anEntity sprite asElementOfHeight: 36);
		addChild: (TacText label: (TacText cut: name within: self class width - 8) color: Color white);
		addChild: (BlElement new
				 extent: self barWidth @ 5;
				 geometry: (BlRoundedRectangleGeometry cornerRadius: 2);
				 background: (Color black alpha: 0.5);
				 addChild: hpBar;
				 yourself)
]

{ #category : 'showing' }
SkTimelineCard >> showHp: aFraction [
	"The part of its HP the fighter has left, or nil when it is unknown."

	hpBar extent: self barWidth * (aFraction ifNil: [ 0 ]) @ 5
]

{ #category : 'showing' }
SkTimelineCard >> showPlaying: aBoolean [
	"Frame me in white while my fighter plays."

	self border: (BlBorder
			 paint: (aBoolean
					  ifTrue: [ Color white ]
					  ifFalse: [ Color transparent ])
			 width: 2)
]

{ #category : 'accessing' }
SkTimelineCard >> shownHp [
	"The part of the bar that is full."

	^ hpBar constraints horizontal resizer size / self barWidth
]
