Extension { #name : 'SkBattle' }

{ #category : '*Skirmish-Engine-Tests' }
SkBattle class >> exampleWithCidPlayedByAPerson [
	"The Strikers fight, but its method gives Cid to a person. It has no <fight:> pragma: only tests use it."

	^ self exampleStart
		  control: 'Cid' with: TacHumanController new;
		  yourself
]
