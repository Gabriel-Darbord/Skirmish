"
I am a part of a screen of the game, under the bar of SkGameView: the team builder, a step of a draft, the report of a match. I give my subclasses the rows, the columns and the lines of text they are made of. What a person asks for in me goes to SkGameView through the blocks it gives me.
"
Class {
	#name : 'SkPartView',
	#superclass : 'BlElement',
	#category : 'Skirmish-View',
	#package : 'Skirmish-View'
}

{ #category : 'building' }
SkPartView >> column: someElements [

	^ BlElement new
		  layout: (BlLinearLayout vertical cellSpacing: 8);
		  constraintsDo: [ :c |
				  c horizontal fitContent.
				  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]

{ #category : 'building' }
SkPartView >> label: aString [

	^ SkBattlePanel newLabel: aString
]

{ #category : 'building' }
SkPartView >> note: aString [
	"A line dimmer than a label."

	^ SkBattlePanel newLabel: aString color: SkBattlePanel noteColor
]

{ #category : 'building' }
SkPartView >> row: someElements [
	"Elements side by side, centred on their line."

	^ BlElement new
		  layout: (BlLinearLayout horizontal
				   cellSpacing: 8;
				   alignCenterLeft;
				   yourself);
		  constraintsDo: [ :c |
				  c horizontal fitContent.
				  c vertical fitContent ];
		  addChildren: someElements;
		  yourself
]
