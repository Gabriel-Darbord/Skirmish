"
I am a scenario for the player's AIs: a battle in which the player's fighters start with poor AIs, and the challenge is to write better. Nobody plays me by hand.

SkChallenge all finds the challenges by their <challenge: n> pragma. run: plays one to its end, without a view, and judges it.
"
Class {
	#name : 'SkChallenge',
	#superclass : 'SkScenario',
	#category : 'Skirmish-Engine-Scenarios',
	#package : 'Skirmish-Engine',
	#tag : 'Scenarios'
}

{ #category : 'finding' }
SkChallenge class >> declaration [

	^ #challenge:
]

{ #category : 'building' }
SkChallenge class >> fighter: aName team: aTeam hp: hp initiative: initiative at: aCell spell: aSpell [

	^ (SkFighter named: aName team: aTeam)
		  maxHp: hp;
		  initiative: initiative;
		  position: aCell;
		  addSpell: aSpell;
		  yourself
]

{ #category : 'challenges' }
SkChallenge class >> firstOrders [
	"Ann ends her turn and nothing else; Bob, weaker, walks up to her and strikes."

	<challenge: 1>
	^ (self named: 'First orders' cast: [
				   {
					   ((self
						     fighter: 'Ann'
						     team: #red
						     hp: 14
						     initiative: 10
						     at: 1 @ 3
						     spell: self strike) -> SkIdleAI).
					   ((self
						     fighter: 'Bob'
						     team: #blue
						     hp: 6
						     initiative: 5
						     at: 6 @ 3
						     spell: self strike) -> SkBruteAI) } ])
		  briefing: 'Ann only ends her turn. Write her an AI that walks up to Bob and strikes him.';
		  goals: {
				  SkWinGoal new.
				  (SkWinByRoundGoal round: 2) };
		  yourself
]

{ #category : 'challenges' }
SkChallenge class >> firstStrike [
	"Ann and Cid are alike, but Ann plays first. Both start with SkBruteAI, so Ann walks into Cid's reach and he strikes first."

	<challenge: 2>
	^ (self named: 'First strike' cast: [
				   {
					   ((self
						     fighter: 'Ann'
						     team: #red
						     hp: 14
						     initiative: 10
						     at: 1 @ 3
						     spell: self strike) -> SkBruteAI).
					   ((self
						     fighter: 'Cid'
						     team: #blue
						     hp: 14
						     initiative: 8
						     at: 7 @ 3
						     spell: self strike) -> SkBruteAI) } ])
		  briefing:
			  'Ann and Cid are alike, and both play like SkBruteAI. Whoever walks into reach is struck first: let Cid come, then step in and strike.';
		  goals: {
				  SkWinGoal new.
				  (SkWinByRoundGoal round: 3) };
		  yourself
]

{ #category : 'challenges' }
SkChallenge class >> healersDuty [
	"Cid is stronger than Ann. Eve, who heals, starts with an AI that does nothing."

	<challenge: 3>
	^ (self named: 'Healer''s duty' cast: [
				   {
					   ((self
						     fighter: 'Ann'
						     team: #red
						     hp: 16
						     initiative: 10
						     at: 1 @ 2
						     spell: self strike) -> SkBruteAI).
					   ((self
						     fighter: 'Eve'
						     team: #red
						     hp: 8
						     initiative: 9
						     at: 1 @ 4
						     spell: self mend) -> SkIdleAI).
					   ((self
						     fighter: 'Cid'
						     team: #blue
						     hp: 22
						     initiative: 8
						     at: 7 @ 3
						     spell: self strike) -> SkBruteAI) } ])
		  briefing: 'Cid is stronger than Ann. Eve, who heals, must keep Ann standing, and keep out of Cid''s reach.';
		  goals: {
				  SkWinGoal new.
				  SkNoLossGoal new };
		  yourself
]

{ #category : 'building' }
SkChallenge class >> mend [

	^ SkSpell
		  named: 'Mend'
		  cost: 3
		  range: 0
		  to: 3
		  heal: 3
]

{ #category : 'building' }
SkChallenge class >> named: aString cast: aBlock [
	"A challenge on the map they all share: a bare field with a low hill in its middle."

	^ self named: aString terrain: [ SkTerrain rows: #( '0000000' '0000000' '0001000' '0000000' '0000000' ) ] cast: aBlock
]

{ #category : 'building' }
SkChallenge class >> strike [

	^ SkSpell
		  named: 'Strike'
		  cost: 3
		  range: 1
		  to: 1
		  damage: 5
]
