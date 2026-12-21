"
I am a SkBattleView that fails to play back damage, to test that a failed playback leaves the view showing the battle as it is.
"
Class {
	#name : 'SkBrokenBattleView',
	#superclass : 'SkBattleView',
	#category : 'Skirmish-View-Tests',
	#package : 'Skirmish-View-Tests'
}

{ #category : 'playing' }
SkBrokenBattleView >> showDamage: aDamaged [

	self error: 'Damage cannot be shown'
]
