Extension { #name : 'SkEvent' }

{ #category : '*Skirmish-View' }
SkEvent >> isKnownBy: aTeam [
	"Whether aTeam knows of me, whatever it saw: a log rebuilt at once shows only these lines (see SkBattleView>>logLines)."

	^ true
]

{ #category : '*Skirmish-View' }
SkEvent >> isShownOn: aBoardMap [
	"Whether the side aBoardMap shows sees me happen, so that the log shows my line. Everyone knows what happens to no fighter in particular."

	^ true
]

{ #category : '*Skirmish-View' }
SkEvent >> logOn: aPanel [
	"Add my line to the log of aPanel."

	aPanel addLogLine: self printString
]

{ #category : '*Skirmish-View' }
SkEvent >> playOn: aBattleView [
	"Show on aBattleView what I changed. Its log already has my line."

	
]

{ #category : '*Skirmish-View' }
SkEvent >> unseenLine [
	"The line the log shows of me to a side that does not see me happen, or nil when it shows nothing."

	^ nil
]
